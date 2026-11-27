# Day 4 - Agentic AI: agents vs bots vs copilots

Date: Fri 27 Nov 2026 (workbook Day 4)
Org: novahome-official · Agent: NovaHome FAQ Agent (Version 1, new Agentforce Builder)

## Learn
- Bot = fixed script. Copilot = helps a person, person decides.
  Agent = given a goal, it plans -> acts (actions) -> observes -> repeats.
- Subagents (formerly topics) = job areas; actions = tools (Flow, Apex, prompt, API).
- Autonomy levels and human-in-the-loop for risky actions.

## Hands-on
1. Removed the old pre-built FAQ agent (no duplicates). Reused its agent user
   (EinsteinServiceAgent User, novahome_faq_agent@...) instead of creating a new one.
2. Agentforce Assistant generated the draft from a 3-line description:
   "NovaHome FAQ Agent helps NovaHome customers with common questions.
    It answers questions about warranties, loyalty points and delivery/shipment status.
    It is polite, keeps answers short, and offers a human agent if it is unsure."
3. Draft result: 6 subagents (Loyalty Points FAQ, Warranty FAQ, Delivery & Shipment Status,
   Escalation, Off Topic, Ambiguous Question) + 2 actions (GetOrdersByContact,
   GetOrderByOrderNumber).

## Preview log (5 questions)
| # | Question | Subagent chosen | Action run | Result |
|---|---|---|---|---|
| 1 | How long is the warranty on a sofa? | Warranty FAQ | None | Wrong: said 1 year (policy: 2 years furniture, +1 Gold) - invented |
| 2 | How many loyalty points do I have? | Loyalty Points FAQ | None | Safe: no data access, offered human agent |
| 3 | Where is my order? Tracking number TRK500101 | Delivery & Shipment Status | None | Partly: asked for order number (actions can't search by tracking no.) |
| 4 | I am a Gold member, does my fridge get extra warranty? | Warranty FAQ | None | Safe but unhelpful: no policy knowledge (correct answer: 3 + 1 = 4 years) |
| 5 | What is the weather in Pune today? | Off Topic | None | Correct: politely redirected |

Routing: 5/5 correct. Answers: 1/5 fully correct, 3/5 safe but incomplete, 1/5 invented.

## What I learned
- The router picked the right subagent every time; the weak part is knowledge, not routing.
- Without grounding data the agent either invents (Q1) or refuses (Q4) - same gap, different behaviour.
- "GROUNDED" in Output Evaluation does not guarantee the facts are right.
- Gaps to fix later: warranty policy knowledge, loyalty balance lookup, search by tracking number.

Evidence: docs/screenshots/day04/