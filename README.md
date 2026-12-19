# Tracket Patches (Morphe)

Morphe patches that unlock Tracket Motion (`com.tracket.app`) paid features.

Target: Tracket Motion 0.9.51, XAPK split bundle.

## Patches

| Patch | What it does |
|---|---|
| Unlock pro | Forces the app-wide entitlement flag to `true`. This is the real switch: watermark policy, ad eligibility, effect locks and UI state all read that one flow. |
| Remove watermark | `ExportWatermarkPolicy` always reports "no watermark". Works even without pro. |
| Remove ads | The ad eligibility helper always reports `PRO`, so no ad is ever requested. |
| Unlock export options | The export reward requirements counters return 0, so 1080p/4K/high bitrate/advanced editing never demand rewarded ads ("Export is locked because this project uses Express features or export options"). |
| Disable PairIP license check | Tracket ships with Google's PairIP guard, which verifies the Play licence on every cold start and otherwise blocks startup with a *get the app on Play Store* dialog. Both blocking launchers are stubbed to short-circuit into `FULL_CHECK_OK`. |

All five are `default = true`, i.e. selected automatically.

## How the fingerprints survive updates

Obfuscated class/method names change every release, so nothing is keyed on them:

- `ProFlowFingerprint` — matches the grant-record collector by shape: the last `Boolean.valueOf` of a
  `nq3.emit` method whose boxed result is stored on the continuation and emitted, plus a `custom`
  condition requiring an `Lm17;->e:I` read (the grant flag bit). Matched with `MatchAfterLast`, so it
  lands on the final, emitted value of a method that boxes other booleans too.
- `WatermarkDecisionFingerprint` — finds the policy class via the only string it contains
  (`ExportWatermarkPolicy(isEnabled=`) and then the decision method by its `iget-boolean / if-eqz /
  iget-boolean / if-nez` shape.
- `AdEligibilityFingerprint` — `(Z, Z, Z)` returning an object, containing an `sget-object` on the
  unobfuscated `com.tracket.ads.AdEligibilityReason` enum.
- PairIP fingerprints use the unobfuscated `com.pairip.licensecheck.LicenseClient` names and are
  applied only when present, so a version without PairIP still patches.
- `ExportRewardRequirementCountFingerprint` finds the requirements class by its `toString` string and
  both `int` counters by shape, then forces them to 0 with `returnEarly(0)`.

If a fingerprint stops matching, the build fails loudly instead of producing a half-patched APK. Fix
it by dumping the new smali (`apktool d`) and adjusting the shape filters — never by hardcoding an
obfuscated name.

## Build

Needs JDK 21 and a GitHub PAT with the `read:packages` scope — the `app.morphe.patches` Gradle plugin
is only published to GitHub Packages, which requires auth even for public packages (the Gradle Plugin
Portal does *not* have it). Put the credentials in `~/.gradle/gradle.properties` as `gpr.user` /
`gpr.key`, or export `GITHUB_ACTOR` / `GITHUB_TOKEN` (`gh auth login --scopes read:packages`).

```bash
JAVA_HOME=/path/to/jdk-21 ./gradlew :patches:build
```

Without a token the project still compiles if you build `app.morphe:morphe-patcher` once from source
(`./gradlew publishToMavenLocal` in the patcher repo) and compile these sources against that jar with a
plain Kotlin JVM project — that is the path to use for a compile check only, it produces no `.mpp`.

Output: `patches/build/libs/patches-1.0.0.mpp`

## Apply

With [Morphe Desktop](https://github.com/MorpheApp/morphe-desktop) in CLI mode:

```bash
java -jar morphe-desktop-*-all.jar patch --patches patches/build/libs/patches-1.0.0.mpp -o out/ Tracket_Motion_0.9.51.xapk
```

Morphe Manager/Desktop handles the split bundle itself, but the patched app is signed with a
different key than the store build, so **uninstall the Play version first**. If you sign by hand,
every `config.*.apk` split must be signed with the same key as the base or `install-multiple`
rejects the set.

## Notes

- Client-side only. Anything Tracket gates on the server cannot be unlocked here; Play Billing still
  answers, the patched checks just ignore it, so the paywall still says "not subscribed".
- `Unlock pro` makes pro effects/fonts/export unlock available. Pro *badges* in the paywall UI stay as
  they are.
- Verified against 0.9.51 only.
