#!/bin/bash
# Tithe Brand Voice Linter
# PostToolUse hook — flags brand rule violations in screen files.
# Rules from NVA brand identity: no em dashes, no exclamation points,
# no emoji, no bold emphasis, no motivational cliches, no urgency language.

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*"' | head -1 | sed 's/"file_path":"//;s/"//')

# Bail if we couldn't extract a file path
if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Only check screen files
if [[ ! "$FILE_PATH" =~ /Screens/.+\.swift$ ]]; then
  exit 0
fi

VIOLATIONS=""

# Em dashes (Unicode U+2014)
if grep -n '—' "$FILE_PATH" 2>/dev/null | grep -v '// \|/// ' | head -3 > /tmp/tithe-voice-matches; then
  COUNT=$(wc -l < /tmp/tithe-voice-matches | tr -d ' ')
  if [ "$COUNT" -gt 0 ]; then
    while IFS= read -r line; do
      VIOLATIONS="${VIOLATIONS}\n  [EM DASH] ${line}"
    done < /tmp/tithe-voice-matches
  fi
fi

# Exclamation points in string literals (lines containing quotes with !)
if grep -n '"[^"]*![^"]*"' "$FILE_PATH" 2>/dev/null | grep -v '// \|/// \|systemName\|#Preview\|!=\|force' | head -3 > /tmp/tithe-voice-matches; then
  while IFS= read -r line; do
    VIOLATIONS="${VIOLATIONS}\n  [EXCLAMATION] ${line}"
  done < /tmp/tithe-voice-matches
fi

# Bold emphasis (.bold() or .fontWeight(.bold) or .fontWeight(.semibold))
if grep -n '\.bold()\|\.fontWeight(\.bold)\|\.fontWeight(\.semibold)' "$FILE_PATH" 2>/dev/null | grep -v '// \|/// ' | head -3 > /tmp/tithe-voice-matches; then
  while IFS= read -r line; do
    VIOLATIONS="${VIOLATIONS}\n  [BOLD] ${line} -- italic is the only emphasis style"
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
fi

exit 0
