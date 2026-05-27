# Agent System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the three-tier agent system (hooks, session agents, campaign agents) that enforces design system compliance, brand voice, accessibility, and code quality across the Tithe iOS codebase.

**Architecture:** Project-level `.claude/settings.json` defines Tier 1 hooks (bash scripts that run on every edit). A project-level `CLAUDE.md` documents Tier 2 session agent cadence and Tier 3 campaign schedules as behavioral instructions. Custom campaign agent prompts live in `.claude/agents/`.

**Tech Stack:** Bash scripts (hooks), Claude Code settings.json (hook config), Markdown (CLAUDE.md agent instructions, agent prompt files)

---

## Task 1: Create Project-Level `.claude/settings.json` with Design System Color Guard Hook

**Files:**
- Create: `~/Tithe/.claude/settings.json`
- Create: `~/Tithe/.claude/hooks/tithe-design-linter.sh`

- [ ] **Step 1: Create the hooks directory**

```bash
mkdir -p ~/Tithe/.claude/hooks
```

- [ ] **Step 2: Write the design system color guard hook script**

Create `~/Tithe/.claude/hooks/tithe-design-linter.sh`:

```bash
#!/bin/bash
# Tithe Design System Color Guard
# PostToolUse hook — flags hardcoded Color(hex:) and UIColor(red:) in screen/view/component files.
# Exit 0 = pass (with optional warnings to stderr), Exit 2 = block.

# Read tool input from stdin
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*"' | head -1 | sed 's/"file_path":"//;s/"//')

# Only check files in Screens/, Views/, Components/
if [[ ! "$FILE_PATH" =~ /(Screens|Views|Components)/.+\.swift$ ]]; then
  exit 0
fi

# Check the file content for hardcoded colors
VIOLATIONS=""

if grep -n 'Color(hex:' "$FILE_PATH" 2>/dev/null | grep -v '// MARK\|/// ' | head -5 > /tmp/tithe-lint-matches; then
  while IFS= read -r line; do
    VIOLATIONS="${VIOLATIONS}\n  [COLOR] ${line}"
  done < /tmp/tithe-lint-matches
fi

if grep -n 'UIColor(red:' "$FILE_PATH" 2>/dev/null | grep -v '// MARK\|/// ' | head -5 > /tmp/tithe-lint-matches; then
  while IFS= read -r line; do
    VIOLATIONS="${VIOLATIONS}\n  [COLOR] ${line}"
  done < /tmp/tithe-lint-matches
fi

if [ -n "$VIOLATIONS" ]; then
  echo "[Tithe Design Linter] Hardcoded colors found in $(basename "$FILE_PATH"):" >&2
  echo -e "$VIOLATIONS" >&2
  echo "" >&2
  echo "All colors must use TitheColors.* tokens from TitheDesignSystem.swift." >&2
  echo "Common replacements: Color(hex: \"2D2824\") -> TitheColors.espressoMid" >&2
  # Warn, don't block (exit 0 with stderr output)
  exit 0
fi

exit 0
```

- [ ] **Step 3: Make the script executable**

```bash
chmod +x ~/Tithe/.claude/hooks/tithe-design-linter.sh
```

- [ ] **Step 4: Create project-level `.claude/settings.json` with the hook**

Create `~/Tithe/.claude/settings.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "bash /Users/irelandmcgill/Tithe/.claude/hooks/tithe-design-linter.sh"
          }
        ]
      }
    ]
  }
}
```

- [ ] **Step 5: Verify the hook fires on a test edit**

Open any file in `Tithe/Screens/` and make a trivial whitespace edit. Confirm the hook runs without errors. Then temporarily add `Color(hex: "FF0000")` to a screen file, save, and confirm the warning appears in stderr. Revert the test change.

- [ ] **Step 6: Commit**

```bash
git add .claude/settings.json .claude/hooks/tithe-design-linter.sh
git commit -m "feat: add Tier 1 design system color guard hook"
```

---

## Task 2: Add Font Guard to the Design Linter Hook

**Files:**
- Modify: `~/Tithe/.claude/hooks/tithe-design-linter.sh`

- [ ] **Step 1: Add font guard checks to the existing script**

Append the following section to `tithe-design-linter.sh`, before the final `exit 0`:

```bash
# --- Font Guard ---
# Flag hardcoded .custom("fontName" usage — all fonts should use TitheTypography.*
# Allow .system(size:) only on Image(systemName:) lines (SF Symbol sizing)

FONT_VIOLATIONS=""

# Flag any .custom(" font reference
if grep -n '\.custom("' "$FILE_PATH" 2>/dev/null | grep -v '// MARK\|/// ' | head -5 > /tmp/tithe-lint-matches; then
  while IFS= read -r line; do
    FONT_VIOLATIONS="${FONT_VIOLATIONS}\n  [FONT] ${line}"
  done < /tmp/tithe-lint-matches
fi

# Flag .system(size: on lines that contain Text( but not Image(systemName:
if grep -n '\.system(size:' "$FILE_PATH" 2>/dev/null | grep -v 'Image(systemName\|// MARK\|/// ' | head -5 > /tmp/tithe-lint-matches; then
  while IFS= read -r line; do
    FONT_VIOLATIONS="${FONT_VIOLATIONS}\n  [FONT] ${line}"
  done < /tmp/tithe-lint-matches
fi

if [ -n "$FONT_VIOLATIONS" ]; then
  echo "[Tithe Design Linter] Hardcoded fonts found in $(basename "$FILE_PATH"):" >&2
  echo -e "$FONT_VIOLATIONS" >&2
  echo "" >&2
  echo "All fonts must use TitheTypography.* tokens from TitheDesignSystem.swift." >&2
  echo "Example: .custom(\"Cormorant Garamond\", size: 20) -> TitheTypography.ctaMedium" >&2
  exit 0
fi
```

- [ ] **Step 2: Verify font guard catches hardcoded fonts**

Temporarily add `.font(.custom("Arial", size: 16))` to a screen file. Confirm the `[FONT]` warning appears. Revert.

- [ ] **Step 3: Verify font guard allows SF Symbol sizing**

Confirm that a line like `.font(.system(size: 11, weight: .medium))` on an `Image(systemName:)` line does NOT trigger a warning.

- [ ] **Step 4: Commit**

```bash
git add .claude/hooks/tithe-design-linter.sh
git commit -m "feat: add font guard to Tier 1 design linter hook"
```

---

## Task 3: Add Deprecated Token Detector to the Design Linter Hook

**Files:**
- Modify: `~/Tithe/.claude/hooks/tithe-design-linter.sh`

- [ ] **Step 1: Add deprecated token detection**

Append the following section to `tithe-design-linter.sh`. This section runs on ALL `.swift` files (not just Screens/Views/Components), so move it BEFORE the scope check or add a second pass. The cleanest approach: add a new section at the end that re-checks the file path for `*.swift` (broader scope):

```bash
# --- Deprecated Token Detector ---
# Flags usage of legacy color aliases in ANY Swift file.
# These are defined in TitheDesignSystem.swift but should not be used in new code.

DEPRECATED_TOKENS=(
  "courtGreen:skyeDeep"
  "forest:skyeMid"
  "deepOlive:espressoDeep"
  "chartreuse:interactive or skye"
  "ink:espresso"
  "charcoal:espresso with opacity"
  "sage:stone"
  "parchmentBorder:parchment"
  "cognac:rouge"
)

# Only skip if file is TitheDesignSystem.swift itself (where aliases are defined)
if [[ "$FILE_PATH" =~ TitheDesignSystem\.swift$ ]]; then
  exit 0
fi

DEPRECATED_VIOLATIONS=""
for entry in "${DEPRECATED_TOKENS[@]}"; do
  OLD="${entry%%:*}"
  NEW="${entry##*:}"
  if grep -n "TitheColors\.${OLD}\b\|\.${OLD}\b" "$FILE_PATH" 2>/dev/null | grep -v '// MARK\|/// \|Deprecated' | head -3 > /tmp/tithe-lint-matches; then
    while IFS= read -r line; do
      DEPRECATED_VIOLATIONS="${DEPRECATED_VIOLATIONS}\n  [DEPRECATED] ${OLD} -> use ${NEW}: ${line}"
    done < /tmp/tithe-lint-matches
  fi
done

if [ -n "$DEPRECATED_VIOLATIONS" ]; then
  echo "[Tithe Design Linter] Deprecated tokens found in $(basename "$FILE_PATH"):" >&2
  echo -e "$DEPRECATED_VIOLATIONS" >&2
  echo "" >&2
  echo "These are legacy aliases. Use the canonical NVA token instead." >&2
  exit 0
fi
```

- [ ] **Step 2: Verify deprecated token detection**

Temporarily add `TitheColors.courtGreen` to any Swift file outside TitheDesignSystem.swift. Confirm the `[DEPRECATED]` warning appears with the replacement suggestion. Revert.

- [ ] **Step 3: Verify TitheDesignSystem.swift is excluded**

Confirm that editing TitheDesignSystem.swift does NOT trigger deprecated token warnings (the aliases are defined there intentionally).

- [ ] **Step 4: Commit**

```bash
git add .claude/hooks/tithe-design-linter.sh
git commit -m "feat: add deprecated token detector to Tier 1 design linter"
```

---

## Task 4: Create Brand Voice Linter Hook

**Files:**
- Create: `~/Tithe/.claude/hooks/tithe-voice-linter.sh`
- Modify: `~/Tithe/.claude/settings.json`

- [ ] **Step 1: Write the brand voice linter script**

Create `~/Tithe/.claude/hooks/tithe-voice-linter.sh`:

```bash
#!/bin/bash
# Tithe Brand Voice Linter
# PostToolUse hook — flags brand rule violations in screen files.
# Rules from NVA brand identity: no em dashes, no exclamation points,
# no emoji, no bold emphasis, no motivational cliches, no urgency language.

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*"' | head -1 | sed 's/"file_path":"//;s/"//')

# Only check screen files
if [[ ! "$FILE_PATH" =~ /Screens/.+\.swift$ ]]; then
  exit 0
fi

VIOLATIONS=""

# Em dashes (Unicode U+2014)
if grep -Pn '\x{2014}' "$FILE_PATH" 2>/dev/null | head -3 > /tmp/tithe-voice-matches; then
  COUNT=$(wc -l < /tmp/tithe-voice-matches)
  if [ "$COUNT" -gt 0 ]; then
    while IFS= read -r line; do
      VIOLATIONS="${VIOLATIONS}\n  [EM DASH] ${line}"
    done < /tmp/tithe-voice-matches
  fi
fi

# Exclamation points in string literals (lines containing quotes with !)
if grep -n '"[^"]*![^"]*"' "$FILE_PATH" 2>/dev/null | grep -v '// \|/// \|systemName\|#Preview' | head -3 > /tmp/tithe-voice-matches; then
  while IFS= read -r line; do
    VIOLATIONS="${VIOLATIONS}\n  [EXCLAMATION] ${line}"
  done < /tmp/tithe-voice-matches
fi

# Bold emphasis (.bold() or .fontWeight(.bold) or .fontWeight(.semibold))
if grep -n '\.bold()\|\.fontWeight(\.bold)\|\.fontWeight(\.semibold)' "$FILE_PATH" 2>/dev/null | grep -v '// \|/// ' | head -3 > /tmp/tithe-voice-matches; then
  while IFS= read -r line; do
    VIOLATIONS="${VIOLATIONS}\n  [BOLD] ${line} — italic is the only emphasis style"
  done < /tmp/tithe-voice-matches
fi

# Motivational cliches (case-insensitive)
CLICHES="Let's go\|Start your journey\|You got this\|Get started\|Let's do this\|Ready to begin"
if grep -in "$CLICHES" "$FILE_PATH" 2>/dev/null | grep -v '// \|/// ' | head -3 > /tmp/tithe-voice-matches; then
  while IFS= read -r line; do
    VIOLATIONS="${VIOLATIONS}\n  [CLICHE] ${line}"
  done < /tmp/tithe-voice-matches
fi

# Urgency language (case-insensitive)
URGENCY="hurry\|limited time\|don't miss\|last chance\|act now\|expires soon"
if grep -in "$URGENCY" "$FILE_PATH" 2>/dev/null | grep -v '// \|/// ' | head -3 > /tmp/tithe-voice-matches; then
  while IFS= read -r line; do
    VIOLATIONS="${VIOLATIONS}\n  [URGENCY] ${line}"
  done < /tmp/tithe-voice-matches
fi

if [ -n "$VIOLATIONS" ]; then
  echo "[Tithe Voice Linter] Brand voice violations in $(basename "$FILE_PATH"):" >&2
  echo -e "$VIOLATIONS" >&2
  echo "" >&2
  echo "Brand rules: no em dashes, no exclamation points, no emoji, no bold," >&2
  echo "no motivational cliches, no urgency language. Italic is the only emphasis." >&2
  exit 0
fi

exit 0
```

- [ ] **Step 2: Make the script executable**

```bash
chmod +x ~/Tithe/.claude/hooks/tithe-voice-linter.sh
```

- [ ] **Step 3: Add the voice linter to `.claude/settings.json`**

Add a second hook entry to the existing PostToolUse array in `~/Tithe/.claude/settings.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "bash /Users/irelandmcgill/Tithe/.claude/hooks/tithe-design-linter.sh"
          },
          {
            "type": "command",
            "command": "bash /Users/irelandmcgill/Tithe/.claude/hooks/tithe-voice-linter.sh"
          }
        ]
      }
    ]
  }
}
```

- [ ] **Step 4: Verify voice linter catches violations**

Temporarily add `Text("Let's go!")` to a screen file. Confirm both `[EXCLAMATION]` and `[CLICHE]` warnings appear. Revert.

- [ ] **Step 5: Verify voice linter ignores non-screen files**

Confirm that editing a file in `Services/` or `Models/` does NOT trigger voice linter warnings.

- [ ] **Step 6: Commit**

```bash
git add .claude/hooks/tithe-voice-linter.sh .claude/settings.json
git commit -m "feat: add Tier 1 brand voice linter hook"
```

---

## Task 5: Add File Size Guard Hook

**Files:**
- Create: `~/Tithe/.claude/hooks/tithe-filesize-guard.sh`
- Modify: `~/Tithe/.claude/settings.json`

- [ ] **Step 1: Write the file size guard script**

Create `~/Tithe/.claude/hooks/tithe-filesize-guard.sh`:

```bash
#!/bin/bash
# Tithe File Size Guard
# PreToolUse hook — blocks Write operations that would create files over 800 lines.
# Reads the tool input content from stdin to check line count BEFORE the write happens.

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*"' | head -1 | sed 's/"file_path":"//;s/"//')

# Only check Swift files
if [[ ! "$FILE_PATH" =~ \.swift$ ]]; then
  echo "$INPUT"
  exit 0
fi

# Count lines in the content being written
CONTENT=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    content = data.get('tool_input', {}).get('content', '')
    print(len(content.split('\n')))
except:
    print(0)
" 2>/dev/null)

if [ "$CONTENT" -gt 800 ] 2>/dev/null; then
  echo "[Tithe File Size Guard] BLOCKED: $(basename "$FILE_PATH") would be ${CONTENT} lines (max 800)." >&2
  echo "Split into smaller, focused modules." >&2
  exit 2
fi

echo "$INPUT"
exit 0
```

- [ ] **Step 2: Make the script executable**

```bash
chmod +x ~/Tithe/.claude/hooks/tithe-filesize-guard.sh
```

- [ ] **Step 3: Add PreToolUse hook to `.claude/settings.json`**

Update `~/Tithe/.claude/settings.json` to add the PreToolUse section:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash /Users/irelandmcgill/Tithe/.claude/hooks/tithe-filesize-guard.sh"
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "bash /Users/irelandmcgill/Tithe/.claude/hooks/tithe-design-linter.sh"
          },
          {
            "type": "command",
            "command": "bash /Users/irelandmcgill/Tithe/.claude/hooks/tithe-voice-linter.sh"
          }
        ]
      }
    ]
  }
}
```

- [ ] **Step 4: Commit**

```bash
git add .claude/hooks/tithe-filesize-guard.sh .claude/settings.json
git commit -m "feat: add Tier 1 file size guard hook (800 line max)"
```

---

## Task 6: Create Project CLAUDE.md with Tier 2 and Tier 3 Agent Cadence

**Files:**
- Create: `~/Tithe/CLAUDE.md`

- [ ] **Step 1: Write the project CLAUDE.md**

Create `~/Tithe/CLAUDE.md`:

```markdown
# Tithe iOS — Claude Code Instructions

## Project Overview

SwiftUI iOS app. iPhone-only, portrait, iOS 17+. Feature-complete, pre-launch QA phase.
Design system: TitheDesignSystem.swift (TitheColors, TitheTypography). Brand: NVA identity.

## Design System Rules

- ALL colors must use `TitheColors.*` tokens. Never use `Color(hex:)` in Screens/, Views/, Components/.
- ALL fonts must use `TitheTypography.*` tokens. Never use `.custom("fontName"` directly.
- `.system(size:)` is allowed ONLY for SF Symbol sizing on `Image(systemName:)`.
- Never use deprecated aliases: courtGreen, forest, deepOlive, chartreuse, ink, charcoal, sage, parchmentBorder, cognac. See TitheDesignSystem.swift for canonical replacements.

## Brand Voice Rules

- No em dashes. No exclamation points. No emoji in user-facing text.
- No bold or semibold emphasis. Italic is the only emphasis style. Hierarchy via size, spacing, opacity.
- No motivational cliches ("Let's go", "Start your journey", "You got this").
- No urgency language ("hurry", "limited time", "don't miss").
- Ownership language over product language ("Set your rate" not "Choose an amount").
- Headers are lowercase quiet convictions, not headlines.
- No feature benefit bullets on any surface.

## Animation Rules

- Screen transitions: dissolve only. Never slide, push, or swipe. ~400ms ease-in-out.
- Text fade-ins: opacity only. No movement, no scale.
- No loading spinners (transitions absorb wait states).
- No confetti, celebration animations, or gamification.

## Agent Cadence — Tier 2 (Per-Session)

### Session Start
- Run `gsd:resume-work` to restore context.

### After Code Changes
- Dispatch `swift-reviewer` after meaningful edit batches.
- Dispatch `a11y-architect` after any screen file edit.

### Before Commit
- Run `/requesting-code-review` for cross-cutting quality review.
- Dispatch `silent-failure-hunter` when service or model files changed.

### Before Design Decisions
- Invoke `anthropic-skills:ckmbrand` to validate UI/copy changes against brand rules.

### On Build Failure
- Use `swift-build-resolver` for Xcode build errors.
- Use `systematic-debugging` skill for hard bugs.

### Session End
- Run `gsd:pause-work` to write handoff files.

## Agent Cadence — Tier 3 (Campaigns)

### Weekly
- Design system compliance sweep: `anthropic-skills:ckmdesign-system` + `anthropic-skills:ckmui-styling`
- Brand voice audit: `anthropic-skills:ckmbrand`

### Monthly
- Full accessibility audit: `a11y-architect` (all screens)
- Dead code cleanup: `refactor-cleaner`
- Test coverage analysis: `tdd-guide` + `pr-test-analyzer`

### Pre-Release
- Security review: `security-reviewer`
- Silent failure hunt: `silent-failure-hunter` (all services)
- Performance audit: `performance-optimizer`
- Launch readiness score: `tithe-launch-readiness` agent

### On-Demand
- `architect` — major feature additions
- `security-reviewer` — auth/payment changes
- `code-simplifier` — files exceeding 400 lines
```

- [ ] **Step 2: Verify CLAUDE.md is picked up by Claude Code**

Start a new session in the `~/Tithe/` directory and confirm the CLAUDE.md instructions appear in the system context.

- [ ] **Step 3: Commit**

```bash
git add CLAUDE.md
git commit -m "feat: add project CLAUDE.md with agent cadence and brand rules"
```

---

## Task 7: Create Custom Campaign Agent — Token Migration Tracker

**Files:**
- Create: `~/Tithe/.claude/agents/tithe-token-migration.md`

- [ ] **Step 1: Create the agents directory**

```bash
mkdir -p ~/Tithe/.claude/agents
```

- [ ] **Step 2: Write the token migration tracker agent prompt**

Create `~/Tithe/.claude/agents/tithe-token-migration.md`:

```markdown
# Tithe Token Migration Tracker

You are a design system compliance auditor for the Tithe iOS app.

## Task

Scan the entire codebase for hardcoded values that should use design system tokens, and produce a migration progress report.

## What to Scan

Search all `.swift` files under `Tithe/` (excluding `TitheDesignSystem.swift` and test files) for:

1. **Hardcoded colors:** `Color(hex:` or `UIColor(red:` — should use `TitheColors.*`
2. **Hardcoded fonts:** `.custom("` — should use `TitheTypography.*`
3. **System fonts on text:** `.system(size:` on Text views — should use `TitheTypography.*`
4. **Deprecated aliases:** courtGreen, forest, deepOlive, chartreuse, ink, charcoal, sage, parchmentBorder, cognac

## Output Format

### Token Migration Report — [DATE]

**Overall Score:** X% compliant (Y violations remaining across Z files)

#### By Category

| Category | Violations | Files Affected |
|----------|-----------|----------------|
| Hardcoded colors | N | file1, file2 |
| Hardcoded fonts | N | file1, file2 |
| System fonts on text | N | file1, file2 |
| Deprecated aliases | N | file1, file2 |

#### Per-File Detail

For each file with violations, list:
- File path
- Line number
- Current value
- Suggested replacement token

#### Trend

Compare against previous report if available. Note files that were clean and are now dirty (regressions) vs files that improved.
```

- [ ] **Step 3: Commit**

```bash
git add .claude/agents/tithe-token-migration.md
git commit -m "feat: add token migration tracker campaign agent"
```

---

## Task 8: Create Custom Campaign Agent — Launch Readiness Score

**Files:**
- Create: `~/Tithe/.claude/agents/tithe-launch-readiness.md`

- [ ] **Step 1: Write the launch readiness agent prompt**

Create `~/Tithe/.claude/agents/tithe-launch-readiness.md`:

```markdown
# Tithe Launch Readiness Score

You are a launch readiness auditor for the Tithe iOS app. Your job is to produce a single go/no-go assessment by scoring the project across multiple quality dimensions.

## Dimensions to Score (0-100%)

### 1. Design System Compliance
- Scan for hardcoded colors, fonts, deprecated aliases
- Score = (total eligible references - violations) / total eligible references * 100

### 2. Accessibility
- Check all screen files for: accessibilityLabel, accessibilityHint, accessibilityAddTraits, accessibilityHidden
- Check for minimum tap target sizing (44pt)
- Score = screens with adequate coverage / total screens * 100

### 3. Brand Voice
- Scan all user-facing strings for: em dashes, exclamation points, emoji, bold emphasis, motivational cliches, urgency language
- Score = clean strings / total strings * 100

### 4. Test Coverage
- Count test files and test functions
- Check for critical path coverage: session lifecycle, StoreKit, consequences, auth
- Score = covered critical paths / total critical paths * 100

### 5. Security
- Check for: hardcoded secrets, authenticated Cloud Functions, Firestore rules coverage, Keychain usage
- Score = secure patterns / total security-sensitive patterns * 100

### 6. Error Handling
- Scan services for: empty catch blocks, force unwraps, missing error propagation
- Score = properly handled / total error sites * 100

## Output Format

### Launch Readiness Report — [DATE]

| Dimension | Score | Status |
|-----------|-------|--------|
| Design System | XX% | [PASS/WARN/FAIL] |
| Accessibility | XX% | [PASS/WARN/FAIL] |
| Brand Voice | XX% | [PASS/WARN/FAIL] |
| Test Coverage | XX% | [PASS/WARN/FAIL] |
| Security | XX% | [PASS/WARN/FAIL] |
| Error Handling | XX% | [PASS/WARN/FAIL] |

**Overall: XX%**

**Verdict: [READY / NOT READY / READY WITH CAVEATS]**

### Thresholds
- PASS: >= 90%
- WARN: 70-89%
- FAIL: < 70%

### Critical Blockers
List any FAIL dimensions with the top 3 items to fix for each.

### Improvements Since Last Report
Note any dimensions that improved or regressed.
```

- [ ] **Step 2: Commit**

```bash
git add .claude/agents/tithe-launch-readiness.md
git commit -m "feat: add launch readiness score campaign agent"
```

---

## Task 9: Create Custom Session Agent — Session Bridge (Context Continuity)

**Files:**
- Create: `~/Tithe/.claude/agents/tithe-session-bridge.md`

- [ ] **Step 1: Write the session bridge agent prompt**

Create `~/Tithe/.claude/agents/tithe-session-bridge.md`:

```markdown
# Tithe Session Bridge — Context Continuity Check

You are a context continuity agent for the Tithe iOS app. Run at the start of each session to detect changes made outside of Claude Code sessions.

## Task

1. Read `.planning/HANDOFF.json` to get the last known state
2. Run `git log` since the handoff timestamp to find any commits not made by Claude
3. Run `git diff` against the handoff's last known commit to identify file changes
4. Summarize what changed and flag anything that might affect current work

## Output Format

### Session Bridge Report

**Last handoff:** [timestamp from HANDOFF.json]
**Commits since handoff:** N

#### External Changes Detected
List any commits NOT authored by Claude:
- [hash] [message] — [files changed]

#### Files Modified Since Handoff
- [file path] — [summary of changes]

#### Impact Assessment
- **Conflicts with current work:** [Yes/No] — [details if yes]
- **Design system affected:** [Yes/No] — [new tokens, changed tokens]
- **Tests affected:** [Yes/No] — [new failures, removed tests]

#### Recommendation
[Continue as planned / Review changes before proceeding / Re-run handoff]
```

- [ ] **Step 2: Commit**

```bash
git add .claude/agents/tithe-session-bridge.md
git commit -m "feat: add session bridge context continuity agent"
```

---

## Task 10: Final Integration Verification

**Files:**
- Verify: `~/Tithe/.claude/settings.json`
- Verify: `~/Tithe/CLAUDE.md`
- Verify: `~/Tithe/.claude/hooks/` (3 scripts)
- Verify: `~/Tithe/.claude/agents/` (3 agent prompts)

- [ ] **Step 1: Verify complete file structure**

```bash
find ~/Tithe/.claude -type f | sort
```

Expected output:
```
/Users/irelandmcgill/Tithe/.claude/agents/tithe-launch-readiness.md
/Users/irelandmcgill/Tithe/.claude/agents/tithe-session-bridge.md
/Users/irelandmcgill/Tithe/.claude/agents/tithe-token-migration.md
/Users/irelandmcgill/Tithe/.claude/hooks/tithe-design-linter.sh
/Users/irelandmcgill/Tithe/.claude/hooks/tithe-filesize-guard.sh
/Users/irelandmcgill/Tithe/.claude/hooks/tithe-voice-linter.sh
/Users/irelandmcgill/Tithe/.claude/settings.json
```

Plus `~/Tithe/CLAUDE.md` at the project root.

- [ ] **Step 2: Verify settings.json is valid JSON**

```bash
python3 -c "import json; json.load(open('$HOME/Tithe/.claude/settings.json')); print('Valid JSON')"
```

- [ ] **Step 3: Verify all hook scripts are executable**

```bash
ls -la ~/Tithe/.claude/hooks/*.sh
```

All scripts should show `rwxr-xr-x` permissions.

- [ ] **Step 4: Run a smoke test**

Edit a screen file (e.g., add a comment) and confirm:
1. Design linter hook fires (no false positives on a clean file)
2. Voice linter hook fires (no false positives on a clean file)
3. No errors in stderr

- [ ] **Step 5: Final commit with all remaining files**

```bash
git add -A .claude/ CLAUDE.md
git commit -m "feat: complete Tier 1 agent system — hooks, CLAUDE.md, campaign agents"
```
