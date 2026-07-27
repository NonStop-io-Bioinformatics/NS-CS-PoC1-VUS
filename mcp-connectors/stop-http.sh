#!/usr/bin/env bash
# Stop the HTTP-mode NS MCP connectors started by run-http.sh.
if pkill -f "mcp-connectors/.*server.py"; then
  echo "Stopped NS MCP HTTP connectors."
else
  echo "No NS MCP HTTP connectors were running."
fi
