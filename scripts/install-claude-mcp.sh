#!/usr/bin/env bash
# Register Chargezen's hosted MCP server in Claude Code.
#
#   bash scripts/install-claude-mcp.sh                        # whole platform (default)
#   bash scripts/install-claude-mcp.sh smartytap subscriptions # only these products
#   bash scripts/install-claude-mcp.sh --scope user            # pass a Claude Code scope (local, user, project)
#
# Register either the whole-platform server or product servers, not both: the
# whole-platform server already holds every product's tools, so adding both
# lists those tools twice and asks you to sign in once per server.
#
# Sign-in is OAuth in the browser the first time Claude Code connects (run /mcp
# in Claude Code). No API key or secret is stored by this script.
#
# Safe to re-run: a server name that is already registered is left as it is.
set -euo pipefail

BASE_URL="https://mcp.chargezen.com/mcp"
PRODUCTS="smartytap concierge subscriptions checkoutos spark"

usage() {
  sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'
  echo
  echo "Products: ${PRODUCTS}"
}

scope_args=()
selected=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    -s|--scope)
      [ "$#" -ge 2 ] || { echo "error: $1 needs a value (local, user or project)" >&2; exit 2; }
      scope_args=(--scope "$2"); shift 2 ;;
    --scope=*) scope_args=(--scope "${1#--scope=}"); shift ;;
    -*) echo "error: unknown option $1" >&2; usage >&2; exit 2 ;;
    *)
      product="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
      case " ${PRODUCTS} " in
        *" ${product} "*) selected+=("${product}") ;;
        *) echo "error: unknown product '$1' (choose from: ${PRODUCTS})" >&2; exit 2 ;;
      esac
      shift ;;
  esac
done

command -v claude >/dev/null 2>&1 || { echo "error: the 'claude' CLI is not on your PATH. Install Claude Code first." >&2; exit 1; }

# add_server NAME URL: adds the server unless that name is already registered.
add_server() {
  local name="$1" url="$2"
  if claude mcp get "${name}" >/dev/null 2>&1; then
    echo "Skipped ${name}: already registered (check it with 'claude mcp get ${name}'; remove it with 'claude mcp remove ${name}')."
    return 0
  fi
  claude mcp add --transport http ${scope_args[@]+"${scope_args[@]}"} "${name}" "${url}"
  echo "Added ${name} -> ${url}"
}

if [ "${#selected[@]}" -eq 0 ]; then
  add_server chargezen "${BASE_URL}"
else
  if claude mcp get chargezen >/dev/null 2>&1; then
    echo "Note: the whole-platform server 'chargezen' is also registered, so these tools will be listed twice." >&2
    echo "      Remove it with 'claude mcp remove chargezen' if you only want the product servers." >&2
  fi
  for product in "${selected[@]}"; do
    add_server "chargezen-${product}" "${BASE_URL}/${product}"
  done
fi

echo "Next: run /mcp in Claude Code, choose the server and sign in to Chargezen in the browser."
