#!/bin/bash
# Render mermaid blocks from a markdown or .mmd file to SVG/PNG.
# Usage: render.sh <file.md|file.mmd> [svg|png]
# Requires: Node.js (npx)
# Output: files named diagram_1.png, diagram_2.png, ... in current directory

set -euo pipefail

command -v npx >/dev/null || { echo "Error: npx required (install Node.js)" >&2; exit 1; }

FILE="${1:-}"
FMT="${2:-png}"
[[ -z "$FILE" ]] && echo "Usage: render.sh <file.md|file.mmd> [svg|png]" && exit 1
[[ ! -f "$FILE" ]] && echo "File not found: $FILE" && exit 1

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

if [[ "$FILE" == *.mmd ]]; then
    cp "$FILE" "$TMPDIR/1.mmd"
else
    awk '/^```mermaid *$/{f=1; n++; next} /^``` *$/{f=0; next} f{print >> ("'"$TMPDIR"'/" n ".mmd")}' "$FILE"
fi

COUNT=0
for f in "$TMPDIR"/*.mmd; do
    [[ ! -s "$f" ]] && continue
    ((COUNT++))
    OUT="diagram_${COUNT}.${FMT}"
    if npx --yes @mermaid-js/mermaid-cli -i "$f" -o "$OUT" > /dev/null 2>&1; then
        echo "✅ $OUT"
    else
        echo "❌ Failed to render block $COUNT"
    fi
done

echo ""
echo "Rendered $COUNT diagram(s)"
