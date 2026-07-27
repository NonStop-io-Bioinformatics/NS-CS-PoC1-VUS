# NS MCP Connector Details

Configuration values for the four NS MCP connectors, as entered in Claude Science:
**Settings → Connectors → Add connector → Local command** (Arguments and
Environment variables are under *Advanced settings*).

**Prerequisite:** the databases must be running —
`cd reporting-service && docker compose up -d order-db case-db variant-db report-db`

**Shared Command** (identical for all four — the connectors' venv Python):

```
/home/tabish/NonStop/NS_CS_PoC1/mcp-connectors/.venv/bin/python
```

Only the **Arguments** (which server) and **Environment variables** (which DB) differ.
Environment variables are `KEY` / `VALUE` pairs (one per row).

---

## 1. ns-order-db  — LIMS orders/patients (read-only, de-identified)

| Field | Value |
|-------|-------|
| **Name** | `ns-order-db` |
| **Command** | `/home/tabish/NonStop/NS_CS_PoC1/mcp-connectors/.venv/bin/python` |
| **Arguments** | `/home/tabish/NonStop/NS_CS_PoC1/mcp-connectors/order-db/server.py` |

| Env key | Env value |
|---------|-----------|
| `ORDER_DB_DSN` | `postgresql://order_svc:order_pass@localhost:5433/order_db` |
| `DEIDENTIFY` | `true` |

---

## 2. ns-case-db  — tertiary-analysis results / called variants (read-only)

| Field | Value |
|-------|-------|
| **Name** | `ns-case-db` |
| **Command** | `/home/tabish/NonStop/NS_CS_PoC1/mcp-connectors/.venv/bin/python` |
| **Arguments** | `/home/tabish/NonStop/NS_CS_PoC1/mcp-connectors/case-db/server.py` |

| Env key | Env value |
|---------|-----------|
| `CASE_DB_DSN` | `postgresql://case_svc:case_pass@localhost:5434/case_db` |

---

## 3. ns-variant-db  — internal knowledge base (read + gated reclassification write)

| Field | Value |
|-------|-------|
| **Name** | `ns-variant-db` |
| **Command** | `/home/tabish/NonStop/NS_CS_PoC1/mcp-connectors/.venv/bin/python` |
| **Arguments** | `/home/tabish/NonStop/NS_CS_PoC1/mcp-connectors/variant-db/server.py` |

| Env key | Env value |
|---------|-----------|
| `VARIANT_DB_DSN` | `postgresql://variant_svc:variant_pass@localhost:5435/variant_db` |

> Keep the `submit_classification` tool on **Ask each time** — it's the gated clinical write.

---

## 4. ns-report-db  — signed-out patient reports (read + gated reanalysis flag, de-identified)

| Field | Value |
|-------|-------|
| **Name** | `ns-report-db` |
| **Command** | `/home/tabish/NonStop/NS_CS_PoC1/mcp-connectors/.venv/bin/python` |
| **Arguments** | `/home/tabish/NonStop/NS_CS_PoC1/mcp-connectors/report-db/server.py` |

| Env key | Env value |
|---------|-----------|
| `REPORT_DB_DSN` | `postgresql://report_svc:report_pass@localhost:5436/report_db` |
| `DEIDENTIFY` | `true` |

---

## Remote / HTTPS mode (keeps the Claude Science sandbox ON)

Local-command connectors run *inside* the sandbox and can't reach the DBs, so they
require `--dangerously-no-sandbox`. To keep the sandbox on, register them as **Remote**
— but Claude Science's `safeFetch` accepts **public HTTPS only** (no http, no
localhost). So we run them as host-side HTTP servers and expose each via an HTTPS tunnel:

```bash
cd mcp-connectors
./run-http.sh       # start the 4 HTTP servers on 127.0.0.1:9001-9004
./run-tunnels.sh    # prints a public https://<random>.trycloudflare.com/mcp per connector
```

Then in Claude Science: Add connector → **Remote** → transport **Streamable HTTP**
(no OAuth), one per printed URL. Relaunch `claude-science serve` (no
`--dangerously-no-sandbox`). Stop with `./stop-tunnels.sh` then `./stop-http.sh`.

Requirements / caveats:
- Needs `cloudflared` (in `~/.local/bin`); `run-tunnels.sh` forces `--protocol http2`
  (the default QUIC/UDP path is blocked in this environment).
- The servers relax MCP's DNS-rebinding host check in HTTP mode (tunnel Host isn't
  localhost), otherwise the handshake fails with `421 Invalid Host`.
- **Tunnel URLs are ephemeral** — they change on every `run-tunnels.sh` restart, so
  re-register after a restart. A stable URL needs a *named* Cloudflare tunnel
  (Cloudflare account + a domain).
- **Security:** quick-tunnel URLs are public and unauthenticated — synthetic data
  only; stop them after use. Add bearer-token auth before exposing anything real.

## Notes
- DSNs use `localhost` because the connector processes run on the **host** — either as
  Local-mode stdio, or as the HTTP servers behind the tunnel — so they reach the DB
  ports directly.
- Ports `5433–5436` map to order / case / variant / report DB respectively.
- Local-mode values match the live registrations in `~/.claude-science/mcp/local-mcp.json`.
