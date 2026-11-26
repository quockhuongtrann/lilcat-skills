#!/usr/bin/env bash
# Copy the graphify skill from your own graphify checkout into this plugin.
# Run after changing the skill in the checkout or merging upstream updates,
# then bump the plugin version, commit and push.
#
# Usage: scripts/sync-graphify.sh [path-to-graphify-checkout]   (default: D:/graphify)
set -euo pipefail

src="${1:-D:/graphify}"
repo="$(cd "$(dirname "$0")/.." && pwd)"
dst="$repo/skills/graphify"

for f in "$src/graphify/skill-windows.md" "$src/graphify/skills/windows/references" "$src/LICENSE" "$src/NOTICE"; do
  [ -e "$f" ] || { echo "missing: $f (is $src a graphify checkout?)" >&2; exit 1; }
done

rm -rf "$dst/references"
mkdir -p "$dst/references"
cp "$src/graphify/skill-windows.md" "$dst/SKILL.md"
cp "$src/graphify/skills/windows/references/"*.md "$dst/references/"
cp "$src/LICENSE" "$src/NOTICE" "$src/LICENSE-MIT" "$dst/"

version="$(sed -n 's/^version *= *"\(.*\)"/\1/p' "$src/pyproject.toml" | head -1)"
commit="$(git -C "$src" rev-parse --short HEAD)"
cat > "$dst/SOURCE.md" <<EOF
# Source

Synced from a local graphify checkout by \`scripts/sync-graphify.sh\`.

- graphify version: $version
- checkout commit: $commit
- upstream: https://github.com/Graphify-Labs/graphify (Apache-2.0, see LICENSE and NOTICE)

The skill drives the \`graphify\` CLI, which must be installed from the same checkout:
\`uv tool install --python 3.12 --editable "<checkout>[pdf,svg,watch]"\`
EOF

echo "synced graphify $version ($commit) -> $dst"
