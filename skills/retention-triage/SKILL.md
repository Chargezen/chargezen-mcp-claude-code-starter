---
name: retention-triage
description: >-
  Triage at-risk subscribers in a Chargezen workspace through the Chargezen MCP
  server: find failed subscription payments, read each subscription, its coming
  orders and the customer's open conversations, draft a SmartyTap win-back
  campaign, and only then propose subscription changes or a launch, each of which
  Chargezen asks the user to confirm. Use when asked to review failed payments,
  churn risk, cancellation requests or a win-back campaign in Chargezen.
compatibility: >-
  Needs the Chargezen MCP server at https://mcp.chargezen.com/mcp, signed in as a
  teammate with Subscriptions, inbox and SmartyTap permissions. On product
  servers instead, connect both /mcp/subscriptions and /mcp/smartytap.
---

# Retention triage

Work in three tiers, in this order. Read everything before drafting, and draft
before proposing any change. Pass every reference (`customer_ref`,
`subscription_ref`, document addresses) exactly as a Chargezen result returned
it: Chargezen refuses a reference the connection has not seen.

## 1. Read (no side effects)

1. `chargezen.admin_subscriptions.failed_payments.v1`: subscription renewals
   whose payment failed, still being retried or waiting on the store by default
   (or those that ran out of retries), with why the last attempt failed, how
   many times it failed, the next retry and the `customer_ref` /
   `subscription_ref` to use below.
2. `chargezen.customers.search.v1`: find a customer the user names, when you did
   not start from a failed payment.
3. `chargezen.admin_customer_subscriptions.search.v1` (every stored status) or
   `chargezen.admin_customer_subscriptions.find.v1` (across the workspace by
   status, product or next charge date), then
   `chargezen.admin_customer_subscriptions.get.v2` for the exact subscription.
4. `chargezen.admin_customer_subscriptions.upcoming_orders.v1`: what the coming
   orders hold and when they charge.
5. `chargezen.inbox.list.v1` (filter with `search`, or `customer_uuid` from a
   customer result), then
   `chargezen.inbox.get.v1`: the customer's conversations, to spot
   cancellation requests or complaints. `chargezen.history.search.v1` finds what
   they said in past conversations.
6. `chargezen.workspace_brand.get.v1`: the brand's name, description, colors,
   support contact and what Concierge is told about the business, for drafts.

Summarise for the user: who is at risk, why (failed card, blocked charge, a
complaint, a cancellation request), and what you suggest for each.

## 2. Draft (nothing reaches a customer)

For a win-back email or text to a list or segment:

1. `chargezen.smartytap_campaigns.authoring_options.v1`: senders, lists,
   segments, personalization and whether the workspace can send texts.
2. `chargezen.smartytap_campaigns.create.v2`: creates the campaign as a Draft.
3. `chargezen.email_documents.apply_ops.v1`: write the email at the document
   address in the campaign's messages. This tool is marked destructive, so
   Chargezen asks the user to confirm each edit (see "Confirmation" below).
4. `chargezen.smartytap_campaigns.preview.v2` to check the email, and
   `chargezen.smartytap_campaigns.preview_audience.v1` to count recipients and
   cost.

Do not invent discounts, prices or offers: use only what the user or the
workspace's data gives you.

## 3. Act (each call asks the user first)

Show the user the exact recipients, subscription references and copy before
calling any of these. Each is marked destructive in Chargezen's tool listing:

- `chargezen.smartytap_campaigns.send_test.v2`: send a test of the campaign.
- `chargezen.smartytap_campaigns.launch.v1`: launch it, once the user agrees
  to the recipient count and cost from `preview_audience`.
- `chargezen.inbox.reply.v1`: answer the customer in their conversation.
- `chargezen.admin_customer_subscriptions.request_payment_method_update.v1`:
  send the customer the secure way to update the card (for a Chargezen
  subscription, Shopify emails them a link).
- `chargezen.admin_customer_subscriptions.skip_next.v1`,
  `chargezen.admin_customer_subscriptions.pause.v1`,
  `chargezen.admin_customer_subscriptions.apply_discount.v1`,
  `chargezen.admin_customer_subscriptions.swap_product.v1` (list choices first
  with `chargezen.admin_customer_subscriptions.list_swap_options.v1`) and
  `chargezen.admin_customer_subscriptions.cancel.v1`.

## Confirmation

Chargezen, not this skill, enforces confirmation for destructive tools:

- Clients Chargezen trusts to confirm actions themselves ask the user with
  their own prompt.
- Otherwise the client shows Chargezen's confirmation form, or the call returns
  `CONFIRMATION_REQUIRED` with a `confirmation_token`. Show the user what will
  happen and, only if they agree, repeat the identical call with that
  `confirmation_token`. The token works once, for those exact arguments, for
  10 minutes. Declining in Chargezen's form returns `CONFIRMATION_DECLINED`.
- The user can choose "always allow" for one tool on one connection in
  Chargezen's form; later calls of that tool there are not asked again.
- An identical change repeated within two minutes returns the first call's
  result instead of acting again.
- Every tool also checks the signed-in teammate's own Chargezen permissions; a
  missing one returns `PERMISSION_REQUIRED`. Do not retry it.

## More skills

```bash
npx skills add Chargezen/skills
```

Index: https://chargezen.com/.well-known/agent-skills/index.json
