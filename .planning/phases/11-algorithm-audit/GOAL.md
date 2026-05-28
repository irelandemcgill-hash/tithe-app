# Phase 11: Algorithm Audit

## Goal

Users complete a structured audit of the platforms that compete for their attention. The audit surfaces how algorithmic manipulation works on each platform, generates personalized commitments (concrete actions the user chooses), and establishes a recurring check-in cycle. This is the most Margot-aligned feature in the app: intellectual depth over productivity coaching. The app does not tell users their phone use is bad. It helps them see the mechanisms clearly and decide what to do about it.

The Algorithm Audit is what separates Tithe from every other screen time app. Those apps count minutes. This one asks: what is the algorithm actually doing to you, and what will you do about it?

## Depends On

Phase 08 (Auth + SwiftData foundation), Phase 03.1 (Onboarding flow exists)

## Requirements

- AUDIT-01: AuditService that orchestrates the full audit lifecycle: platform selection, question presentation, response recording, commitment generation, and persistence to SwiftData
- AUDIT-02: AuditQuestionBank with per-platform questions about algorithmic manipulation patterns (Instagram's engagement loops, TikTok's variable-ratio reinforcement, YouTube's autoplay, Twitter/X's outrage amplification, etc.). Questions are factual and observational, not judgmental. "Do you notice X?" not "Are you addicted to X?"
- AUDIT-03: Onboarding Screen 3.5 (between redirect selection and sign-in) that walks users through their first audit. Skippable. The audit is a value-add, not a gate.
- AUDIT-04: CommitmentGeneratorService that produces 2-3 actionable commitments per platform based on audit responses. Commitments are concrete: "Turn off autoplay on YouTube" not "Use YouTube less"
- AUDIT-05: Settings entry point for re-taking the audit and viewing audit history
- AUDIT-06: AuditHistoryView showing past audits with platform breakdowns and commitment completion status
- AUDIT-07: 30-day periodic check-in notification reminding users to re-audit. Non-urgent tone: "It has been 30 days. Worth checking in."
- AUDIT-08: Behaviour-triggered check-in when redirect rate increases significantly or a new platform is added to the block list
- AUDIT-09: Firestore mirror writes for audit data (aggregate analytics, not PII)

## Success Criteria

1. User can complete a full algorithm audit during onboarding (or skip it) covering 1-5 selected platforms
2. Each platform presents 4 observational questions about algorithmic manipulation, and the user's responses are persisted in SwiftData via the existing AlgorithmAudit/AuditResponse models
3. After completing questions for all selected platforms, the app generates 2-3 personalized commitments per platform based on responses
4. User can view audit history from Settings, see past audits with platform breakdowns, and track commitment completion
5. User can re-take the audit at any time from Settings
6. 30 days after the last audit, a local notification prompts a check-in with brand-appropriate copy
7. All audit data persists across app restarts (SwiftData) and mirrors to Firestore for aggregate analytics
8. The entire audit flow follows brand voice: observational, factual, no coaching or judgment

## Design Principles

1. **Observe, do not coach.** The audit surfaces patterns. It does not lecture about screen time. "Instagram uses variable-ratio reinforcement to keep you scrolling" is a fact. "You should use Instagram less" is advice Margot did not ask for.

2. **Commitments are the user's, not the app's.** The app generates suggestions. The user selects which ones to keep. The language is "Your commitments" not "Our recommendations."

3. **Intellectual depth over feature breadth.** Four well-crafted questions per platform that reveal real algorithmic mechanics. Not twenty shallow ones that feel like a survey.

4. **Skippable, not ignorable.** The onboarding audit is optional, but the skip action acknowledges the feature exists. "Skip for now" not a silent omission.

5. **Periodic, not persistent.** The 30-day check-in is a quiet nudge. The app does not nag. One notification. If the user does not engage, silence until the next 30-day window.

## Existing Data Layer

The following SwiftData models already exist in SchemaV1 and are fully defined but unused:

- **AlgorithmAudit**: id, completedAt, responses[], commitments[], userProfile relationship
- **PlatformAudit**: id, platform, auditedAt (standalone, no relationship to AlgorithmAudit)
- **AuditResponse**: id, questionText, responseText, recordedAt, audit relationship
- **AuditCommitment**: id, platform, actionDescription, isCompleted, createdAt, completedAt, audit relationship

No SchemaV4 migration is needed. Audit trigger state (pending triggers, last completion date) uses UserDefaults/AppGroup as transient flags. lastAuditCompletedAt can be derived from the AlgorithmAudit relationship.

## Plans

- [ ] 11-01-PLAN.md -- AuditService + AuditQuestionBank + data layer wiring (SwiftData persistence, Firestore mirror)
- [ ] 11-02-PLAN.md -- Onboarding Screen 3.5: audit platform selection, per-platform questions, commitment generation, skippable flow
- [ ] 11-03-PLAN.md -- Settings entry point + AuditHistoryView + re-take flow
- [ ] 11-04-PLAN.md -- Periodic check-in: 30-day UNCalendarNotificationTrigger + behaviour triggers + AuditCheckInView
