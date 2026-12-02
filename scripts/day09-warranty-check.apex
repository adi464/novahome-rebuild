// Day 9: try WarrantyEligibilityService against the real sample data (read-only).
List<WarrantyEligibilityService.Request> reqs = new List<WarrantyEligibilityService.Request>();
String[][] cases = new String[][]{
    new String[]{ 'NH-SN-1001', 'priya.mehta@example.com' },    // active, right email
    new String[]{ 'NH-SN-1001', 'arjun.nair@example.com' },     // active, wrong email
    new String[]{ 'NH-SN-1009', 'harpreet.singh@example.com' }, // expired
    new String[]{ 'NH-SN-9999', 'priya.mehta@example.com' }     // unknown serial
};
for (String[] c : cases) {
    WarrantyEligibilityService.Request r = new WarrantyEligibilityService.Request();
    r.serialNumber = c[0];
    r.customerEmail = c[1];
    reqs.add(r);
}
List<WarrantyEligibilityService.Result> results = WarrantyEligibilityService.checkEligibility(reqs);
for (Integer i = 0; i < results.size(); i++) {
    WarrantyEligibilityService.Result res = results[i];
    System.debug('RESULT ' + cases[i][0] + ' / ' + cases[i][1] + ' -> found=' + res.found
        + ', eligible=' + res.eligible + ', status=' + res.status + ', end=' + res.endDate
        + ' | ' + res.message);
}
