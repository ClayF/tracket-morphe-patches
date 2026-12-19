package app.tracket.patches

import app.morphe.patcher.patch.patch
import app.morphe.patcher.util.returnEarly
import app.tracket.patches.shared.Constants

/**
 * Exports never carry a watermark.
 *
 * Independent of the pro flag, so it also keeps working for the rewarded ad path.
 */
@Suppress("unused")
val removeWatermarkPatch = patch(
    name = "Remove watermark",
    description = "Never burn a watermark into exports.",
    default = true
) {
    compatibleWith(Constants.TRACKET)

    execute {
        WatermarkDecisionFingerprint.method.returnEarly(false)
    }
}
