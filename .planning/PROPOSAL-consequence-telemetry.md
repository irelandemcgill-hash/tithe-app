# Proposal — Consequence-engagement telemetry — ✅ CONVERTED 2026-07-07

*Founder approved the money-line ("approve the telemetry proposal's one money-line"); full rollout landed same day: service + 8 tests + all three call sites. Suite 475/0/4. Kept for provenance.*

*2026-07-07. Staged per ENGINEERING-METHOD §Multi-session governance: two of the three call
sites live inside `ConsequenceService.trigger` — money-execution code — which hard-stops
autonomous edits even under blanket grants. Everything below is paste-ready; converting it is
one founder "approved" away, and the non-gated pieces can land the same hour.*

## Why (from the competitive-intelligence brief)
The consequence engine is the research moat. Without armed/fired/re-armed counts **by
consequence type**, launch-cohort data can't answer the only three questions that matter:
which stake types members choose, which actually fire, and whether a fired consequence ends
engagement or deepens it. Retrofitting after launch loses the day-one cohort forever.

## Design (mirrors the shipped `ActivationMilestones` pattern exactly)
New file `Tithe/Services/ConsequenceTelemetry.swift` — counters, not milestones:
- `static func record(_ event: Event, method: TitheMethod?)` with
  `enum Event: String { case armed, fired, rearmed }`.
- Local: increment `tithe.telemetry.<event>.<methodRawValue>` in App-Group defaults.
- Mirror: `users/{uid}` merge-set of `telemetry.<event>_<methodKey>` via
  `FieldValue.increment(1)` — same fire-and-forget, offline-tolerant posture as
  `ActivationMilestones.mirrorToFirestore` (no new rules needed: owner-only writes already
  allowed on own user doc).
- Zero UI, zero behavior change, zero PII beyond the already-stored method choice.
- Tests: pure key-construction + increment table tests (`ConsequenceTelemetryTests`).

## The three call sites
1. **armed** — `SessionService.startSession` success path, after the session actually starts
   (the same spot that stamps `SessionSource`). *NOT money-gated* — session lifecycle code.
2. **fired** — `ConsequenceService.trigger(method:titheAmount:...)` (Services/ConsequenceService.swift:16
   and the :125 overload), first line after the method dispatch resolves — one
   `ConsequenceTelemetry.record(.fired, method: method)` line. **Money-gated: founder converts.**
   Observation-only; inserted before any rail call so it can't alter transfer behavior.
3. **rearmed** — `SessionService.startSession` success path when
   `ConsequenceStore` holds a prior fired record (any method). *NOT money-gated.*

## Rollout
- Land the service + tests + call sites 1 and 3 immediately on approval of this doc.
- Call site 2 is a single line in a money file: founder pastes or says "approved" and a
  session applies it with the suite gate.
- Brand check: no member-facing surface changes; nothing to route through CMO.
