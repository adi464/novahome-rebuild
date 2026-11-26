# Creates all Warranty__c field, validation rule and list view files.
$ErrorActionPreference = 'Stop'
$root = Join-Path (Get-Location) 'force-app\main\default\objects\Warranty__c'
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
function Lookup($name, $label, $ref) {
Field $name @"
    <label>$label</label>
    <type>Lookup</type>
    <referenceTo>$ref</referenceTo>
    <relationshipName>Warranties</relationshipName>
    <relationshipLabel>Warranties</relationshipLabel>
    <deleteConstraint>SetNull</deleteConstraint>
"@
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

# ---- Fields ----
Field 'Account__c' @'
    <label>Account</label>
    <type>MasterDetail</type>
    <referenceTo>Account</referenceTo>
    <relationshipName>Warranties</relationshipName>
    <relationshipLabel>Warranties</relationshipLabel>
    <relationshipOrder>0</relationshipOrder>
    <reparentableMasterDetail>false</reparentableMasterDetail>
    <writeRequiresMasterRead>false</writeRequiresMasterRead>
'@
Lookup 'Contact__c' 'Contact' 'Contact'
Lookup 'Order__c'   'Order'   'Order'
Lookup 'Product__c' 'Product' 'Product2'
Field 'Serial_Number__c' @'
    <label>Serial Number</label>
    <type>Text</type>
    <length>50</length>
    <unique>true</unique>
    <caseSensitive>false</caseSensitive>
    <externalId>true</externalId>
'@
DateField 'Start_Date__c' 'Start Date'
DateField 'End_Date__c'   'End Date'
Pick 'Product_Category__c' 'Product Category' @('Furniture', 'Large Appliance', 'Small Appliance') ''
Pick 'Status__c' 'Status' @('Active', 'Expired', 'Claimed') 'Active'
Field 'Days_Remaining__c' @'
    <label>Days Remaining</label>
    <type>Number</type>
    <formula>End_Date__c - TODAY()</formula>
    <formulaTreatBlanksAs>BlankAsZero</formulaTreatBlanksAs>
    <precision>18</precision>
    <scale>0</scale>
'@

# ---- Validation rule ----
Save 'validationRules\End_After_Start.validationRule-meta.xml' @"
<ValidationRule $ns>
    <fullName>End_After_Start</fullName>
    <active>true</active>
    <errorConditionFormula>AND(NOT(ISBLANK(Start_Date__c)), NOT(ISBLANK(End_Date__c)), End_Date__c &lt; Start_Date__c)</errorConditionFormula>
    <errorDisplayField>End_Date__c</errorDisplayField>
    <errorMessage>End Date must be on or after Start Date.</errorMessage>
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

Write-Host "Done: Warranty files created."