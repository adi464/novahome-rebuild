/**
 * WarrantyEligibilityService
 * Agent action: checks whether a NovaHome product is still under warranty.
 * Details are shared only when the email belongs to the warranty's contact
 * or to a contact on the warranty's account (same rule as the Get Order Status flow).
 */
public with sharing class WarrantyEligibilityService {

    public class Request {
        @InvocableVariable(label='Serial Number' description='Serial number printed on the product, for example NH-SN-1001.' required=true)
        public String serialNumber;

        @InvocableVariable(label='Customer Email' description='Email address of the customer asking. Must match the contact on the warranty.' required=true)
        public String customerEmail;
    }

    public class Result {
        @InvocableVariable(label='Found' description='True when the serial number exists and the email matches the customer on the warranty.')
        public Boolean found = false;

        @InvocableVariable(label='Eligible' description='True when the warranty is Active and the end date is today or later.')
        public Boolean eligible = false;

        @InvocableVariable(label='Warranty Status' description='Active, Expired or Claimed.')
        public String status;

        @InvocableVariable(label='Product Category' description='Furniture, Large Appliance or Small Appliance.')
        public String productCategory;

        @InvocableVariable(label='End Date' description='Last day the warranty covers the product.')
        public Date endDate;

        @InvocableVariable(label='Days Remaining' description='Days left until the warranty ends. Zero or less means it has ended.')
        public Integer daysRemaining;

        @InvocableVariable(label='Message' description='Short sentence the agent can use in its reply to the customer.')
        public String message;
    }

    @InvocableMethod(
        label='Check Warranty Eligibility'
        description='Checks if a product is still under warranty using its serial number and the customer email. Returns eligibility, status, end date and days remaining. Returns no details if the email does not match the customer on the warranty.'
        category='NovaHome'
    )
    public static List<Result> checkEligibility(List<Request> requests) {
        // 1. Collect serial numbers so we run one query for all requests (bulk-safe).
        Set<String> serials = new Set<String>();
        for (Request req : requests) {
            if (req != null && String.isNotBlank(req.serialNumber)) {
                serials.add(req.serialNumber.trim());
            }
        }

        // 2. Load the warranties for those serial numbers.
        Map<String, Warranty__c> warrantyBySerial = new Map<String, Warranty__c>();
        Set<Id> accountIds = new Set<Id>();
        if (!serials.isEmpty()) {
            for (Warranty__c w : [
                SELECT Id, Serial_Number__c, Status__c, Product_Category__c, End_Date__c,
                       Account__c, Contact__r.Email
                FROM Warranty__c
                WHERE Serial_Number__c IN :serials
                WITH USER_MODE
            ]) {
                warrantyBySerial.put(w.Serial_Number__c.toLowerCase(), w);
                accountIds.add(w.Account__c);
            }
        }

        // 3. Load contact emails for those accounts (for the email check).
        Map<Id, Set<String>> emailsByAccount = new Map<Id, Set<String>>();
        if (!accountIds.isEmpty()) {
            for (Contact c : [
                SELECT AccountId, Email
                FROM Contact
                WHERE AccountId IN :accountIds AND Email != null
                WITH USER_MODE
            ]) {
                if (!emailsByAccount.containsKey(c.AccountId)) {
                    emailsByAccount.put(c.AccountId, new Set<String>());
                }
                emailsByAccount.get(c.AccountId).add(c.Email.toLowerCase());
            }
        }

        // 4. Build one result per request, in the same order.
        List<Result> results = new List<Result>();
        for (Request req : requests) {
            results.add(evaluate(req, warrantyBySerial, emailsByAccount));
        }
        return results;
    }

    private static Result evaluate(Request req, Map<String, Warranty__c> warrantyBySerial,
                                   Map<Id, Set<String>> emailsByAccount) {
        Result res = new Result();

        if (req == null || String.isBlank(req.serialNumber) || String.isBlank(req.customerEmail)) {
            res.message = 'Please provide both the product serial number and your email address.';
            return res;
        }

        Warranty__c w = warrantyBySerial.get(req.serialNumber.trim().toLowerCase());
        String email = req.customerEmail.trim().toLowerCase();

        // Same message for "not found" and "email does not match", so we never confirm
        // that someone else's serial number exists.
        if (w == null || !emailMatches(w, email, emailsByAccount)) {
            res.message = 'I could not find a warranty for that serial number and email. Please check both and try again.';
            return res;
        }

        res.found = true;
        res.status = w.Status__c;
        res.productCategory = w.Product_Category__c;
        res.endDate = w.End_Date__c;
        res.daysRemaining = (w.End_Date__c == null) ? null : Date.today().daysBetween(w.End_Date__c);
        res.eligible = (w.Status__c == 'Active' && w.End_Date__c != null && w.End_Date__c >= Date.today());

        if (res.eligible) {
            res.message = 'Your ' + w.Product_Category__c + ' is under warranty until '
                + w.End_Date__c.format() + ' (' + res.daysRemaining + ' days left).';
        } else if (w.Status__c == 'Claimed') {
            res.message = 'This warranty has already been used for a claim, so it is no longer active.';
        } else {
            res.message = 'This warranty has ended'
                + (w.End_Date__c == null ? '.' : ' on ' + w.End_Date__c.format() + '.');
        }
        return res;
    }

    private static Boolean emailMatches(Warranty__c w, String email, Map<Id, Set<String>> emailsByAccount) {
        if (w.Contact__r != null && w.Contact__r.Email != null && w.Contact__r.Email.toLowerCase() == email) {
            return true;
        }
        Set<String> accountEmails = emailsByAccount.get(w.Account__c);
        return accountEmails != null && accountEmails.contains(email);
    }
}
