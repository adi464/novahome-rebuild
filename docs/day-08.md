# Day 8 - The new Agentforce Builder

Date: Mon 30 Nov 2026 (workbook Day 8)
Agent: NovaHome FAQ Agent · Version 1 and Version 2

## Learn
- Agentforce Builder has two views of the same agent: Canvas (forms) and Script (text).
  A change in one shows up in the other.
- Save = keep a draft. Commit Version = freeze a version (like a git commit).
  New Version = start the next version from the current one.
- Preview runs a live test; the trace shows subagent, reasoning and output evaluation.

## Hands-on
1. Committed Version 1 (it was still a draft from Day 4-7).
2. New Version -> Version 2.
3. Script view: added one sentence to the end of the agent-level (system) instructions:
   "When you ask for the email and order number, briefly explain that this keeps the
   customer's information private."
   Saved 10:13 AM, 0 errors (3 warnings, 5 info).
4. Switched back to Canvas: Agent-Level Instructions shows the new sentence.
5. Committed Version 2. Version 2 is now the active version.
6. Preview, fresh session, same question on both versions:
   "Can you check the status of my order?"

## v1 vs v2
| Version | Answer | Output Evaluation |
|---|---|---|
| v1 | Asks for order number + email: "This helps me find the correct order details for you." | SMALL_TALK |
| v2 | "To protect your privacy, I'll need both the email address you used for the order and your order number." | GROUNDED |

Difference (1 line): v2 adds one instruction, so the agent now explains it asks for email +
order number to protect the customer's privacy; v1 asks for the same details without that reason.

## What I learned
- Script view is the whole agent as text: system instructions, router, subagents, actions.
- One sentence of instruction changes the wording of answers, so every change needs a re-test.
- Versions let me compare old and new behaviour side by side and go back if needed.

Evidence: docs/screenshots/day08/, docs/day08-script-before.txt
