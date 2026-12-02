@IsTest
private class WarrantyEligibilityServiceTest {

    @TestSetup
    static void makeData() {
        Account acc = new Account(Name = 'Test Household');
        insert acc;
        Contact owner = new Contact(LastName = 'Owner', AccountId = acc.Id, Email = 'owner@test.com');
        Contact spouse = new Contact(LastName = 'Spouse', AccountId = acc.Id, Email = 'spouse@test.com');
        insert new List<Contact>{ owner, spouse };

        Date today = Date.today();
        insert new List<Warranty__c>{
            new Warranty__c(Account__c = acc.Id, Contact__c = owner.Id, Serial_Number__c = 'TEST-ACTIVE',
                Product_Category__c = 'Furniture', Status__c = 'Active',
                Start_Date__c = today.addYears(-1), End_Date__c = today.addYears(1)),
            new Warranty__c(Account__c = acc.Id, Contact__c = owner.Id, Serial_Number__c = 'TEST-EXPIRED',
                Product_Category__c = 'Small Appliance', Status__c = 'Expired',
                Start_Date__c = today.addYears(-2), End_Date__c = today.addDays(-10)),
            new Warranty__c(Account__c = acc.Id, Contact__c = owner.Id, Serial_Number__c = 'TEST-CLAIMED',
                Product_Category__c = 'Large Appliance', Status__c = 'Claimed',
                Start_Date__c = today.addYears(-1), End_Date__c = today.addYears(2))
        };
    }

    private static WarrantyEligibilityService.Result run(String serial, String email) {
        WarrantyEligibilityService.Request req = new WarrantyEligibilityService.Request();
        req.serialNumber = serial;
        req.customerEmail = email;
        return WarrantyEligibilityService.checkEligibility(
            new List<WarrantyEligibilityService.Request>{ req })[0];
    }

    @IsTest
    static void activeWarrantyIsEligible() {
        Test.startTest();
        WarrantyEligibilityService.Result r = run('TEST-ACTIVE', 'owner@test.com');
        Test.stopTest();
        Assert.isTrue(r.found, 'Warranty should be found');
        Assert.isTrue(r.eligible, 'Active warranty should be eligible');
        Assert.areEqual('Furniture', r.productCategory);
        Assert.isTrue(r.daysRemaining > 0, 'Days remaining should be positive');
    }

    @IsTest
    static void emailAndSerialAreCaseInsensitiveAndTrimmed() {
        WarrantyEligibilityService.Result r = run('  test-active ', ' OWNER@Test.com ');
        Assert.isTrue(r.eligible, 'Case and spaces should not matter');
    }

    @IsTest
    static void otherContactOnSameAccountIsAllowed() {
        WarrantyEligibilityService.Result r = run('TEST-ACTIVE', 'spouse@test.com');
        Assert.isTrue(r.found, 'A contact on the same account may check the warranty');
    }

    @IsTest
    static void expiredWarrantyIsNotEligible() {
        WarrantyEligibilityService.Result r = run('TEST-EXPIRED', 'owner@test.com');
        Assert.isTrue(r.found);
        Assert.isFalse(r.eligible, 'Expired warranty should not be eligible');
        Assert.isTrue(r.message.contains('ended'));
    }

    @IsTest
    static void claimedWarrantyIsNotEligible() {
        WarrantyEligibilityService.Result r = run('TEST-CLAIMED', 'owner@test.com');
        Assert.isTrue(r.found);
        Assert.isFalse(r.eligible, 'Claimed warranty should not be eligible');
        Assert.isTrue(r.message.contains('claim'));
    }

    @IsTest
    static void wrongEmailRevealsNothing() {
        WarrantyEligibilityService.Result r = run('TEST-ACTIVE', 'stranger@test.com');
        Assert.isFalse(r.found, 'Wrong email must not find the warranty');
        Assert.isNull(r.status, 'No details should be returned');
        Assert.isNull(r.endDate, 'No details should be returned');
    }

    @IsTest
    static void unknownSerialIsNotFound() {
        WarrantyEligibilityService.Result r = run('DOES-NOT-EXIST', 'owner@test.com');
        Assert.isFalse(r.found);
        Assert.isFalse(r.eligible);
    }

    @IsTest
    static void missingInputAsksForBoth() {
        WarrantyEligibilityService.Result r = run('', null);
        Assert.isFalse(r.found);
        Assert.isTrue(r.message.contains('serial number'));
    }

    @IsTest
    static void handlesManyRequestsInOneCall() {
        List<WarrantyEligibilityService.Request> reqs = new List<WarrantyEligibilityService.Request>();
        for (Integer i = 0; i < 200; i++) {
            WarrantyEligibilityService.Request req = new WarrantyEligibilityService.Request();
            req.serialNumber = 'TEST-ACTIVE';
            req.customerEmail = 'owner@test.com';
            reqs.add(req);
        }
        List<WarrantyEligibilityService.Result> results = WarrantyEligibilityService.checkEligibility(reqs);
        Assert.areEqual(200, results.size(), 'One result per request');
    }
}
