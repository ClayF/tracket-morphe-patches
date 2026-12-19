package app.tracket.patches

import app.morphe.patcher.Fingerprint
import app.morphe.patcher.InstructionLocation.MatchAfterImmediately
import app.morphe.patcher.InstructionLocation.MatchAfterLast
import app.morphe.patcher.InstructionLocation.MatchAfterWithin
import app.morphe.patcher.InstructionLocation.MatchFirst
import app.morphe.patcher.fieldAccess
import app.morphe.patcher.methodCall
import app.morphe.patcher.opcode
import app.morphe.patcher.string
import com.android.tools.smali.dexlib2.Opcode
import com.android.tools.smali.dexlib2.iface.reference.FieldReference
import com.android.tools.smali.dexlib2.iface.instruction.ReferenceInstruction

/*
 * All fingerprints here avoid obfuscated class and method names on purpose:
 * Tracket is R8 obfuscated and every short name changes between releases.
 */

/**
 * The grant record -> `Boolean isPro` flow collector.
 *
 * A local, signed "grant" record is verified (signature, install id, flag bit) and the result is
 * boxed with `Boolean.valueOf(Z)` and emitted as the app wide pro flag. Every consumer (watermark
 * policy, ad eligibility, effect locks, UI state) reads this one flow, so forcing this emit to true
 * unlocks everything that is gated client side.
 */
internal object ProFlowFingerprint : Fingerprint(
    returnType = "Ljava/lang/Object;",
    parameters = listOf("Ljava/lang/Object;", "L"),
    interfaces = listOf("Lnq3;"),
    filters = listOf(
        // The last Boolean instantiation of the method is the one that is emitted.
        methodCall(
            definingClass = "Ljava/lang/Boolean;",
            name = "valueOf",
            location = MatchAfterLast()
        ),
        opcode(Opcode.MOVE_RESULT_OBJECT, MatchAfterImmediately()),
        // The boxed flag is stored on the continuation object before it is emitted.
        fieldAccess(
            opcode = Opcode.IPUT,
            definingClass = "L",
            type = "I",
            location = MatchAfterWithin(2)
        ),
        methodCall(
            definingClass = "Lnq3;",
            name = "emit",
            location = MatchAfterWithin(3)
        ),
    ),
    // Only the grant collector reads the flag bit of the grant record.
    custom = { method, _ ->
        method.implementation?.instructions?.any { instruction ->
            instruction is ReferenceInstruction &&
                (instruction.reference as? FieldReference)?.let { reference ->
                    reference.definingClass == "Lm17;" && reference.name == "e"
                } == true
        } == true
    }
)

/**
 * Class of the export watermark policy, found by a string only that class contains.
 */
internal object WatermarkPolicyClassFingerprint : Fingerprint(
    strings = listOf("ExportWatermarkPolicy(isEnabled=")
)

/**
 * `ExportWatermarkPolicy.a()`: returns whether a watermark must be burned into the export.
 * Shape: `iget-boolean a; if-eqz; iget-boolean b; if-nez; ...`.
 */
internal object WatermarkDecisionFingerprint : Fingerprint(
    classFingerprint = WatermarkPolicyClassFingerprint,
    returnType = "Z",
    parameters = listOf(),
    filters = listOf(
        fieldAccess(
            opcode = Opcode.IGET_BOOLEAN,
            definingClass = "this",
            type = "Z",
            location = MatchFirst()
        ),
        opcode(Opcode.IF_EQZ, MatchAfterImmediately()),
        fieldAccess(
            opcode = Opcode.IGET_BOOLEAN,
            definingClass = "this",
            type = "Z",
            location = MatchAfterWithin(2)
        ),
        opcode(Opcode.IF_NEZ, MatchAfterWithin(2)),
    )
)

/**
 * Ad eligibility helper: `(adsEnabled: Boolean, isPro: Boolean, consentGiven: Boolean)` returning
 * an eligibility holder. Forcing `isPro` to true makes it report `PRO` and no ads are loaded.
 */
internal object AdEligibilityFingerprint : Fingerprint(
    returnType = "L",
    parameters = listOf("Z", "Z", "Z"),
    filters = listOf(
        fieldAccess(
            opcode = Opcode.SGET_OBJECT,
            definingClass = "Lcom/tracket/ads/AdEligibilityReason;"
        )
    )
)

/**
 * PairIP license guard (Google's app guard). Both of these launchers are the only places that
 * block startup with the "get the app on Play Store" dialog, so stubbing them is enough.
 */
internal object LicenseErrorDialogFingerprint : Fingerprint(
    definingClass = "Lcom/pairip/licensecheck/LicenseClient;",
    name = "startErrorDialogActivity",
    isStatic = false,
    returnType = "V",
    parameters = listOf()
)

internal object LicensePaywallFingerprint : Fingerprint(
    definingClass = "Lcom/pairip/licensecheck/LicenseClient;",
    name = "startPaywallActivity",
    isStatic = false,
    returnType = "V",
    parameters = listOf("Landroid/app/PendingIntent;")
)

/**
 * Class of the export reward requirements, found by its own toString string.
 */
internal object ExportRewardRequirementsClassFingerprint : Fingerprint(
    strings = listOf("ExportRewardRequirements(gates=")
)

/**
 * Both counters of the requirements value: `a()` (ads still required) and `b()` (total gates).
 */
internal object ExportRewardRequirementCountFingerprint : Fingerprint(
    classFingerprint = ExportRewardRequirementsClassFingerprint,
    returnType = "I",
    parameters = listOf()
)
