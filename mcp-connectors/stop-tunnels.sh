#!/usr/bin/env bash
# Stop the cloudflared quick tunnels started by run-tunnels.sh.
if pkill -x cloudflared; then
  echo "Stopped cloudflared tunnels."
else
  echo "No cloudflared tunnels were running."
fi
