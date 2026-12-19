# Project backup / restore (not a Morphe patch)

Adds two launcher entries — **Tracket backup** and **Tracket restore** — that zip every project
out to a file the user picks, and restore one back. This is plain smali injected with `apktool`,
not a Morphe patch, because it adds a new Activity + manifest entries rather than rewriting an
existing method.

## What gets backed up

| Zip prefix | Source on device |
|---|---|
| `data/projects/` | `getDataDir()/projects` — project folders + thumbnails |
| `data/databases/` | `getDataDir()/databases` — the Room DB (`database`, `-wal`, `-shm`) |
| `data/shared_prefs/` | `getDataDir()/shared_prefs` |
| `data/files/` | `getDataDir()/files` |
| `ext/works/` | `getExternalFilesDir(null)/works` |

`cache/`, `code_cache/` and `no_backup/` are skipped. Restore merges over what is already there
(same project id overwrites), it does not wipe first.

## Why these paths

They are the app's own constants, read out of `r12.smali` (`getDataDir()` + `"projects"`,
`getExternalFilesDir(null)` + `"works"`) and `AppDatabase.smali` (`Room.databaseBuilder(..., "database")`).
Nothing is keyed on obfuscated class names, so the smali compiles unchanged against a new release —
only the two path constants would need re-checking.

## Apply

```bash
apktool d -f -o w base.apk
cp -r backup-activity/smali/com w/smali_classes3/com/
# add to AndroidManifest.xml, inside <application>:
#   <activity android:exported="true" android:label="Tracket backup"
#             android:name="com.tracket.app.ProjectBackupActivity"
#             android:theme="@android:style/Theme.DeviceDefault.NoActionBar">
#       <intent-filter>
#           <action android:name="android.intent.action.MAIN"/>
#           <category android:name="android.intent.category.LAUNCHER"/>
#       </intent-filter>
#   </activity>
#   (same again for ProjectImportActivity / "Tracket restore")
apktool b w -o base_patched.apk
```

## Gotchas

- **Put the classes in `smali_classes3`, not `smali_classes2`.** `classes2.dex` sits at ~65.5k
  method ids in 0.9.51; adding six classes there overflows the 16-bit method index and smali fails
  with `Unsigned short value out of range: 65536` on an unrelated method (`ModelType->values()`).
- `if-gt` / `if-ge` take two registers — `if-gt v1, 0x0, :label` does not assemble. Use `if-lez`.
- `invoke-direct` caps at 5 registers; the `UiPost` constructor needs `invoke-direct/range`.
- Bump `versionCode` in **every** split, including `config.arm64_v8a`, whose manifest carries an
  explicit `android:versionCode` that `apktool.yml` does not override.
