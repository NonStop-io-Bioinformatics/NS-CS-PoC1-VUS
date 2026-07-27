#!/usr/bin/env bash
# Install the LOCAL (stdio) connector registrations into Claude Science.
# Substitutes __REPO__ with this clone's absolute path and writes local-mcp.json.
#
# NOTE: this REPLACES ~/.claude-science/mcp/local-mcp.json (a backup is made).
#       Local mode requires: claude-science serve --dangerously-no-sandbox
#       For sandbox-on, use Remote mode instead (see README.md + ../run-http.sh).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"                 # registrations/ -> mcp-connectors/ -> repo root
DEST="$HOME/.claude-science/mcp/local-mcp.json"

mkdir -p "$(dirname "$DEST")"
if [ -f "$DEST" ]; then
  cp "$DEST" "$DEST.bak"
  echo "Backed up existing registrations -> $DEST.bak"
fi
sed "s#__REPO__#${REPO}#g" "$HERE/local-mcp.json" > "$DEST"
echo "Installed LOCAL connector registrations -> $DEST"
echo "  repo path: $REPO"
echo "  reminder : Local mode needs 'claude-science serve --dangerously-no-sandbox'"
