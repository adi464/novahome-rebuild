# Creates the Loyalty_Member__c object, fields, validation rules and list view.
$ErrorActionPreference = 'Stop'
$root = Join-Path (Get-Location) 'force-app\main\default\objects\Loyalty_Member__c'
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

# ---- Object ----
Save 'Loyalty_Member__c.object-meta.xml' @"
<CustomObject $ns>
    <label>Loyalty Member</label>
    <pluralLabel>Loyalty Members</pluralLabel>
    <description>A NovaHome customer enrolled in the loyalty program.</description>
    <nameField>
        <label>Member Number</label>
        <type>AutoNumber</type>
        <displayFormat>LM-{0000}</displayFormat>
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
Field 'Contact__c' @'
    <label>Contact</label>
    <type>Lookup</type>
    <referenceTo>Contact</referenceTo>
    <relationshipName>Loyalty_Members</relationshipName>
    <relationshipLabel>Loyalty Members</relationshipLabel>
    <deleteConstraint>SetNull</deleteConstraint>
'@
Field 'Tier__c' @'
    <label>Tier</label>
    <type>Picklist</type>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <sorted>false</sorted>
            <value><fullName>Bronze</fullName><default>true</default><label>Bronze</label></value>
            <value><fullName>Silver</fullName><default>false</default><label>Silver</label></value>
            <value><fullName>Gold</fullName><default>false</default><label>Gold</label></value>
        </valueSetDefinition>
    </valueSet>
'@
Field 'Points_Balance__c' @'
    <label>Points Balance</label>
    <type>Number</type>
    <precision>18</precision>
    <scale>0</scale>
    <defaultValue>0</defaultValue>
'@
Field 'Member_Since__c' @'
    <label>Member Since</label>
    <type>Date</type>
'@
Field 'Active__c' @'
    <label>Active</label>
    <type>Checkbox</type>
    <defaultValue>true</defaultValue>
'@

# ---- Validation rules ----
Save 'validationRules\Contact_Required.validationRule-meta.xml' @"
<ValidationRule $ns>
    <fullName>Contact_Required</fullName>
    <active>true</active>
    <errorConditionFormula>ISBLANK(Contact__c)</errorConditionFormula>
    <errorDisplayField>Contact__c</errorDisplayField>
    <errorMessage>Every loyalty member must be linked to a Contact.</errorMessage>
</ValidationRule>
"@
Save 'validationRules\Points_Not_Negative.validationRule-meta.xml' @"
<ValidationRule $ns>
    <fullName>Points_Not_Negative</fullName>
    <active>true</active>
    <errorConditionFormula>Points_Balance__c &lt; 0</errorConditionFormula>
    <errorDisplayField>Points_Balance__c</errorDisplayField>
    <errorMessage>Points Balance cannot be negative.</errorMessage>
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

Write-Host "Done: Loyalty Member files created."