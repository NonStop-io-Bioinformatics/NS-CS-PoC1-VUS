"""Smoke-test the four NS MCP connectors over HTTP (streamable-http).

Connects exactly as Claude Science would to a Remote connector, lists tools, and
calls a sample tool. Retries so it can be run right after run-http.sh.

    .venv/bin/python verify-http.py
"""
import asyncio

from mcp import ClientSession
from mcp.client.streamable_http import streamablehttp_client

TARGETS = [
    ("ns-order-db",   "http://127.0.0.1:9001/mcp", "get_order",         {"order_id": "ORD-2026-00011"}),
    ("ns-case-db",    "http://127.0.0.1:9002/mcp", "get_case_variants", {"case_id": "CASE-2026-00011"}),
    ("ns-variant-db", "http://127.0.0.1:9003/mcp", "lookup_variant",    {"chrom": "11", "pos": 108293999, "ref": "G", "alt": "A"}),
    ("ns-report-db",  "http://127.0.0.1:9004/mcp", "list_reports",      {"limit": 2}),
]


async def check(name, url, tool, args, retries=20):
    last = None
    for _ in range(retries):
        try:
            async with streamablehttp_client(url) as (read, write, _get_sid):
                async with ClientSession(read, write) as session:
                    await session.initialize()
                    tools = await session.list_tools()
                    res = await session.call_tool(tool, args)
                    text = res.content[0].text if res.content else "(no content)"
                    print(f"OK   {name}  ({len(tools.tools)} tools)  {tool} -> {text[:110]}")
                    return True
        except Exception as e:  # noqa: BLE001
            last = e
            await asyncio.sleep(1)
    print(f"FAIL {name}: {type(last).__name__}: {last}")
    return False


async def main():
    results = []
    for name, url, tool, args in TARGETS:
        results.append(await check(name, url, tool, args))
    print("\n" + ("ALL HTTP CONNECTORS OK" if all(results) else "SOME FAILED"))


if __name__ == "__main__":
    asyncio.run(main())
