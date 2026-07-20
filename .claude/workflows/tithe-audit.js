export const meta = {
  name: 'tithe-audit',
  description: 'Weekly Tithe quality sweep — design tokens, brand voice, accessibility, and silent failures scanned in parallel, every finding verified against the shipping code before it reaches the report',
  whenToUse: 'Weekly cadence sweep for the Tithe iOS app, or on demand before a TestFlight build',
  phases: [
    { title: 'Scan', detail: 'one scanner per quality dimension' },
    { title: 'Verify', detail: 'independent code-level check of each finding' },
    { title: 'Synthesize', detail: 'one ranked report with per-dimension counts' },
  ],
}

const REPO = '/Users/irelandmcgill/Tithe'

// Cost bound: verify at most this many findings per dimension (most severe first).
const MAX_VERIFY = 12

const FINDINGS = {
  type: 'object',
  required: ['findings'],
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        required: ['file', 'line', 'issue', 'severity'],
        properties: {
          file: { type: 'string' },
          line: { type: 'number' },
          issue: { type: 'string' },
          severity: { type: 'string', enum: ['high', 'medium', 'low'] },
        },
      },
    },
  },
}

const VERDICT = {
  type: 'object',
  required: ['real'],
  properties: {
    real: { type: 'boolean' },
    reason: { type: 'string' },
  },
}

const COMMON = `Work in ${REPO} (cd there first — the session cwd may differ). Code is truth: cite file:line for every finding, verified by reading the code, not inferred from a doc. Exclude TitheDesignSystem.swift, test files, and DEBUG-only harness code from violations. Return at most 25 findings, most severe first.`

const DIMENSIONS = [
  {
    key: 'tokens',
    prompt: `Scan all .swift files under ${REPO}/Tithe/ for design-token violations: (1) hardcoded colors — Color(hex: or UIColor(red: outside TitheDesignSystem.swift; (2) hardcoded fonts — .custom(" used directly instead of TitheTypography.*; (3) .system(size:) on Text views (allowed ONLY for SF Symbol sizing on Image(systemName:)); (4) deprecated aliases: courtGreen, forest, deepOlive, chartreuse, ink, charcoal, sage, parchmentBorder, cognac. ${COMMON}`,
  },
  {
    key: 'voice',
    prompt: `Scan user-facing strings in ${REPO}/Tithe/ (CopyBank, screens, views, widget/Live Activity text) for brand-voice violations: em dashes, exclamation points, emoji, bold/semibold emphasis on user-facing text (italic is the only allowed emphasis), motivational cliches ("Let's go", "Start your journey", "You got this"), urgency language ("hurry", "limited time", "don't miss"), and feature-benefit bullets. Ignore code comments, logs, and developer-facing strings. ${COMMON}`,
  },
  {
    key: 'a11y',
    prompt: `Audit screen and component files under ${REPO}/Tithe/ for accessibility gaps: interactive elements missing accessibilityLabel/accessibilityHint/accessibilityAddTraits, decorative elements missing accessibilityHidden, tap targets under 44pt, and text that won't survive Dynamic Type. Prioritize the consequence paths, onboarding, and session flows. ${COMMON}`,
  },
  {
    key: 'silent-failures',
    prompt: `Hunt silent failures in ${REPO}/Tithe/ service and model files: empty catch blocks, try? that swallows errors on paths the user needs to know failed, force unwraps in Services/, and missing error propagation where a failure would be invisible. Money-path files (Dwolla/Plaid/StoreKit/settlement) are analysis-only: report findings as proposals, never suggest autonomous fixes there. ${COMMON}`,
  },
]

phase('Scan')
const results = await pipeline(
  DIMENSIONS,
  d => agent(d.prompt, { label: `scan:${d.key}`, phase: 'Scan', schema: FINDINGS }),
  (scan, d) => {
    const found = (scan && scan.findings) || []
    const top = found.slice(0, MAX_VERIFY)
    if (found.length > top.length) {
      log(`${d.key}: ${found.length} findings, verifying top ${MAX_VERIFY}; the rest appear unverified in the report`)
    }
    return parallel(top.map(f => () =>
      agent(
        `Adversarially verify this ${d.key} finding in ${REPO}: ${f.file}:${f.line} — ${f.issue}. Read the actual code at that location. Is it a real violation of the rules in CLAUDE.md, or a false positive (allowed SF Symbol sizing, DEBUG-only harness code, developer-facing string, deliberate exception)? Default to real=false if uncertain.`,
        { label: `verify:${d.key}:${f.file.split('/').pop()}`, phase: 'Verify', schema: VERDICT, effort: 'low' },
      ).then(v => ({ ...f, dimension: d.key, verdict: v }))
    )).then(verified => ({
      dimension: d.key,
      scannedCount: found.length,
      unverified: found.slice(MAX_VERIFY),
      verified: verified.filter(Boolean),
    }))
  },
)

const clean = results.filter(Boolean)
const confirmed = clean.flatMap(r => r.verified.filter(f => f.verdict && f.verdict.real))
const rejected = clean.flatMap(r => r.verified.filter(f => !f.verdict || !f.verdict.real))

phase('Synthesize')
const report = await agent(
  `Write the weekly Tithe quality audit report as plain markdown. Confirmed findings (verified against code): ${JSON.stringify(confirmed)}. Rejected as false positives: ${JSON.stringify(rejected.map(f => ({ dimension: f.dimension, file: f.file, line: f.line, reason: f.verdict && f.verdict.reason })))}. Per-dimension scan totals and unverified overflow: ${JSON.stringify(clean.map(r => ({ dimension: r.dimension, scanned: r.scannedCount, unverifiedOverflow: r.unverified.length })))}. Structure: a summary table of confirmed counts by dimension and severity; then per-dimension sections ranking confirmed findings with file:line and a one-line fix direction; then an "unverified overflow" note where applicable; then the false-positive list so future scans can tune out those patterns. Label everything by verification status. Return only the report text.`,
  { label: 'synthesize', phase: 'Synthesize' },
)

return report
