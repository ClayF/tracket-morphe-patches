package app.tracket.patches

import app.morphe.patcher.extensions.InstructionExtensions.addInstruction
import app.morphe.patcher.patch.patch
import app.tracket.patches.shared.Constants

/**
 * Ad eligibility always reports pro, so no ad is ever loaded (interstitial, native, app open).
 *
 * The rewarded ad path stays registered, it just is not used anymore once the watermark is gone.
 */
@Suppress("unused")
val removeAdsPatch = patch(
    name = "Remove ads",
    description = "Report the user as pro to the ad eligibility check so no ads are loaded.",
    default = true
) {
    compatibleWith(Constants.TRACKET)

    execute {
        // Parameters are (adsEnabled, isPro, consent): force isPro before the original body runs.
        AdEligibilityFingerprint.method.addInstruction(0, "const/4 p1, 0x1")
    }
}
