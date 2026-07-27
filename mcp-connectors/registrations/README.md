# Connector registrations (version-controlled)

The source of truth for **how the four NS connectors are registered in Claude
Science**, kept in-repo so the whole org can reproduce the setup instead of it
living only in one person's `~/.claude-science/`.

Two modes are provided — pick one:

| File | Mode | Sandbox | When |
|------|------|---------|------|
| [`local-mcp.json`](local-mcp.json) | Local command (stdio) | must be **OFF** (`--dangerously-no-sandbox`) | quick local dev |
| [`remote-connectors.json`](remote-connectors.json) | Remote (HTTPS via tunnel) | stays **ON** ✅ | **recommended** — org default |

> Both point at the same four servers, DSNs, de-identification, and gated writes —
> only the transport differs. Full field-by-field values: [`../../docs/ns-connector-details.md`](../../docs/ns-connector-details.md).

## Remote mode (recommended — keeps the sandbox on)

Claude Science's `safeFetch` accepts **public HTTPS only**, so the local servers must
be exposed via HTTPS tunnels (localhost/http is rejected).

1. Start the servers + tunnels host-side:
   ```bash
   cd ..                # mcp-connectors/
   ./run-http.sh        # HTTP servers on 127.0.0.1:9001-9004  (stop: ./stop-http.sh)
   ./run-tunnels.sh     # prints a public https://<random>.trycloudflare.com/mcp each (stop: ./stop-tunnels.sh)
   ```
2. In Claude Science: **Add connector → Remote → Streamable HTTP** (no OAuth), using
   each printed HTTPS URL (names as in [`remote-connectors.json`](remote-connectors.json)).
3. Run `claude-science serve` (WITHOUT `--dangerously-no-sandbox`).

Note: quick-tunnel URLs are **ephemeral** (change every restart → re-register) and
**public/unauthenticated** (synthetic data only). A stable URL needs a named
Cloudflare tunnel; add auth before exposing anything real.

## Local mode (stdio — requires no-sandbox)

```bash
./apply-local.sh      # substitutes the repo path and installs ~/.claude-science/mcp/local-mcp.json (backs up any existing)
```
Then run `claude-science serve --dangerously-no-sandbox`.

## Notes
- **Portability:** `local-mcp.json` uses a `__REPO__` token for the absolute path;
  `apply-local.sh` fills in each clone's real path. Remote URLs come from
  `run-tunnels.sh` and change per run, so they're registered by hand each time.
- **Prereqs:** the databases must be up (`cd ../../reporting-service && docker compose up -d order-db case-db variant-db report-db`); ports `5433-5436` = order/case/variant/report DB.
- **Credentials:** the DSNs embed the **synthetic** local DB passwords — fine to commit for this PoC. For a real deployment, don't commit real credentials; inject them via environment/secret substitution instead.
- These files mirror the live registration read from `~/.claude-science/mcp/local-mcp.json`.
