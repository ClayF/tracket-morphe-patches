package app.tracket.patches

import app.morphe.patcher.patch.patch
import app.morphe.patcher.util.returnEarly
import app.tracket.patches.shared.Constants

/**
 * 1080p, 4K, high bitrate and pro editing features no longer demand rewarded ads.
 *
 * The export sheet builds an `ExportRewardRequirements` value: a set of gates
 * (ADVANCED_EDITING, EXPORT_1080_OR_HIGHER, WATERMARK_REMOVAL, EXPORT_4K, HIGH_BITRATE) plus the
 * count of already earned rewards. `a()` is `gates.size - earned`, i.e. how many more ads are
 * required, and `0` means the export is unlocked. Forcing both counters to 0 is what a pro
 * entitlement would produce, so the sheet stops showing
 * "Export is locked because this project uses Express features or export options".
 */
@Suppress("unused")
val unlockExportOptionsPatch = patch(
    name = "Unlock export options",
    description = "Unlock 1080p/4K exports, high bitrate and advanced editing without rewarded ads.",
    default = true
) {
    compatibleWith(Constants.TRACKET)

    execute {
        ExportRewardRequirementCountFingerprint.matchAll(1..3).forEach { match ->
            match.method.returnEarly(0)
        }
    }
}
