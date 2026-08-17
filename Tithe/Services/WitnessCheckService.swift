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
        /// Anything else, named. Treated by all callers as "not settled".
        case unknown(String)
    }

    let outcome: Outcome
    let refreshUnsupported: Bool

    /// Decode the callable's raw result (`HTTPSCallableResult.data`).
    static func decode(_ raw: Any?) -> WitnessCheckResponse {
        guard let dict = raw as? [String: Any],
              let outcomeString = dict["outcome"] as? String else {
            return WitnessCheckResponse(outcome: .unknown(""), refreshUnsupported: false)
        }
        let refreshUnsupported = dict["refreshUnsupported"] as? Bool ?? false

        switch outcomeString {
        case "match":
            guard let payload = dict["match"] as? [String: Any],
                  let obligationID = payload["obligationID"] as? String,
                  let transactionID = payload["transactionID"] as? String,
                  let amount = payload["amount"] as? Double,
                  let wasPending = payload["wasPending"] as? Bool else {
                // The server said match but the payload cannot be read —
                // never invent the value that settles an obligation.
                return WitnessCheckResponse(outcome: .unknown(outcomeString),
                                            refreshUnsupported: refreshUnsupported)
            }
            let match = WitnessMatch(obligationID: obligationID,
                                     transactionID: transactionID,
                                     amount: amount,
                                     wasPending: wasPending)
            return WitnessCheckResponse(outcome: .match(match),
                                        refreshUnsupported: refreshUnsupported)
        case "noMatch":
            return WitnessCheckResponse(outcome: .noMatch, refreshUnsupported: refreshUnsupported)
        case "notConsented":
            return WitnessCheckResponse(outcome: .notConsented, refreshUnsupported: refreshUnsupported)
        default:
            return WitnessCheckResponse(outcome: .unknown(outcomeString),
                                        refreshUnsupported: refreshUnsupported)
        }
    }
}
