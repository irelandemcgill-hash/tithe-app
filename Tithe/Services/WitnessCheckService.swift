import Foundation

// MARK: - WitnessCheckResponse

/// The witnessCheck callable's answer, decoded defensively.
///
/// Witness Slice 3, Task 5 — the client seam. No view consumes this yet;
/// Slice 4's settlement wiring will. The decode is the pure surface pinned
/// by WitnessCheckServiceTests.
///
/// THE SAFETY FLOOR: an outcome this client does not recognize — a new
/// server string, a malformed payload, garbage — is named `.unknown`,
/// NEVER a crash, and NEVER a match. A match exists only when the server
/// said "match" AND its payload decodes completely; the client never
/// fabricates the one value that settles an obligation.
struct WitnessCheckResponse: Equatable {

    enum Outcome: Equatable {
        /// The server witnessed the transfer. Carries Slice 1's match shape.
        case match(WitnessMatch)
        /// The drain ran; no qualifying credit.
        case noMatch
        /// The item has not granted the Transactions consent — the caller
        /// routes to the D1 prompt or the attestation path (Slice 4).
        case notConsented
        /// A previously pending match's posted form disagreed with it but
        /// still qualifies — the match is reconciled to the posted
        /// transaction (Slice 4's reconcile).
        case updated(WitnessMatch)
        /// A previously pending match's posted form disagreed and no longer
        /// qualifies — the obligation re-surfaces (Slice 4's reconcile).
        case withdrawn
        /// Anything else, named. Treated by all callers as "not settled".
        case unknown(String)
    }

    let outcome: Outcome
    let refreshUnsupported: Bool
    /// What the client may offer for this obligation right now (Task 2's
    /// Ruling C attestation gate). Absent or unrecognized decodes to
    /// `.available` — the SAFE default, because `.available` means
    /// attestation is NOT offered; defaulting to a restrictive-sounding case
    /// here would be the mistake that leaks attestation to members whose
    /// bank can still be witnessed normally.
    let capability: WitnessCapability
    /// C-5 (ENG-3 C-2's client half, register §T addendum 60). The server's answer for EVERY
    /// obligation the call carried, keyed by obligation id (`index.js` `results`). Plaid reports
    /// a bank change once, so the answer for an obligation this check was not about is the only
    /// time the app hears it. Each entry is decoded by the same head decoder, so the safety floor
    /// above holds per entry: anything unreadable is `.unknown`, never a match. `[:]` when absent.
    var results: [String: Outcome] = [:]

    /// Hunt #5(a) (2026-09-20). An undecodable answer is the one place this service can be wrong
    /// without anyone knowing: the cursor has already advanced, the billed refresh is spent, and
    /// the member's window keeps running. `.error` because it is one. The OUTCOME STRING only —
    /// never the payload, which carries amounts and account facts.
    private static func logUnknown(_ outcome: String, at site: StaticString) {
        // F11 (whole-plan review, 2026-09-20): `outcome` is server-supplied and was logged at
        // `privacy: .public`, not verified as a closed server enum — default (private)
        // interpolation is the safe assumption for any server-controlled string.
        TitheLog.general.error("WitnessCheckService: undecodable answer '\(outcome)' at \(String(describing: site), privacy: .public)")
    }

    /// Decode the callable's raw result (`HTTPSCallableResult.data`).
    static func decode(_ raw: Any?) -> WitnessCheckResponse {
        var response = decodeHead(raw)
        response.results = decodeResults((raw as? [String: Any])?["results"])
        return response
    }

    /// C-5. One head decode per entry: an entry is `{outcome, match?}`, the head's own shape.
    private static func decodeResults(_ raw: Any?) -> [String: Outcome] {
        guard let entries = raw as? [String: Any] else { return [:] }
        var results: [String: Outcome] = [:]
        for (obligationID, entry) in entries {
            results[obligationID] = decodeHead(entry, malformedSite: "decode.resultsEntry").outcome
        }
        return results
    }

    /// The head: the PRIMARY obligation's answer, and the shape of every `results` entry.
    /// `malformedSite` names where an undecodable shape came from, so a bad `results` entry is
    /// not logged as a bad top level (C-5 fix round, payments review nit).
    private static func decodeHead(_ raw: Any?,
                                   malformedSite: StaticString = "decode.malformedTopLevel") -> WitnessCheckResponse {
        guard let dict = raw as? [String: Any],
              let outcomeString = dict["outcome"] as? String else {
            logUnknown("", at: malformedSite)
            return WitnessCheckResponse(outcome: .unknown(""), refreshUnsupported: false, capability: .available)
        }
        let refreshUnsupported = dict["refreshUnsupported"] as? Bool ?? false
        let capability = (dict["capability"] as? String).flatMap(WitnessCapability.init(rawValue:)) ?? .available

        switch outcomeString {
        case "match":
            guard let match = decodeMatch(dict["match"]) else {
                // The server said match but the payload cannot be read —
                // never invent the value that settles an obligation.
                logUnknown(outcomeString, at: "decode.match")
                return WitnessCheckResponse(outcome: .unknown(outcomeString),
                                            refreshUnsupported: refreshUnsupported, capability: capability)
            }
            return WitnessCheckResponse(outcome: .match(match),
                                        refreshUnsupported: refreshUnsupported, capability: capability)
        case "noMatch":
            return WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: refreshUnsupported, capability: capability)
        case "notConsented":
            return WitnessCheckResponse(outcome: .notConsented, refreshUnsupported: refreshUnsupported, capability: capability)
        case "withdrawn":
            return WitnessCheckResponse(outcome: .withdrawn, refreshUnsupported: refreshUnsupported, capability: capability)
        case "updated":
            guard let match = decodeMatch(dict["match"]) else {
                // Same discipline as "match": a malformed payload is unknown,
                // never a fabricated settlement.
                logUnknown(outcomeString, at: "decode.updated")
                return WitnessCheckResponse(outcome: .unknown(outcomeString),
                                            refreshUnsupported: refreshUnsupported, capability: capability)
            }
            return WitnessCheckResponse(outcome: .updated(match),
                                        refreshUnsupported: refreshUnsupported, capability: capability)
        default:
            logUnknown(outcomeString, at: "decode.default")
            return WitnessCheckResponse(outcome: .unknown(outcomeString),
                                        refreshUnsupported: refreshUnsupported, capability: capability)
        }
    }

    /// The match-payload decode shared by `"match"` and `"updated"`. A
    /// partial or malformed payload returns nil so the caller falls back to
    /// `.unknown` — it never fabricates the value that settles an
    /// obligation.
    private static func decodeMatch(_ raw: Any?) -> WitnessMatch? {
        guard let payload = raw as? [String: Any],
              let obligationID = payload["obligationID"] as? String,
              let transactionID = payload["transactionID"] as? String,
              let amount = payload["amount"] as? Double,
              let wasPending = payload["wasPending"] as? Bool else {
            return nil
        }
        return WitnessMatch(obligationID: obligationID,
                            transactionID: transactionID,
                            amount: amount,
                            wasPending: wasPending)
    }
}

// MARK: - WitnessCheckService

import FirebaseFunctions

/// The callable wrapper. Thin: builds the payload (pinned) and decodes the
/// answer (pinned). No UI, no persistence — SettlementService owns those.
struct WitnessCheckService {

    /// FD-123(c), PROPOSED 2026-09-19 — NOT YET RULED BY THE FOUNDER.
    ///
    /// The server's own cap (`MAX_OBLIGATIONS_PER_CALL`, `backend/functions/
    /// index.js`). The client never builds a request the server will refuse
    /// outright; a member past this many unsettled money obligations is far
    /// outside the product's shape either way.
    static let maxObligationsPerCall = 25

    /// The member's OTHER unsettled money obligations, oldest first.
    ///
    /// Obligations live on the device (`ConsequenceStore`, a UserDefaults
    /// blob), so the server cannot enumerate them — this is how it learns the
    /// list it must resolve against one drain before the sync cursor advances.
    /// Still WHAT to check and never HOW: the window stays the server's law.
    ///
    /// Pure. The grandfather filter is `ObligationSurface`'s own
    /// (`triggeredAt >= witnessLaunchDate`): a record that never gates is not
    /// worth a server loop either.
    ///
    /// C-5: also a record verified on a pending transfer (`witnessWasPending`), after every live
    /// one, because the server can still withdraw it and the app hears that only in `results`.
    static func others(besides record: ConsequenceRecord,
                       in records: [ConsequenceRecord],
                       now: Date) -> [ConsequenceRecord] {
        let eligible = records.filter { other in
            guard other.id != record.id,
                  other.method == .future,
                  other.triggeredAt >= ObligationPolicy.witnessLaunchDate else { return false }
            switch ObligationPolicy.state(of: other, now: now) {
            case .outstanding, .pendingWitness, .lapsed: return true
            // C-5 (register §T addendum 60): settled on a PENDING sighting, so the server can
            // still take it back (ENG-3 C-2), and Plaid reports that removal once, to whichever
            // check drains it. Never a posted or attested settlement.
            case .verified: return other.witnessWasPending == true
            case .notAnObligation, .attested: return false
            }
        }
        // Live first, then pending-held, each oldest first: the cap (`payload`) cuts from the end,
        // so it never drops a live obligation for one already settled. The server re-sorts.
        let isHeld = { (r: ConsequenceRecord) in r.witnessWasPending == true }
        return eligible.filter { !isHeld($0) }.sorted { $0.triggeredAt < $1.triggeredAt }
             + eligible.filter(isHeld).sorted { $0.triggeredAt < $1.triggeredAt }
    }

    private static func entry(_ record: ConsequenceRecord) -> [String: Any] {
        [
            "obligationID": record.id.uuidString,
            "amount": record.amountOrGoal,
            "incurredAt": record.triggeredAt.timeIntervalSince1970,
        ]
    }

    /// The legacy triple is unchanged and still names the PRIMARY obligation,
    /// so a server that has never heard of `obligations` answers exactly what
    /// it answers today. `obligations` is additive, primary first.
    static func payload(for record: ConsequenceRecord, refresh: Bool,
                        others: [ConsequenceRecord] = []) -> [String: Any] {
        var payload = entry(record)
        payload["refresh"] = refresh
        payload["obligations"] = ([record] + others)
            .prefix(maxObligationsPerCall)
            .map(entry)
        return payload
    }

    func check(obligation record: ConsequenceRecord, refresh: Bool,
               others: [ConsequenceRecord] = []) async throws -> WitnessCheckResponse {
        let callable = Functions.functions().httpsCallable("witnessCheck")
        let result = try await callable.call(Self.payload(for: record, refresh: refresh, others: others))
        return WitnessCheckResponse.decode(result.data)
    }
}
