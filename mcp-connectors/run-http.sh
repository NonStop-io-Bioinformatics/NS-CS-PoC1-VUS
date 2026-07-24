#!/usr/bin/env bash
# Run the four NS MCP connectors as HTTP (streamable-http) servers on localhost.
# This is the SANDBOX-COMPATIBLE mode: Claude Science connects to these as
# *Remote* connectors (host-side), so its execution sandbox can stay ON.
#
# Prereq: the DBs must be up:
#   cd ../reporting-service && docker compose up -d order-db case-db variant-db report-db
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PY="$HERE/.venv/bin/python"
LOG="$HERE/.http-logs"; mkdir -p "$LOG"

launch() {  # <dir-name> <env KEY=VAL ...>
  local name="$1"; shift
  # setsid + nohup: fully detach so the servers keep running after this script exits.
  setsid env "$@" nohup "$PY" "$HERE/$name/server.py" >"$LOG/$name.log" 2>&1 </dev/null &
  echo "  started $name (session $!)"
}

echo "Starting NS MCP connectors in HTTP mode..."
launch order-db   MCP_TRANSPORT=http MCP_PORT=9001 MCP_HOST=127.0.0.1 ORDER_DB_DSN="postgresql://order_svc:order_pass@localhost:5433/order_db"     DEIDENTIFY=true
launch case-db    MCP_TRANSPORT=http MCP_PORT=9002 MCP_HOST=127.0.0.1 CASE_DB_DSN="postgresql://case_svc:case_pass@localhost:5434/case_db"
launch variant-db MCP_TRANSPORT=http MCP_PORT=9003 MCP_HOST=127.0.0.1 VARIANT_DB_DSN="postgresql://variant_svc:variant_pass@localhost:5435/variant_db"
launch report-db  MCP_TRANSPORT=http MCP_PORT=9004 MCP_HOST=127.0.0.1 REPORT_DB_DSN="postgresql://report_svc:report_pass@localhost:5436/report_db"  DEIDENTIFY=true

cat <<EOF

Remote connector URLs (transport: Streamable HTTP):
  ns-order-db    http://127.0.0.1:9001/mcp
  ns-case-db     http://127.0.0.1:9002/mcp
  ns-variant-db  http://127.0.0.1:9003/mcp
  ns-report-db   http://127.0.0.1:9004/mcp

Logs: $LOG/     Stop: $HERE/stop-http.sh
EOF
