# Creates the Shipment__c object, fields, validation rules and list view.
$ErrorActionPreference = 'Stop'
$root = Join-Path (Get-Location) 'force-app\main\default\objects\Shipment__c'
$head = '<?xml version="1.0" encoding="UTF-8"?>' + "`r`n"
$ns   = 'xmlns="http://soap.sforce.com/2006/04/metadata"'

function Save($rel, $body) {
    $path = Join-Path $root $rel
    New-Item -ItemType Directory -Force -Path (Split-Path $path) | Out-Null
    [System.IO.File]::WriteAllText($path, $head + $body)
    Write-Host "created $rel"
}
function Field($name, $inner) {
    Save "fields\$name.field-meta.xml" ("<CustomField $ns>`r`n    <fullName>$name</fullName>`r`n" + $inner + "`r`n</CustomField>`r`n")
}
function DateField($name, $label) {
Field $name @"
    <label>$label</label>
    <type>Date</type>
"@
}
function Pick($name, $label, $values, $default) {
    $v = ($values | ForEach-Object {
        $d = if ($_ -eq $default) { 'true' } else { 'false' }
        "            <value><fullName>$_</fullName><default>$d</default><label>$_</label></value>"
    }) -join "`r`n"
Field $name @"
    <label>$label</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <sorted>false</sorted>
$v
        </valueSetDefinition>
    </valueSet>
"@
}

# ---- Object ----
Save 'Shipment__c.object-meta.xml' @"
<CustomObject $ns>
    <label>Shipment</label>
    <pluralLabel>Shipments</pluralLabel>
    <description>Delivery of a NovaHome order to the customer.</description>
    <nameField>
        <label>Shipment Number</label>
        <type>AutoNumber</type>
        <displayFormat>SH-{0000}</displayFormat>
    </nameField>
    <deploymentStatus>Deployed</deploymentStatus>
    <sharingModel>ReadWrite</sharingModel>
    <externalSharingModel>Private</externalSharingModel>
    <enableReports>true</enableReports>
    <enableActivities>true</enableActivities>
    <enableHistory>true</enableHistory>
    <enableSearch>true</enableSearch>
</CustomObject>
"@

# ---- Fields ----
Field 'Order__c' @'
    <label>Order</label>
    <type>Lookup</type>
    <referenceTo>Order</referenceTo>
    <relationshipName>Shipments</relationshipName>
    <relationshipLabel>Shipments</relationshipLabel>
    <deleteConstraint>SetNull</deleteConstraint>
'@
Pick 'Carrier__c' 'Carrier' @('Delhivery', 'Blue Dart', 'DTDC', 'NovaHome Fleet') ''
Field 'Tracking_Number__c' @'
    <label>Tracking Number</label>
    <type>Text</type>
    <length>50</length>
'@
Pick 'Status__c' 'Status' @('Pending', 'Shipped', 'In Transit', 'Delivered', 'Returned') 'Pending'
DateField 'Shipped_Date__c'       'Shipped Date'
DateField 'Expected_Delivery__c'  'Expected Delivery'
DateField 'Delivered_Date__c'     'Delivered Date'

# ---- Validation rules ----
Save 'validationRules\Order_Required.validationRule-meta.xml' @"
<ValidationRule $ns>
    <fullName>Order_Required</fullName>
    <active>true</active>
    <errorConditionFormula>ISBLANK(Order__c)</errorConditionFormula>
    <errorDisplayField>Order__c</errorDisplayField>
    <errorMessage>Every shipment must be linked to an Order.</errorMessage>
</ValidationRule>
"@
Save 'validationRules\Delivered_Needs_Date.validationRule-meta.xml' @"
<ValidationRule $ns>
    <fullName>Delivered_Needs_Date</fullName>
    <active>true</active>
    <errorConditionFormula>AND(ISPICKVAL(Status__c, 'Delivered'), ISBLANK(Delivered_Date__c))</errorConditionFormula>
    <errorDisplayField>Delivered_Date__c</errorDisplayField>
    <errorMessage>Enter the Delivered Date before marking the shipment Delivered.</errorMessage>
</ValidationRule>
"@

# ---- List view ----
Save 'listViews\All.listView-meta.xml' @"
<ListView $ns>
    <fullName>All</fullName>
    <filterScope>Everything</filterScope>
    <label>All</label>
</ListView>
"@

Write-Host "Done: Shipment files created."