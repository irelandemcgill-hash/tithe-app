#!/bin/bash
# Tithe File Size Guard
# PreToolUse hook — blocks Write operations that would create Swift files over 800 lines.
# Reads the tool input content from stdin to check line count BEFORE the write happens.

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*"' | head -1 | sed 's/"file_path":"//;s/"//')

# Only check Swift files
if [[ ! "$FILE_PATH" =~ \.swift$ ]]; then
  echo "$INPUT"
  exit 0
fi

# Count lines in the content being written
LINE_COUNT=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    content = data.get('tool_input', {}).get('content', '')
    print(len(content.split('\n')))
except:
    print(0)
" 2>/dev/null)

if [ "$LINE_COUNT" -gt 800 ] 2>/dev/null; then
  echo "[Tithe File Size Guard] BLOCKED: $(basename "$FILE_PATH") would be ${LINE_COUNT} lines (max 800)." >&2
  echo "Split into smaller, focused modules." >&2
  exit 2
fi

echo "$INPUT"
exit 0
