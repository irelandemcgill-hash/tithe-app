#!/bin/bash
# Tithe Design System Linter
# PostToolUse hook — flags hardcoded colors, fonts, and deprecated tokens
# in screen/view/component files.
# Exit 0 = pass (with optional warnings to stderr), Exit 2 = block.

# Read tool input from stdin
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*"' | head -1 | sed 's/"file_path":"//;s/"//')

# Bail if we couldn't extract a file path
if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Only check Swift files
if [[ ! "$FILE_PATH" =~ \.swift$ ]]; then
  exit 0
fi

# --- Deprecated Token Detector (ALL Swift files except TitheDesignSystem.swift) ---
# Flags usage of legacy color aliases that should use canonical NVA tokens.

if [[ ! "$FILE_PATH" =~ TitheDesignSystem\.swift$ ]]; then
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

  DEPRECATED_VIOLATIONS=""
  for entry in "${DEPRECATED_TOKENS[@]}"; do
    OLD="${entry%%:*}"
    NEW="${entry##*:}"
    if grep -n "\.${OLD}" "$FILE_PATH" 2>/dev/null | grep -v '// MARK\|/// \|// Deprecated\|// Legacy' | head -3 > /tmp/tithe-lint-matches; then
      COUNT=$(wc -l < /tmp/tithe-lint-matches | tr -d ' ')
      if [ "$COUNT" -gt 0 ]; then
        while IFS= read -r line; do
          DEPRECATED_VIOLATIONS="${DEPRECATED_VIOLATIONS}\n  [DEPRECATED] ${OLD} -> use ${NEW}: ${line}"
        done < /tmp/tithe-lint-matches
      fi
    fi
  done

  if [ -n "$DEPRECATED_VIOLATIONS" ]; then
    echo "[Tithe Design Linter] Deprecated tokens found in $(basename "$FILE_PATH"):" >&2
    echo -e "$DEPRECATED_VIOLATIONS" >&2
    echo "" >&2
    echo "These are legacy aliases. Use the canonical NVA token instead." >&2
  fi
fi

# --- Color and Font guards only apply to Screens/, Views/, Components/ ---
if [[ ! "$FILE_PATH" =~ /(Screens|Views|Components)/.+\.swift$ ]]; then
  exit 0
fi

VIOLATIONS=""

# --- Color Guard ---
# Flag hardcoded Color(hex:) and UIColor(red:) — all colors must use TitheColors.*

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
fi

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

# Flag .system(size: on lines that are NOT SF Symbol sizing
# Check each match: if the line or the 2 preceding lines contain Image(systemName, skip it
> /tmp/tithe-font-matches
grep -n '\.system(size:' "$FILE_PATH" 2>/dev/null | grep -v '// MARK\|/// ' | head -5 | while IFS= read -r match; do
  LINE_NUM=$(echo "$match" | cut -d: -f1)
  # Check current line and 2 lines above for SF Symbol context
  START=$((LINE_NUM > 2 ? LINE_NUM - 2 : 1))
  CONTEXT=$(sed -n "${START},${LINE_NUM}p" "$FILE_PATH" 2>/dev/null)
  if echo "$CONTEXT" | grep -q 'Image(systemName'; then
    continue
  fi
  echo "$match" >> /tmp/tithe-font-matches
done
if [ -s /tmp/tithe-font-matches ]; then
  while IFS= read -r line; do
    FONT_VIOLATIONS="${FONT_VIOLATIONS}\n  [FONT] ${line}"
  done < /tmp/tithe-font-matches
fi

if [ -n "$FONT_VIOLATIONS" ]; then
  echo "[Tithe Design Linter] Hardcoded fonts found in $(basename "$FILE_PATH"):" >&2
  echo -e "$FONT_VIOLATIONS" >&2
  echo "" >&2
  echo "All fonts must use TitheTypography.* tokens from TitheDesignSystem.swift." >&2
  echo "Example: .custom(\"Cormorant Garamond\", size: 20) -> TitheTypography.ctaMedium" >&2
fi

exit 0
