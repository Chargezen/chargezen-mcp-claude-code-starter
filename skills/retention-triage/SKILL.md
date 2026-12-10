---
name: retention-triage-workflow
description: >-
  Sample SKILL.md workflow demonstrating Chargezen MCP read -> draft -> human-approval
  execution tiers across Subscriptions, SmartyTap, and Concierge.
---

# Retention Triage Workflow (Read / Write / Confirm Tiers)

1. **Read tier (autonomous, zero side effects):**
   - Call Subscriptions MCP to inspect failed billing attempts and upcoming skips over the last 7 days.
   - Call Concierge MCP to review open cancellation-intent conversations across phone, SMS, WhatsApp, and email.
2. **Draft tier (low-risk write):**
   - Prepare personalized recovery email/SMS drafts in SmartyTap using verified workspace brand copy.
   - Never fabricate discounts or emit sends without approval.
3. **Confirm tier (human approval gate required):**
   - Present the exact recipient list, subscription contract IDs, and message copy to a teammate.
   - Only trigger customer-impacting mutations (cancel, swap, order-now, or campaign launch) after explicit teammate confirmation.

## Official Skills Index

Install the complete Chargezen skills catalog:

```bash
npx skills add Chargezen/skills
```

Machine-readable manifest: https://chargezen.com/.well-known/agent-skills/index.json
