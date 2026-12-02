# Day 9 - Flow & Apex as agent actions

Date: Mon 30 Nov - Wed 2 Dec 2026 (workbook Day 9, planned Sat 28 Nov)
Org: novahome-official

## Learn
- An agent action can be an autolaunched Flow or an Apex @InvocableMethod.
- Inputs and outputs need clear labels and descriptions: the agent's LLM reads them
  to decide when to call the action and what to pass in.
- Apex needs test classes; at least 75% coverage to deploy to production, 85% asked here.

## Part A-C: Flow "Get Order Status" (autolaunched, Active)
Inputs: OrderNumber, Email · Outputs: Found, OrderStatus, ShipmentStatus, ExpectedDelivery

1. Get Order: Order where OrderNumber = {!OrderNumber} (first record).
2. Decision "Order Found?" -> No ends the flow (Found stays false).
3. Get Matching Contact: Contact where AccountId = {!Get_Order.AccountId} AND Email = {!Email}.
   (Order has no contact field, so the email is checked against contacts on the order's account.)
4. Decision "Email Matches?" -> No ends the flow, so a wrong email gets no details.
5. Get Shipment: Shipment__c where Order__c = {!Get_Order.Id}.
6. Set Outputs: Found = true, OrderStatus, ShipmentStatus, ExpectedDelivery.

### Debug runs (Wed 2 Dec)
| Run | OrderNumber | Email | Result |
|---|---|---|---|
| 1 | 00000117 | arjun.nair@example.com | Found = true, Draft, Delivered, 18 Oct 2026 |
| 2 | 00000117 | priya.mehta@example.com | No matching contact -> "No" path, Found = false |
| 3 | 99999999 | arjun.nair@example.com | No order -> "No" path, Found = false |

### Problems fixed on the way
- Get Shipment first filtered on Order "Original Order ID" (a field for reduction orders, always
  empty here), so no shipment was found. Both fields appear as "Order from Get Order > Order ID"
  in the picker, so re-picking did not register as a change and was never saved. Fix: typed
  {!Get_Order.Id} into the Value box, then Save (saved 10:48 PM). The retrieved XML confirms
  <elementReference>Get_Order.Id</elementReference>.
- Decision label and outcome label were swapped; one API name was used twice (Email_Matches);
  "Shipment__c" was typed into an API Name field (double underscore not allowed).
- Debug inputs were entered in the wrong boxes twice (the popup lists Email first), and once
  "00000117 " had a trailing space -> no order found.

## Part D: Apex "WarrantyEligibilityService"
- @InvocableMethod "Check Warranty Eligibility" (category NovaHome).
- Inputs: Serial Number, Customer Email. Outputs: Found, Eligible, Warranty Status,
  Product Category, End Date, Days Remaining, Message.
- Same privacy rule as the flow: details only when the email belongs to the warranty's contact
  or a contact on the same account; otherwise the same "could not find" message as an unknown
  serial, so it never confirms someone else's serial number exists.
- Eligible = Status is Active and End Date is today or later. Bulk-safe (one query per object),
  `with sharing` + `WITH USER_MODE`.

Test class WarrantyEligibilityServiceTest: 9 tests, all pass, coverage **100%**.
Real-data check (scripts/day09-warranty-check.apex):
| Serial | Email | Result |
|---|---|---|
| NH-SN-1001 | priya.mehta@example.com | Eligible, Furniture, until 5 Nov 2029 |
| NH-SN-1001 | arjun.nair@example.com | Not found (wrong email) |
| NH-SN-1009 | harpreet.singh@example.com | Found, Expired 21 Oct 2026 |
| NH-SN-9999 | priya.mehta@example.com | Not found |

## What I learned
- Debug runs the saved version: if "Last saved on" did not change, the fix is not in.
- Two fields can look the same in the resource picker; the debug log shows the real API name.
- Checking identity (email + order/serial) inside the action keeps the agent safe even if the
  agent's instructions are bypassed.

Next (Day 10): add both actions to the Service Agent and give the agent user access to the
flow and the Apex class.

Evidence: docs/screenshots/day09/, docs/day09-apex-test-result.txt,
docs/day09-warranty-check-result.txt
