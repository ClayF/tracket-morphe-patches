package app.tracket.patches

import app.morphe.patcher.extensions.InstructionExtensions.addInstruction
import app.morphe.patcher.patch.patch
import app.tracket.patches.shared.Constants
import com.android.tools.smali.dexlib2.iface.instruction.FiveRegisterInstruction

/**
 * Forces the app wide pro flag to true.
 *
 * This is the only patch that needs to exist for pro gated features: the other patches are
 * smaller fallbacks in case the flow shape changes.
 */
@Suppress("unused")
val unlockProPatch = patch(
    name = "Unlock pro",
    description = "Unlocks every pro feature by forcing the app's entitlement flag to true.",
    default = true
) {
    compatibleWith(Constants.TRACKET)

    execute {
        ProFlowFingerprint.let { fingerprint ->
            // Filter 0 is the `Boolean.valueOf(Z)` that boxes the flag: overwrite its input.
            val valueOf = fingerprint.instructionMatches.first()
            val call = valueOf.getInstruction<FiveRegisterInstruction>()
            require(call.registerCount == 1) { "Unexpected Boolean.valueOf arity: ${call.registerCount}" }
            val register = call.registerC

            // const/4 only encodes v0-v15.
            val load = if (register <= 0xF) {
                "const/4 v$register, 0x1"
            } else {
                "const/16 v$register, 0x1"
            }

            fingerprint.method.addInstruction(valueOf.index, load)
        }
    }
}
