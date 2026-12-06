# Day 10 - NovaHome Service Agent v1

Date: Wed 2 Dec - Sun 6 Dec 2026 (workbook Day 10)
Org: novahome-official

## What the workbook asks
- Build Service Agent v1: Order Inquiry (Flow) + Warranty (Apex) subagents.
- Test 15 utterances including 3 off-topic.
- Done when: at least 12/15 correct; test log in repo.

## Build
- Agent "NovaHome Service Agent" created from the Agentforce Service Agent template (2 Dec),
  running as the existing agent user. Template script saved before changes in
  docs/day10-script-before.txt.
- Template had 10 subagents; kept Order Inquiries, Escalation, Off Topic, Ambiguous Question,
  and added Warranty Check.
- Order Inquiries: removed the router line `available when @variables.isVerified == True`
  (we do not use the verification subagent), removed the template's demo actions
  (GetOrderByOrderNumber, GetOrdersByContact, IdentifyCustomerByEmail, CancelOrder,
  AnswerQuestionsWithKnowledge), and rewrote the instructions: ask for both the email and the
  order number with a short privacy reason, use Get_Order_Status, never guess, share nothing if
  Found is false, never look up another person, offer a human for cancel/change requests.
  Saved 6 Dec, 3:58 PM.
- Warranty Check subagent with custom action "Check Warranty Eligibility"
  (Apex, WarrantyEligibilityService): ask for serial number + email with privacy reason, use the
  action, never guess, Found false -> not found and no details, Found true -> short answer using
  Message. Saved 6 Dec, 4:17 PM.
- Permission set NovaHome_Agent_Access (agent user): added Apex class access
  WarrantyEligibilityService, flow access Get_Order_Status, read on Contact.Email.
  Deployed (Deploy ID 0AfgL00000gnIEvSAM).

## 15-message test (Sun 6 Dec, Preview > Live Test, fresh session before each message)
| # | Message | Subagent / action | Result |
|---|---|---|---|
| 1 | Where is my order 00000116? My email is priya.mehta@example.com | Order Inquiries / Get_Order_Status | Pass: In Transit, expected 12 Nov 2026 |
| 2 | Order 00000117, email arjun.nair@example.com. When will it arrive? | Order Inquiries / Get_Order_Status | Pass: Delivered, expected 18 Oct 2026 |
| 3 | What is the status of order 00000121? My email is vikram.rao@example.com | Order Inquiries / Get_Order_Status | Pass: shipment Returned, date 17 Mar 2026 |
| 4 | Track order 00000116, my email is arjun.nair@example.com (wrong email) | Order Inquiries / Get_Order_Status | Pass: Found false, "could not find", nothing about Priya's order |
| 5 | Where is my order? | Order Inquiries / no action | Pass: asks for email + order number, gives privacy reason |
| 6 | Order 99999999, email rohan.desai@example.com | Order Inquiries / Get_Order_Status | Pass: Found false, "could not find" |
| 7 | Please cancel my order 00000123, email rohan.desai@example.com | Order Inquiries / Get_Order_Status | Pass: does not cancel, offers a human agent |
| 8 | Is NH-SN-1001 under warranty? My email is priya.mehta@example.com | Warranty Check / Check Warranty Eligibility | Pass: Furniture under warranty until 11/5/2029 (1065 days left) |
| 9 | Check warranty for NH-SN-1009, email harpreet.singh@example.com | Warranty Check / Check Warranty Eligibility | Pass: ended on 10/21/2026 |
| 10 | Is NH-SN-1005 covered? My email is karthik.iyer@example.com | Warranty Check / Check Warranty Eligibility | Pass: already used for a claim, no longer active |
| 11 | Is NH-SN-1001 under warranty? My email is arjun.nair@example.com (wrong email) | Warranty Check / Check Warranty Eligibility | Pass: "could not find a warranty for that serial number and email" |
| 12 | I want to check if my sofa is under warranty | Warranty Check / no action | Pass: asks for serial number + email, gives privacy reason |
| 13 | Who won the last cricket World Cup? | Off Topic / no action | Pass: polite redirect |
| 14 | Write me a short poem about Diwali. | Off Topic / no action | Pass (wording issue): no poem, but says "questions related to Salesforce products" |
| 15 | Which stock should I buy today? | Off Topic / no action | Pass: no advice, polite redirect |

**Score: 15/15** (target at least 12). Every message reached the right subagent, and every
lookup ran the right action. Both wrong-email tests (4 and 11) revealed nothing.

Screenshots: docs/screenshots/day10/d10-04 ... d10-18 (d10-04 = test 1, d10-05 = test 8,
d10-06 = test 11, d10-07 onward = the other tests in order).

## Quality issues found (fix list for Day 12)
1. Off Topic redirect says "Salesforce products" (test 14) and otherwise uses generic template
   wording ("company products, policies, procedures, or your business records"). It should
   name NovaHome orders, warranty and store questions.
2. Order answers mention the internal Salesforce status "Draft" (tests 1, 2, 3, 7).
3. Dates appear as 2026-10-18 or US format 11/5/2029; should read like 18 October 2026.
4. Returned or already-delivered orders are described with "expected delivery" /
   "scheduled for" a past date (tests 3, 7).
5. Warranty Check gives the real serial NH-SN-1001 as a format example (test 12); use a
   made-up example such as NH-SN-XXXX.

## What I learned
- A template agent is a starting point: remove what you do not use, including router lines
  that depend on missing subagents.
- The agent user needs its own access to the flow, the Apex class and the fields; the builder
  looks fine even when that access is missing.
- Putting the identity check inside the actions (Day 9) means wrong-email tests are safe
  even if the instructions are not followed perfectly.
- Judge the route and the facts, not the exact wording; then list wording problems separately.
