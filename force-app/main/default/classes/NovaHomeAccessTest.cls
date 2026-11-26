@IsTest
private class NovaHomeAccessTest {

    // Creates a temporary user with the lowest-access profile (exists only during the test)
    private static User makeRestrictedUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Minimum Access - Salesforce' LIMIT 1];
        String uname = 'nh' + Datetime.now().getTime() + '@novahome.test';
        User u = new User(Alias = 'nhtest', Email = uname, Username = uname, LastName = 'Restricted',
            ProfileId = p.Id, EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', TimeZoneSidKey = 'Asia/Kolkata');
        insert u;
        return u;
    }

    @IsTest
    static void withoutPermissionSet_seesNothing() {
        User u = makeRestrictedUser();
        System.runAs(u) {
            Assert.isFalse(Schema.sObjectType.Warranty__c.isAccessible(), 'Must NOT see Warranty');
            Assert.isFalse(Schema.sObjectType.Shipment__c.isAccessible(), 'Must NOT see Shipment');
            Assert.isFalse(Schema.sObjectType.Loyalty_Member__c.isAccessible(), 'Must NOT see Loyalty Member');
        }
    }

    @IsTest
    static void withAgentAccess_canReadButNotChange() {
        User u = makeRestrictedUser();
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'NovaHome_Agent_Access' LIMIT 1];
        insert new PermissionSetAssignment(AssigneeId = u.Id, PermissionSetId = ps.Id);

        System.runAs(u) {
            // Can read
            Assert.isTrue(Schema.sObjectType.Warranty__c.isAccessible(), 'Should read Warranty');
            Assert.isTrue(Schema.sObjectType.Warranty__c.fields.Serial_Number__c.isAccessible(), 'Should read Serial Number');
            Assert.isTrue(Schema.sObjectType.Shipment__c.isAccessible(), 'Should read Shipment');
            Assert.isTrue(Schema.sObjectType.Loyalty_Member__c.isAccessible(), 'Should read Loyalty Member');

            // Cannot change anything
            Assert.isFalse(Schema.sObjectType.Warranty__c.isCreateable(), 'Must NOT create Warranty');
            Assert.isFalse(Schema.sObjectType.Warranty__c.isUpdateable(), 'Must NOT edit Warranty');
            Assert.isFalse(Schema.sObjectType.Warranty__c.isDeletable(), 'Must NOT delete Warranty');
            Assert.isFalse(Schema.sObjectType.Shipment__c.isUpdateable(), 'Must NOT edit Shipment');
            Assert.isFalse(Schema.sObjectType.Loyalty_Member__c.isUpdateable(), 'Must NOT edit Loyalty Member');
        }
    }
}