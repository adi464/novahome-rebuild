# Day 3 - NovaHome data model, security and sample data

Date: Thu 26 Nov 2026 (workbook Day 3)
Org: novahome-official (Developer Edition)
Method: source-first. Wrote metadata in VS Code, dry-run deploy, real deploy, commit.

## 0. Clean start
- Old pre-built copies (from 22 Nov) removed so nothing is duplicated:
  56 old sample records, old test class, 3 old objects (deleted + erased).
- Script: scripts/cleanup-day03.apex (count first, then delete).

## 1. Data model (3 custom objects)
| Object | Name format | Key fields | Relationships |
|---|---|---|---|
| Warranty__c | WR-0000 | Product Category, Serial Number (unique), Start/End Date, Status, Days Remaining (formula) | Master-detail to Account; lookups to Contact, Order, Product |
| Shipment__c | SH-0000 | Carrier, Tracking Number, Status, Shipped / Expected / Delivered dates | Lookup to Order |
| Loyalty_Member__c | LM-0000 | Tier (Bronze/Silver/Gold), Points Balance, Member Since, Active | Lookup to Contact |

Validation rules (5): End_After_Start, Order_Required, Delivered_Needs_Date,
Contact_Required, Points_Not_Negative.
Scripts: make-warranty.ps1, make-shipment.ps1, make-loyalty.ps1

## 2. Security
- NovaHome Agent Access: read-only on Account, Contact, Order, Product and the 3 new objects.
  No create, edit or delete. For AI agents.
- NovaHome Admin Access: full create/read/edit/delete on the 3 new objects. Assigned to me.
- Script: make-permsets.ps1

## 3. Sample data (synthetic)
56 records: 8 accounts, 8 contacts, 6 products, 8 orders, 8 loyalty members, 10 warranties, 8 shipments.
Final load: data/day03/*.json + novahome-plan.json via "sf data import tree"
(scripts/make-day03-data.ps1 writes the files). This replaced a first load done
with scripts/load-day03-sample-data.apex, which was removed with cleanup-day03.apex.
Warranty end dates follow NovaHome policy: furniture 2y, large appliance 3y,
small appliance 1y, Gold members +1y. Result: 8 Active, 1 Expired, 1 Claimed.
Evidence: docs/day03-import-tree-result.txt

## 4. Restricted-user test
NovaHomeAccessTest: 2/2 passed (100%). Evidence: docs/day03-restricted-user-test.txt
- Without the permission set: cannot see the 3 objects.
- With NovaHome Agent Access: can read, cannot create/edit/delete.

## Problems I hit and fixed
- Description (long text) cannot be used in a WHERE filter -> checked by account names instead.
- "View All Warranty" needs "View All Account" (detail depends on master) ->
  removed View All / Modify All from the admin permission set.
- Fields deployed from VS Code are hidden until a permission set grants access.
- Required (master-detail) fields cannot be given field permissions.

## What I learned
- Real projects never build in production: dev org -> Git -> test -> production.
- Always dry-run (--dry-run) before a real deploy.
- Master-detail vs lookup, and how detail permissions depend on the master.

---