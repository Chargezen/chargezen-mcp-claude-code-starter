# Chargezen MCP Starter for Claude Code & Cursor

Copy-paste OAuth 2.1 MCP configuration and open `SKILL.md` starter pack connecting Claude Code, Cursor, and ChatGPT to Chargezen's hosted MCP server (`https://mcp.chargezen.com/mcp`) and per-product endpoints (`/mcp/smartytap`, `/mcp/concierge`, `/mcp/subscriptions`, `/mcp/checkoutos`, `/mcp/spark`) with read/write/human-approval tiers. Included with any Chargezen workspace starting at **US$20/mo** (zero per-seat fees, zero per-task MCP fees).

## Environment Variables (`.env.example`)

| Variable | Required | `ShopApiKey` Scope | Description |
|---|---|---|---|
| `CHARGEZEN_MCP_URL` | No | OAuth 2.1 + PKCE | Unified MCP endpoint `https://mcp.chargezen.com/mcp`. |
| `SMARTYTAP_MCP_URL` | No | OAuth 2.1 + PKCE | Scoped SmartyTap MCP endpoint `https://mcp.chargezen.com/mcp/smartytap`. |
| `CONCIERGE_MCP_URL` | No | OAuth 2.1 + PKCE | Scoped Concierge MCP endpoint `https://mcp.chargezen.com/mcp/concierge`. |
| `SUBSCRIPTIONS_MCP_URL` | No | OAuth 2.1 + PKCE | Scoped Subscriptions MCP endpoint `https://mcp.chargezen.com/mcp/subscriptions`. |
| `CHECKOUTOS_MCP_URL` | No | OAuth 2.1 + PKCE | Scoped CheckoutOS MCP endpoint `https://mcp.chargezen.com/mcp/checkoutos`. |
| `SPARK_MCP_URL` | No | OAuth 2.1 + PKCE | Scoped Spark! MCP endpoint `https://mcp.chargezen.com/mcp/spark`. |
| `SMARTYTAP_API_KEY` | Optional | `email:send`, `events:write` | Only needed if pairing MCP with direct REST/SMTP scripts. |

## 60-Second Quickstart

```bash
git clone https://github.com/Chargezen/chargezen-mcp-claude-code-starter.git
cd chargezen-mcp-claude-code-starter
cp .env.example .env

# Option A — Claude Code (registers unified + per-product OAuth MCP servers)
bash scripts/install-claude-mcp.sh

# Option B — Cursor (copy into your repo's .cursor/mcp.json)
mkdir -p .cursor && cp cursor/mcp.json .cursor/mcp.json

# Install Chargezen's official SKILL.md pack
npx skills add Chargezen/skills
```

Verify the public Agent Skills index is reachable:

```bash
curl -fsSL https://chargezen.com/.well-known/agent-skills/index.json | head -n 30
```

## Canonical Docs, Markdown Mirrors & Agent Skills

- Chargezen MCP docs: https://chargezen.com/developers/mcp ([Markdown mirror](https://chargezen.com/developers/mcp.md))
- Claude Code connect guide: https://chargezen.com/mcp/connect/claude-code ([Markdown mirror](https://chargezen.com/mcp/connect/claude-code.md))
- Compact AI MCP directory: https://chargezen.com/llms-mcp.md
- Open Agent Skills: `npx skills add Chargezen/skills` (https://chargezen.com/.well-known/agent-skills/index.json)

## Troubleshooting & Deliverability

- **OAuth 2.1 permissions:** Each MCP grant inherits the signing-in teammate's exact workspace RBAC role; risky write mutations (cancellations, outbound calls, campaign launches) enforce explicit human-approval gates.
- **No port-25 / SMTP dependencies:** All MCP traffic runs over HTTPS port 443 (`Streamable HTTP`). When pairing with SmartyTap email sending, verify SPF/DKIM/DMARC via 1-click Cloudflare DNS.
- **Error codes:** `401` = OAuth session expired (re-authenticate in client); `403 PERMISSION_REQUIRED` = teammate role lacks the required permission; `409` / `422` = domain-level conflict or invalid input.

## Honest Scope Note

If you need to stitch hundreds of unrelated non-commerce personal apps with arbitrary triggers and don't run a Chargezen commerce/comms stack, **Zapier MCP** or **Composio** cover broader consumer SaaS glue (at per-task pricing). Chargezen MCP wins when you want 1,000+ native commerce, subscriptions, email, SMS, voice, and support tools with built-in OAuth + human approval gates included free in your workspace.

## License

MIT — see [LICENSE](LICENSE).
