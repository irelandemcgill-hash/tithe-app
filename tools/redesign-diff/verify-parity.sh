#!/bin/bash
# Verify that the tracked copies of the redesign visual-gate tools are
# byte-identical to the canonical ones in the design drop.
#
#   tools/redesign-diff/verify-parity.sh
#   tools/redesign-diff/verify-parity.sh /path/to/_claude_code/tools
#
# Exit 0  both files byte-identical
# Exit 1  drift (the diff is printed)
# Exit 2  the drop is not present on this machine — reported as its own
#         outcome, never as a pass. See README.md.
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_DROP="/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/_claude_code/tools"
DROP="${1:-${REDESIGN_DROP_TOOLS:-$DEFAULT_DROP}}"

FILES=(compare.mjs capture-references.mjs photo-screens.json)

if [ ! -d "$DROP" ]; then
  echo "verify-parity: CANNOT CHECK — canonical drop tools dir not found:"
  echo "  $DROP"
  echo "Pass the path as \$1 or set REDESIGN_DROP_TOOLS. This is not a pass."
  exit 2
fi

status=0
for f in "${FILES[@]}"; do
  if [ ! -f "$DROP/$f" ]; then
    echo "verify-parity: CANNOT CHECK — missing in the drop: $DROP/$f"
    exit 2
  fi
  if [ ! -f "$HERE/$f" ]; then
    echo "verify-parity: DRIFT — missing in the repo: $HERE/$f"
    status=1
    continue
  fi
  if diff -u "$DROP/$f" "$HERE/$f" > /tmp/redesign-diff-parity.$$ 2>&1; then
    echo "verify-parity: OK   $f  ($(shasum -a 256 "$HERE/$f" | cut -c1-16))"
  else
    echo "verify-parity: DRIFT $f — canonical (drop) vs tracked (repo):"
    cat /tmp/redesign-diff-parity.$$
    status=1
  fi
  rm -f /tmp/redesign-diff-parity.$$
done

if [ "$status" -ne 0 ]; then
  echo
  echo "The drop is canonical. Re-copy it over the tracked mirror in the SAME"
  echo "commit that changes it, and record what changed. See README.md."
fi
exit "$status"
