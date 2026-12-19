# Manifest / build changes applied on top of Tracket 0.9.51

These are the changes NOT carried by the smali in `smali/`. They live only in the
apktool working tree and have to be re-applied to every new base APK by hand.

## 1. Two backup activities (mod8)

```xml
<activity android:exported="true" android:label="Tracket backup"
          android:name="com.tracket.app.ProjectBackupActivity"
          android:theme="@android:style/Theme.DeviceDefault.NoActionBar">
    <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
    </intent-filter>
</activity>
<activity android:exported="true" android:label="Tracket restore"
          android:name="com.tracket.app.ProjectImportActivity"
          android:theme="@android:style/Theme.DeviceDefault.NoActionBar">
    <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
    </intent-filter>
</activity>
```

Insert as siblings of the existing `<activity ... com.tracket.MainActivity>`.

## 2. adb backup (mod9)

```xml
<application android:allowBackup="true" android:debuggable="true" ...>
```

`allowBackup` is already true and both backup rule files exclude nothing. Android 12+
ignores `adb backup` for apps targeting API 31+ unless the app is debuggable, so the
`debuggable` flag is the whole fix. Side effect: ART runs the app in debug mode (slower)
and `adb exec-out run-as com.tracket.app tar cf - .` becomes available.

## 3. versionCode / versionName

Both are in `apktool.yml` **and** every split manifest must match or the install fails
("APK is invalid"):

- `apktool.yml` -> `versionInfo.versionCode`, `versionInfo.versionName`
- each `config.*.apk` decoded tree -> `apktool.yml` **and** `AndroidManifest.xml`
  (`config.arm64_v8a` has `android:versionCode` inline; `apktool.yml` alone is ignored)
- delete `<split>/original/AndroidManifest.xml` before rebuilding, or apktool reuses the
  stale copy

Values used so far: 256 (mod7), 257 (mod8), 258 (mod9).

## Build order that worked

1. `apktool d -f -o w <base.apk>` (start from an already-modded base if you want the
   earlier smali patches kept — decompiling the pristine 0.9.51 loses them)
2. copy `backup-activity/smali/com/tracket/app/*.smali` into `w/smali_classes3/`
   — **classes3, not classes2**: classes2.dex is at ~65.5k method ids and adding these
   six classes overflows the 16-bit method index
3. apply the manifest edits above
4. `apktool b -r w -o check.apk` first (fast, no aapt2) to catch smali syntax errors
5. `apktool b w -o base_unsigned.apk` (~7 min)
6. rebuild every split with the new versionCode, zipalign -p 4 all 18, apksigner them
   all with tracket.keystore, repack as `.xapk` with **ZIP_STORED** (matching the
   original bundle; deflate shrinks it 23 MB but is not what APKPure/Play ship)
