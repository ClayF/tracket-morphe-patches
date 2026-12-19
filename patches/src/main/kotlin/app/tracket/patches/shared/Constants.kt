package app.tracket.patches.shared

import app.morphe.patcher.patch.ApkFileType
import app.morphe.patcher.patch.AppTarget
import app.morphe.patcher.patch.Compatibility

object Constants {
    val TRACKET = Compatibility(
        name = "Tracket",
        packageName = "com.tracket.app",
        // Tracket ships as an XAPK split bundle (base + arm64 + config splits).
        apkFileType = ApkFileType.XAPK,
        appIconColor = 0x0B0B0F,
        targets = listOf(
            // Version the patches were developed against.
            AppTarget(version = "0.9.51"),
            // Any later version, matched by fingerprint rather than by name.
            AppTarget(version = null, isExperimental = true),
        ),
    )
}
