package app.tracket.patches

import app.morphe.patcher.extensions.InstructionExtensions.addInstructions
import app.morphe.patcher.patch.patch
import app.tracket.patches.shared.Constants

private const val LICENSE_CLIENT = "Lcom/pairip/licensecheck/LicenseClient;"
private const val LICENSE_STATE = "Lcom/pairip/licensecheck/LicenseClient\$LicenseCheckState;"

/**
 * Silences the PairIP ("Google Play licensing") guard.
 *
 * Tracket is protected with PairIP and its `Application` class verifies the Play license on every
 * cold start. A sideloaded, unpurchased install fails that check, which pops a "get the app on Play
 * Store" dialog and then shuts the app down. Both paths that show the blocking UI are stubbed to
 * short circuit into the `FULL_CHECK_OK` state instead.
 */
@Suppress("unused")
val pairIpLicensePatch = patch(
    name = "Disable PairIP license check",
    description = "Stops the Play licensing guard from blocking startup with a \"get the app on Play Store\" dialog.",
    default = true
) {
    compatibleWith(Constants.TRACKET)

    execute {
        val stub = """
            sget-object t0, $LICENSE_STATE->FULL_CHECK_OK:$LICENSE_STATE
            sput-object t0, $LICENSE_CLIENT->licenseCheckState:$LICENSE_STATE
            return-void
        """

        LicenseErrorDialogFingerprint.methodOrNull?.addInstructions(0, stub)
        LicensePaywallFingerprint.methodOrNull?.addInstructions(0, stub)
    }
}
