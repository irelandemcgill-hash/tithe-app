import Foundation

// MARK: - SessionPhase

/// Represents the current phase of a focus session.
/// The state machine transitions: idle -> setup -> active -> completed (or earlyExit).
/// Note: a `completing` transient state was removed — the app transitions directly
/// from active to completed when the timer reaches zero.
enum SessionPhase: Equatable {
    /// No active session. Default state.
    case idle

    /// User is configuring session parameters (duration, apps). Not yet started.
    case setup

    /// Session is running. scheduledEnd is the wall-clock time when the timer expires.
    case active(scheduledEnd: Date)

    /// Member tapped "Unlock options" on the shield screen — reviewing commitUnlock
    /// (the exit chain's new leading gate) before deciding whether to keep going or
    /// end now. NOT terminal; shields stay up the whole time (core-loop-rebuild §3:
    /// `isActive == true`) — nothing about the session's protection changes just
    /// because the member is looking at the door. Resolves to `.active` ("Keep
    /// reclaiming") or `.earlyExitPending` ("End now"). A kill here resumes
    /// `.active` on relaunch, same as the other pre-money gates (§3).
    case earlyExitUnlock

    /// ShieldActionExtension wrote earlyExitRequested flag — waiting for Gate 2 confirmation.
    /// Not terminal: user can choose "Stay Focused" (re-applies shields) or "Pay My Tithe" (confirms exit).
    case earlyExitPending

    /// User slid to confirm in Gate 2 (13 Exit warning) — now reviewing the exact
    /// money consequence on the 14 Exit confirm screen. NOT terminal and NOT active:
    /// shields stay up and nothing moves until the explicit "Confirm and step away"
    /// (-> .earlyExit) or "Go back" (-> reapplyShields, resume). Non-fitness only.
    case earlyExitConfirm

    /// User confirmed the tithe on 14 — the consequence has fired. Terminal; the
    /// 16 Receipt is shown.
    case earlyExit

    /// Fitness user confirmed early exit — now choosing between charity donation or two-day carry-forward.
    case fitnessExitDecision

    /// Session ended naturally (timer reached zero). Terminal state — user must dismiss to return to idle.
    case completed

    /// Fitness consequence active — shields still blocking while user works toward their fitness goal.
    /// The session clock is in the past but shields remain until goal met or DeviceActivity intervalDidEnd.
    case fitnessConsequenceActive(scheduledEnd: Date)

    /// Fitness goal met — shields cleared, consequence recorded as .completed.
    case fitnessConsequenceCompleted

    /// Session timer expired during fitness consequence — shields cleared by intervalDidEnd.
    case fitnessConsequenceExpired

    // MARK: - Computed Properties

    /// True whenever shields are up: a running focus session OR an active fitness
    /// consequence. This is the right question for shield-facing and presentation
    /// callers ("are the member's apps blocked right now?").
    ///
    /// It is the WRONG question for anything that reasons about the session clock —
    /// use `isRunningFocusSession` there. See that property for what conflating the
    /// two cost.
    ///
    /// Exhaustive (core-loop-rebuild §5): no `default:`, so a future case fails to
    /// compile here instead of silently falling through to `false`. `.earlyExitUnlock`
    /// is explicitly `true` — the controller ruling that shields stay up while the
    /// member reviews commitUnlock (§3). `.earlyExitPending`/`.earlyExitConfirm` keep
    /// their existing `false` classification; this insertion does not relitigate them.
    var isActive: Bool {
        switch self {
        case .active, .fitnessConsequenceActive, .earlyExitUnlock:
            return true
        case .idle, .setup, .earlyExitPending, .earlyExitConfirm, .earlyExit,
             .fitnessExitDecision, .completed, .fitnessConsequenceCompleted,
             .fitnessConsequenceExpired:
            return false
        }
    }

    /// True only for a focus session that is genuinely still running against its
    /// own clock — deliberately excluding `.fitnessConsequenceActive`, whose
    /// scheduled end is in the past and whose lifecycle belongs to
    /// FitnessConsequenceService, not to the session timer.
    ///
    /// Added build 27 (audit P0-3). `reconcile()` used `isActive`, so every app
    /// foreground during an earn-back window overwrote the consequence phase with
    /// `.active`, orphaned the goal-met handoff, and recorded a broken session as
    /// completed. Any new caller that asks "should I resume/complete the timer?"
    /// wants this property, not `isActive`.
    ///
    /// Exhaustive (core-loop-rebuild §5): `.earlyExitUnlock` is `false` here —
    /// shields are up (see `isActive`) but the session clock has not resumed
    /// counting against `.active`'s own scheduledEnd until `keepReclaiming()` runs.
    var isRunningFocusSession: Bool {
        switch self {
        case .active:
            return true
        case .idle, .setup, .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm,
             .earlyExit, .fitnessExitDecision, .completed, .fitnessConsequenceActive,
             .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            return false
        }
    }

    /// True whenever shields must NOT come down — the OS-facing question for
    /// the Live Activity seam, and stricter than `isActive`. It differs from
    /// `isActive` on exactly two cases: `.earlyExitPending` and
    /// `.earlyExitConfirm`. Both are `isActive == false` (a deliberate,
    /// long-standing classification this insertion does not relitigate — see
    /// `isActive`'s own doc comment), but their doc comments are equally
    /// explicit that shields stay up while the member is in either gate: the
    /// production code confirms it too — `confirmEarlyExit()` does not call
    /// `shieldService.clearShields()` on the `.earlyExitPending` entry, and
    /// `confirmTitheAndExit()` only clears shields on the way OUT of
    /// `.earlyExitConfirm`, never on the way in.
    ///
    /// `.fitnessExitDecision` is the opposite case, worth stating explicitly
    /// because it is easy to mis-classify by analogy with `.earlyExitConfirm`
    /// (both are "reviewing a consequence before it fires"): `confirmEarlyExit()`
    /// calls `shieldService.clearShields()` BEFORE setting
    /// `phase = .fitnessExitDecision`, so by the time this case is ever read,
    /// shields are already down. `false` here is not a guess — it matches
    /// what the production code has already done.
    ///
    /// Core-loop-rebuild §3/§8 ("never let the Live Activity die while
    /// shields are up"): `SessionService.syncPlatformSurfaces` gates the
    /// activity-end hook on this property, not `isActive` — the seam the
    /// unrouted `.earlyExitUnlock`/`.earlyExitPending` transition used to
    /// break, because `syncPlatformSurfaces` matched only the literal
    /// `.active` case rather than asking the phase itself.
    ///
    /// Exhaustive (no `default:`) so a future `SessionPhase` case fails to
    /// compile here instead of silently reporting "shields down" — the
    /// mistake that let a Live Activity end while the member was still
    /// mid-review. Pinned in `CoreLoopPhaseTests`.
    var shieldsUp: Bool {
        switch self {
        case .active, .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm,
             .fitnessConsequenceActive:
            return true
        case .idle, .setup, .earlyExit, .fitnessExitDecision, .completed,
             .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            return false
        }
    }

    /// True for the phases that should carry a Live Activity — a DELIBERATELY
    /// narrower question than `shieldsUp`. `shieldsUp` is the shields truth
    /// (does the member's device have apps blocked right now); this is a
    /// product/exposure decision about what shows on the Lock Screen and in
    /// the Dynamic Island, and the two are NOT the same question.
    ///
    /// `true` for `.active` and the three exit-chain gates
    /// (`.earlyExitUnlock`/`.earlyExitPending`/`.earlyExitConfirm`) — spec §3's
    /// survival ruling names exactly this set ("Live Activity survives the
    /// exit chain"). `false` for everything else, INCLUDING
    /// `.fitnessConsequenceActive`, on purpose: the pre-rebuild code's own
    /// comment at this seam stated "the consequence window is an in-app
    /// moment, and the activity going quiet when the session resolves is
    /// part of the restraint" — that is deliberate product intent, not an
    /// oversight, and spec §3 names only the exit chain, not the fitness
    /// earn-back window. Surfacing a member's earn-back countdown on the Lock
    /// Screen would be a real product change nobody has approved; the founder
    /// can flip this later if that changes; this property is where that flip
    /// happens, not `shieldsUp` (which stays the shields truth regardless).
    ///
    /// Exhaustive (no `default:`), same discipline as `shieldsUp`/`isActive`.
    /// `SessionService.platformSurfaceSync` gates the Live Activity on THIS
    /// property, not `shieldsUp`. Pinned in `CoreLoopPhaseTests`.
    var carriesLiveActivity: Bool {
        switch self {
        case .active, .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm:
            return true
        case .idle, .setup, .earlyExit, .fitnessExitDecision, .completed,
             .fitnessConsequenceActive, .fitnessConsequenceCompleted,
             .fitnessConsequenceExpired:
            return false
        }
    }

    /// Returns true for terminal states where the session has definitively ended.
    ///
    /// Exhaustive (core-loop-rebuild §5): no `default:`. `.earlyExitUnlock` is
    /// `false` — nothing about the session has ended just because the member is
    /// reviewing the unlock screen.
    var isTerminal: Bool {
        switch self {
        case .earlyExit, .completed, .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            return true
        case .idle, .setup, .active, .earlyExitUnlock, .earlyExitPending,
             .earlyExitConfirm, .fitnessExitDecision, .fitnessConsequenceActive:
            return false
        }
    }

    /// True for exactly the three exit-chain gate phases (core-loop-rebuild
    /// Task 9, spec §5): `.earlyExitUnlock` (commitUnlock) /
    /// `.earlyExitPending` (exitPending) / `.earlyExitConfirm` (exitConfirm).
    /// This is the single predicate `TitheApp`'s ONE unified
    /// `fullScreenCover` presents on — replacing the two separate covers
    /// `.earlyExitPending`/`.earlyExitConfirm` used to get, and giving
    /// `.earlyExitUnlock` (previously homeless — no cover at all) a home
    /// without adding a third slot. `.fitnessExitDecision` is deliberately
    /// `false`: it keeps its OWN cover unchanged (fitness routes around the
    /// money chain entirely, per `confirmEarlyExit()`'s branch).
    ///
    /// Exhaustive (no `default:`), same discipline as every other
    /// classification on this type — a future `SessionPhase` case must be
    /// reviewed against this set explicitly. Pinned in `CoreLoopPhaseTests`
    /// as a full table (the mutant this guards: dropping `.earlyExitUnlock`
    /// from the switch would leave commitUnlock presenting no cover at all).
    var isExitChainGate: Bool {
        switch self {
        case .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm:
            return true
        case .idle, .setup, .active, .earlyExit, .fitnessExitDecision, .completed,
             .fitnessConsequenceActive, .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            return false
        }
    }
}
