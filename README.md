# Chargezen MCP Starter for Claude Code & Cursor

Copy-paste configuration for connecting Claude Code and Cursor to Chargezen's hosted MCP server, `https://mcp.chargezen.com/mcp`, plus a sample Agent Skill (`skills/retention-triage`). The server uses OAuth 2.1 with PKCE: you sign in to Chargezen in the browser and there is no API key to copy. The assistant acts as the teammate who signed in, with that teammate's Chargezen permissions, and destructive tools ask for the user's confirmation before they run.

The same server also works in ChatGPT, Claude and other assistants that support remote MCP servers; see the [MCP docs](https://chargezen.com/developers/mcp). This repo covers Claude Code and Cursor only.

You need a Chargezen workspace. SmartyTap and Concierge Starter start at US$20/mo. Using the tools from an assistant does not use Chargezen credits, except Alchemy videos and voice-overs, which spend credits; texts an assistant sends use your text credit as they do from Chargezen ([Usage and credits](https://chargezen.com/developers/mcp)).

## Pick one server

Register **either** the whole-platform server **or** one or more product servers, not both. The whole-platform server already holds every product's tools, so adding both lists each tool twice and asks you to sign in once per server.

| Server | URL | Choose it when |
|---|---|---|
| Whole platform (default) | `https://mcp.chargezen.com/mcp` | You work across products, for example the retention-triage skill (Subscriptions + inbox + SmartyTap). Also covers your Chargezen plan and credits. |
| SmartyTap | `https://mcp.chargezen.com/mcp/smartytap` | Email and text flows, campaigns, lists and segments, the inbox. |
| Concierge | `https://mcp.chargezen.com/mcp/concierge` | Agents, knowledge, orders and shipping, the inbox, channel setup. |
| Subscriptions | `https://mcp.chargezen.com/mcp/subscriptions` | Subscriptions, plans, invoices, failed payments. |
| CheckoutOS | `https://mcp.chargezen.com/mcp/checkoutos` | Checkout and post-purchase upsells, discounts, checkout rules, branding. |
| Spark! | `https://mcp.chargezen.com/mcp/spark` | Partner program (read only) and Alchemy videos. |

The whole platform has more than 450 tools. A product server lists only that product's tools (and loyalty tools, for Concierge, Subscriptions and CheckoutOS), which leaves your assistant fewer to choose from. The current per-server tool counts and the full tool list are in the [MCP docs](https://chargezen.com/developers/mcp).

Your client must support OAuth Client ID Metadata Documents: Chargezen has no API keys for MCP and no dynamic client registration.

## 60-Second Quickstart

### Claude Code

```bash
git clone https://github.com/Chargezen/chargezen-mcp-claude-code-starter.git
cd chargezen-mcp-claude-code-starter

# Whole platform (registers one server named "chargezen"):
bash scripts/install-claude-mcp.sh

# Or only some products (registers "chargezen-smartytap", "chargezen-subscriptions", ...):
bash scripts/install-claude-mcp.sh smartytap subscriptions

# Add --scope user to make the servers available in every project (default: local).
```

The script runs `claude mcp add --transport http <name> <url>` for each server and skips any name that is already registered, so it is safe to re-run. Then run `/mcp` in Claude Code, choose the server and sign in.

Without the script:

```bash
claude mcp add --transport http chargezen https://mcp.chargezen.com/mcp
```

### Cursor

```bash
mkdir -p .cursor && cp cursor/mcp.json .cursor/mcp.json
```

`cursor/mcp.json` registers the whole-platform server. For product servers instead, replace its contents with only the products you use, for example:

```json
{
  "mcpServers": {
    "chargezen-smartytap": { "url": "https://mcp.chargezen.com/mcp/smartytap" },
    "chargezen-subscriptions": { "url": "https://mcp.chargezen.com/mcp/subscriptions" }
  }
}
```

### Agent Skills

```bash
# Chargezen's published skills:
npx skills add Chargezen/skills

# Check the public Agent Skills index:
curl -fsSL https://chargezen.com/.well-known/agent-skills/index.json | head -n 30
```

The sample skill in `skills/retention-triage/SKILL.md` names the exact Chargezen tools to call for failed-payment and churn triage, in read → draft → act order. Copy the folder into your client's skills directory (for Claude Code, `.claude/skills/`).

### REST API (optional, not used by MCP)

Scripts that call Chargezen's REST API at `https://api.chargezen.com/v1` need a workspace API key: send its key ID as `X-Chargezen-Key-Id: ekid_...` and its secret as `Authorization: Bearer esk_...`. Nothing in this repo uses it.

## Canonical Docs, Markdown Mirrors & Agent Skills

- Chargezen MCP docs: https://chargezen.com/developers/mcp ([Markdown mirror](https://chargezen.com/developers/mcp.md))
- Claude Code connect guide: https://chargezen.com/mcp/connect/claude-code ([Markdown mirror](https://chargezen.com/mcp/connect/claude-code.md))
- Compact AI MCP directory: https://chargezen.com/llms-mcp.md
- Agent Skills: https://github.com/Chargezen/skills (index: https://chargezen.com/.well-known/agent-skills/index.json)

## Troubleshooting

- **HTTP `401` with `{"error":"invalid_token"}`:** the client has no valid token for this exact server URL (never signed in, expired or revoked, or a token issued for a different Chargezen server). Sign in again: in Claude Code run `/mcp` and choose the server. The `WWW-Authenticate` header tells the client where to sign in.
- **HTTP `404`:** the product in the URL is not one of `smartytap`, `concierge`, `subscriptions`, `checkoutos`, `spark`.
- **Tool result `PERMISSION_REQUIRED`:** the signed-in teammate's Chargezen role lacks the permission that tool needs. Each tool checks the same permission as the matching Chargezen screen, on every call. Ask a workspace admin; retrying will not help.
- **Tool result `PRO_PLAN_REQUIRED`:** the tool belongs to a Pro plan and the workspace is on that product's Starter plan.
- **Tool result `CONFIRMATION_REQUIRED`:** the tool is destructive and needs the user's OK. Show the user what will happen; if they agree, repeat the identical call with the returned `confirmation_token`. It works once, for those exact arguments, for 10 minutes. Clients that can show a form get Chargezen's confirmation form instead, where the user can also choose to always allow that one tool on that connection. Clients Chargezen trusts to confirm actions themselves ask with their own prompt.
- **Tool result `CONFIRMATION_INVALID` or `CONFIRMATION_DECLINED`:** the token was used, expired or did not match the call, or the user declined. Nothing ran.
- **Tools listed twice:** you registered the whole-platform server and product servers. Keep one: `claude mcp remove chargezen`, or remove the `chargezen-<product>` servers.
- **Read only:** switch on Read only on the Chargezen sign-in screen to keep just the permissions that view data.

## Honest Scope Note

Chargezen's MCP server covers Chargezen's own products: subscriptions, checkout, loyalty, customer conversations, email and text marketing, voice and partner programs, for a Chargezen workspace. It is not a general connector to other SaaS apps. If you need to wire many unrelated apps together and don't run your commerce or customer messaging on Chargezen, a general integration platform such as Zapier MCP or Composio fits better.

## License

MIT — see [LICENSE](LICENSE).
