#!/bin/bash
# Validate mermaid blocks render correctly and check for common issues.
# Usage: validate.sh <file.md|file.mmd>
# Requires: Node.js (npx)
# Exit 0 = all pass, Exit 1 = failures found

set -euo pipefail

command -v npx >/dev/null || { echo "Error: npx required (install Node.js)" >&2; exit 1; }

FILE="${1:-}"
[[ -z "$FILE" ]] && echo "Usage: validate.sh <file.md|file.mmd>" && exit 1
[[ ! -f "$FILE" ]] && echo "File not found: $FILE" && exit 1

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

# Extract mermaid blocks from markdown, or use .mmd directly
if [[ "$FILE" == *.mmd ]]; then
    cp "$FILE" "$TMPDIR/1.mmd"
else
    awk '/^```mermaid *$/{f=1; n++; next} /^``` *$/{f=0; next} f{print >> ("'"$TMPDIR"'/" n ".mmd")}' "$FILE"
fi

PASS=0; FAIL=0; WARN=0

for f in "$TMPDIR"/*.mmd; do
    [[ ! -s "$f" ]] && continue
    NAME="Block $(basename "${f%.mmd}")"
    ISSUES=""

    # --- Lint checks (before rendering) ---

    # Unquoted multi-word labels: word[Word Word or word(Word Word without quotes
    if grep -En '[a-zA-Z_]+\[([A-Z][a-z]+ [A-Z])' "$f" | grep -v 'classDef\|class ' > /dev/null 2>&1; then
        ISSUES+="  ⚠️  Possible unquoted label with spaces — use double quotes\n"
        ((WARN++))
    fi

    # Hyphens in node IDs
    if grep -En '^ *[a-zA-Z]+[a-zA-Z0-9]*-[a-zA-Z]+.*[\[({]' "$f" > /dev/null 2>&1; then
        ISSUES+="  ⚠️  Hyphen in node ID — use underscores instead\n"
        ((WARN++))
    fi

    # Short arrow -> (should be --> or -.->)
    if grep -En -- '[^.-]->(?!>)' "$f" > /dev/null 2>&1; then
        ISSUES+="  ⚠️  Possible invalid arrow '->' — use '-->' or '-.->'\n"
        ((WARN++))
    fi

    # Missing classDef
    if ! grep -q 'classDef' "$f"; then
        ISSUES+="  ⚠️  No classDef found — add style definitions\n"
        ((WARN++))
    fi

    # --- Render check ---
    if npx --yes @mermaid-js/mermaid-cli -i "$f" -o "$f.svg" > /dev/null 2>&1; then
        echo "✅ $NAME — renders OK"
        ((PASS++))
    else
        echo "❌ $NAME — RENDER FAILED"
        ((FAIL++))
    fi

    [[ -n "$ISSUES" ]] && printf "$ISSUES"
done

echo ""
echo "Results: $PASS passed, $FAIL failed, $WARN warnings"
[[ $FAIL -gt 0 ]] && exit 1 || exit 0
