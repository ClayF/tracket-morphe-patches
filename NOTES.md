# Tracket 0.9.51 — mod notes

Patches in `patches/` are the Morphe patch set (pro / watermark / ads / export options /
PairIP). Everything below is what was applied *outside* Morphe, straight to the
apktool tree, and has to be re-applied to the next base APK by hand.

## Per-build history

| build | versionCode | what |
|---|---|---|
| mod7 | 256 | the five Morphe patches as plain smali, re-signed |
| mod8 | 257 | + two launcher activities (Tracket backup / Tracket restore) — **removed in mod10** |
| mod9 | 258 | + `android:debuggable="true"` so `adb backup` works |
| mod10 | 259 | mod9 minus the backup/restore activities |

## Manifest deltas still in effect

```xml
<application android:allowBackup="true" android:debuggable="true" ...>
```

`allowBackup` is already true and both backup rule files exclude nothing. Android 12+
ignores `adb backup` for apps targeting API 31+ unless the app is debuggable, so the
`debuggable` flag is the whole fix. Side effects: ART runs the app in debug mode
(slower), and `adb exec-out run-as com.tracket.app tar cf - .` becomes available.

    adb backup -f tracket.ab -apk com.tracket.app

## versionCode / versionName

Both live in `apktool.yml` **and** every split manifest must match or the install fails
("APK is invalid"):

- `apktool.yml` -> `versionInfo.versionCode`, `versionInfo.versionName`
- each `config.*.apk` decoded tree -> its `apktool.yml` **and** its `AndroidManifest.xml`
  (`config.arm64_v8a` carries `android:versionCode` inline; `apktool.yml` alone is ignored)
- delete `<split>/original/AndroidManifest.xml` or apktool reuses the stale copy

## Build order that worked

1. `apktool d -f -o w <base.apk>` — start from an already-modded base to keep the earlier
   smali patches; decompiling the pristine 0.9.51 loses them
2. apply the manifest deltas above
3. bump versionCode/versionName in `w/apktool.yml`
4. `apktool b -r w -o check.apk` first (fast, skips aapt2) to catch smali syntax errors
5. `apktool b w -o base_unsigned.apk` (~7 min)
6. rebuild every split with the new versionCode, `zipalign -p 4` all 18, apksigner all 18
   with tracket.keystore, repack as `.xapk` with **ZIP_STORED** (what APKPure/Play ship;
   deflate saves 23 MB but changes the bundle layout)

## Things that bit me

- `classes2.dex` sits at ~65.5k method ids in 0.9.51. New classes must go in
  `smali_classes3/`; otherwise smali fails with `Unsigned short value out of range: 65536`
  on an unrelated existing method.
- `if-gt`/`if-ge` take two registers — `if-gt v1, 0x0, :label` does not assemble.
- `invoke-direct` caps at 5 registers; a 6-arg constructor needs `invoke-direct/range`.
- build-tools 29 `dexdump` rejects dex 040; parse the header/checksum yourself to verify.
- Signing key: `../Tracket/tracket.keystore`, alias `tracket`, password `tracket123`.
