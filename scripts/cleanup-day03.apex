// Removes the OLD sample records loaded on 22 Nov (not yours).
// Step 1: run with DELETE_NOW = false -> only counts.
// Step 2: change to true and run again -> deletes.
Boolean DELETE_NOW = false;
Datetime a = Datetime.newInstanceGmt(2026, 11, 26, 14, 50, 0);
Datetime b = Datetime.newInstanceGmt(2026, 11, 26, 14, 57, 0);
List<String> objs = new List<String>{
    'Shipment__c', 'Warranty__c', 'Loyalty_Member__c',
    'Order', 'Contact', 'Product2', 'Account'
};
for (String o : objs) {
    List<SObject> rows = Database.query(
        'SELECT Id FROM ' + o + ' WHERE CreatedDate >= :a AND CreatedDate <= :b');
    System.debug(LoggingLevel.ERROR, 'CHECK ' + o + ': ' + rows.size());
    if (DELETE_NOW && !rows.isEmpty()) {
        for (Database.DeleteResult r : Database.delete(rows, false)) {
            if (!r.isSuccess()) {
                System.debug(LoggingLevel.ERROR, 'FAILED ' + o + ' ' + r.getId()
                    + ': ' + r.getErrors()[0].getMessage());
            }
        }
    }
}