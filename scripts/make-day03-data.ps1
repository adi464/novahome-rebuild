# Writes the Day 3 sample data as JSON files + a plan for: sf data import tree
$ErrorActionPreference = 'Stop'
$dir = Join-Path (Get-Location) 'data\day03'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$today = (Get-Date).Date
$TAG = 'NovaHome sample data'
function D($dt) { $dt.ToString('yyyy-MM-dd') }
function Ref($type, $id) { [ordered]@{ type = $type; referenceId = $id } }
function Save($file, $records) {
    $json = ConvertTo-Json -InputObject ([ordered]@{ records = $records }) -Depth 6
    [System.IO.File]::WriteAllText((Join-Path $dir $file), $json)
    Write-Host "created $file ($($records.Count) records)"
}

$fam     = @('Mehta', 'Nair', 'Kulkarni', 'Iyer', 'Joshi', 'Rao', 'Singh', 'Desai')
$first   = @('Priya', 'Arjun', 'Sneha', 'Karthik', 'Anita', 'Vikram', 'Harpreet', 'Rohan')
$tiers   = @('Gold', 'Silver', 'Bronze', 'Gold', 'Silver', 'Bronze', 'Silver', 'Gold')
$points  = @(4200, 1800, 350, 5100, 2200, 120, 1500, 3900)
$daysAgo = @(20, 45, 90, 150, 200, 260, 400, 30)
$pNames  = @('Oslo 3-Seater Sofa', 'Teak Dining Table', 'Queen Bed Frame', 'FrostFree Refrigerator 340L', 'FrontLoad Washer 7kg', 'AeroFry Air Fryer')
$pCats   = @('Furniture', 'Furniture', 'Furniture', 'Large Appliance', 'Large Appliance', 'Small Appliance')

# Accounts, Contacts, Orders, Loyalty Members (one per household)
$accs = @(); $cons = @(); $ords = @(); $mems = @()
for ($i = 0; $i -lt 8; $i++) {
    $n = $i + 1
    $accs += [ordered]@{ attributes = (Ref 'Account' "Acc$n"); Name = "$($fam[$i]) Household"; Description = $TAG }
    $cons += [ordered]@{ attributes = (Ref 'Contact' "Con$n"); FirstName = $first[$i]; LastName = $fam[$i]; AccountId = "@Acc$n";
                         Email = "$($first[$i].ToLower()).$($fam[$i].ToLower())@example.com"; Description = $TAG }
    $ords += [ordered]@{ attributes = (Ref 'Order' "Ord$n"); AccountId = "@Acc$n"; EffectiveDate = (D $today.AddDays(-$daysAgo[$i]));
                         Status = 'Draft'; Description = $TAG }
    $mems += [ordered]@{ attributes = (Ref 'Loyalty_Member__c' "Mem$n"); Contact__c = "@Con$n"; Tier__c = $tiers[$i];
                         Points_Balance__c = $points[$i]; Member_Since__c = (D $today.AddDays(-365 * (($i % 3) + 1))); Active__c = ($i -ne 5) }
}

# Products
$prods = @()
for ($p = 0; $p -lt 6; $p++) {
    $prods += [ordered]@{ attributes = (Ref 'Product2' "Prod$($p + 1)"); Name = $pNames[$p]; ProductCode = "NH-P0$($p + 1)"; IsActive = $true; Description = $TAG }
}

# Warranties - end date follows NovaHome policy (furniture 2y, large 3y, small 1y, Gold +1y)
$wAcc  = @(0, 0, 1, 2, 3, 3, 4, 5, 6, 7)
$wProd = @(0, 3, 1, 5, 2, 4, 3, 5, 5, 0)
$wars = @()
for ($k = 0; $k -lt 10; $k++) {
    $a = $wAcc[$k]; $p = $wProd[$k]
    $years = if ($pCats[$p] -eq 'Furniture') { 2 } elseif ($pCats[$p] -eq 'Large Appliance') { 3 } else { 1 }
    if ($tiers[$a] -eq 'Gold') { $years += 1 }
    $start = $today.AddDays(-$daysAgo[$a])
    $end = $start.AddYears($years).AddDays(-1)
    $status = if ($end -lt $today) { 'Expired' } else { 'Active' }
    if ($k -eq 4) { $status = 'Claimed' }
    $wars += [ordered]@{ attributes = (Ref 'Warranty__c' "War$($k + 1)"); Account__c = "@Acc$($a + 1)"; Contact__c = "@Con$($a + 1)";
                         Order__c = "@Ord$($a + 1)"; Product__c = "@Prod$($p + 1)"; Product_Category__c = $pCats[$p];
                         Serial_Number__c = "NH-SN-$(1001 + $k)"; Start_Date__c = (D $start); End_Date__c = (D $end); Status__c = $status }
}

# Shipments (one per order)
$shipStatus = @('In Transit', 'Delivered', 'Delivered', 'Delivered', 'Delivered', 'Returned', 'Delivered', 'Shipped')
$carriers   = @('Delhivery', 'Blue Dart', 'DTDC', 'NovaHome Fleet')
$ships = @()
for ($i = 0; $i -lt 8; $i++) {
    $shipped = $today.AddDays(-$daysAgo[$i] + 1)
    $s = [ordered]@{ attributes = (Ref 'Shipment__c' "Shp$($i + 1)"); Order__c = "@Ord$($i + 1)"; Carrier__c = $carriers[$i % 4];
                     Tracking_Number__c = "TRK$(500100 + $i)"; Status__c = $shipStatus[$i]; Shipped_Date__c = (D $shipped);
                     Expected_Delivery__c = (D $shipped.AddDays(5)) }
    if ($shipStatus[$i] -eq 'Delivered') { $s.Delivered_Date__c = (D $shipped.AddDays(4)) }
    $ships += $s
}

Save 'Account.json' $accs
Save 'Contact.json' $cons
Save 'Product2.json' $prods
Save 'Order.json' $ords
Save 'Loyalty_Member__c.json' $mems
Save 'Warranty__c.json' $wars
Save 'Shipment__c.json' $ships

# Plan: the order to load, and which files save / use the @references
$plan = @(
    [ordered]@{ sobject = 'Account';           saveRefs = $true;  resolveRefs = $false; files = @('Account.json') },
    [ordered]@{ sobject = 'Contact';           saveRefs = $true;  resolveRefs = $true;  files = @('Contact.json') },
    [ordered]@{ sobject = 'Product2';          saveRefs = $true;  resolveRefs = $false; files = @('Product2.json') },
    [ordered]@{ sobject = 'Order';             saveRefs = $true;  resolveRefs = $true;  files = @('Order.json') },
    [ordered]@{ sobject = 'Loyalty_Member__c'; saveRefs = $false; resolveRefs = $true;  files = @('Loyalty_Member__c.json') },
    [ordered]@{ sobject = 'Warranty__c';       saveRefs = $false; resolveRefs = $true;  files = @('Warranty__c.json') },
    [ordered]@{ sobject = 'Shipment__c';       saveRefs = $false; resolveRefs = $true;  files = @('Shipment__c.json') }
)
[System.IO.File]::WriteAllText((Join-Path $dir 'novahome-plan.json'), (ConvertTo-Json -InputObject $plan -Depth 4))
Write-Host "created novahome-plan.json"
Write-Host "Done: Day 3 data files written to data\day03"