#!/usr/bin/env bash
set -euo pipefail

# Register the unified Chargezen MCP server or product-scoped servers in Claude Code.
# Uses OAuth 2.1 + PKCE in the browser when first invoked — zero hardcoded secrets.
claude mcp add --transport http chargezen https://mcp.chargezen.com/mcp
claude mcp add --transport http smartytap https://mcp.chargezen.com/mcp/smartytap
claude mcp add --transport http concierge https://mcp.chargezen.com/mcp/concierge
claude mcp add --transport http subscriptions https://mcp.chargezen.com/mcp/subscriptions
claude mcp add --transport http checkoutos https://mcp.chargezen.com/mcp/checkoutos
claude mcp add --transport http spark https://mcp.chargezen.com/mcp/spark

echo "Installed Chargezen MCP endpoints. Next: run 'npx skills add Chargezen/skills'."
