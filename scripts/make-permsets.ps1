# Writes the two NovaHome permission sets from one list of fields.
# View All / Modify All are left off on purpose: Warranty is a detail of Account,
# so "View All Warranty" would require "View All Account". Admins already see all
# records through the System Administrator profile.
$ErrorActionPreference = 'Stop'
$dir  = Join-Path (Get-Location) 'force-app\main\default\permissionsets'
$head = '<?xml version="1.0" encoding="UTF-8"?>' + "`r`n"

# Fields to grant (required master-detail Warranty__c.Account__c is left out on purpose)
$fields = [ordered]@{
    'Loyalty_Member__c' = @('Active__c', 'Contact__c', 'Member_Since__c', 'Points_Balance__c', 'Tier__c')
    'Shipment__c'       = @('Carrier__c', 'Delivered_Date__c', 'Expected_Delivery__c', 'Order__c', 'Shipped_Date__c', 'Status__c', 'Tracking_Number__c')
    'Warranty__c'       = @('Contact__c', 'Days_Remaining__c', 'End_Date__c', 'Order__c', 'Product_Category__c', 'Product__c', 'Serial_Number__c', 'Start_Date__c', 'Status__c')
}
$readOnlyAlways = @('Warranty__c.Days_Remaining__c')   # formula: can never be edited

function Build($file, $label, $desc, $full) {
    $b = New-Object System.Text.StringBuilder
    [void]$b.Append($head + '<PermissionSet xmlns="http://soap.sforce.com/2006/04/metadata">' + "`r`n")
    [void]$b.Append("    <description>$desc</description>`r`n")

    foreach ($o in $fields.Keys) {
        foreach ($f in $fields[$o]) {
            $name = "$o.$f"
            $edit = if ($full -and ($readOnlyAlways -notcontains $name)) { 'true' } else { 'false' }
            [void]$b.Append("    <fieldPermissions>`r`n")
            [void]$b.Append("        <editable>$edit</editable>`r`n")
            [void]$b.Append("        <field>$name</field>`r`n")
            [void]$b.Append("        <readable>true</readable>`r`n")
            [void]$b.Append("    </fieldPermissions>`r`n")
        }
    }

    [void]$b.Append("    <hasActivationRequired>false</hasActivationRequired>`r`n")
    [void]$b.Append("    <label>$label</label>`r`n")

    $objects = @('Account', 'Contact', 'Order', 'Product2') + @($fields.Keys)
    foreach ($o in $objects) {
        $w = if ($full -and $fields.Contains($o)) { 'true' } else { 'false' }
        [void]$b.Append("    <objectPermissions>`r`n")
        [void]$b.Append("        <allowCreate>$w</allowCreate>`r`n")
        [void]$b.Append("        <allowDelete>$w</allowDelete>`r`n")
        [void]$b.Append("        <allowEdit>$w</allowEdit>`r`n")
        [void]$b.Append("        <allowRead>true</allowRead>`r`n")
        [void]$b.Append("        <modifyAllRecords>false</modifyAllRecords>`r`n")
        [void]$b.Append("        <object>$o</object>`r`n")
        [void]$b.Append("        <viewAllRecords>false</viewAllRecords>`r`n")
        [void]$b.Append("    </objectPermissions>`r`n")
    }

    [void]$b.Append("</PermissionSet>`r`n")
    [System.IO.File]::WriteAllText((Join-Path $dir $file), $b.ToString())
    Write-Host "created $file"
}

Build 'NovaHome_Agent_Access.permissionset-meta.xml' 'NovaHome Agent Access' 'Read-only access to NovaHome data for AI agents. No create, edit or delete.' $false
Build 'NovaHome_Admin_Access.permissionset-meta.xml' 'NovaHome Admin Access' 'Full access to NovaHome custom objects for admins who build and load data.' $true
Write-Host "Done: permission sets written."