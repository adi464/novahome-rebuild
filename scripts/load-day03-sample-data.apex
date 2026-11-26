// Loads 56 synthetic NovaHome records for Day 3.
// Safe to run twice: if records tagged with TAG already exist, nothing is created.
String TAG = 'NovaHome sample data';
Integer existing = [SELECT COUNT() FROM Account WHERE Name IN ('Mehta Household', 'Nair Household', 'Kulkarni Household', 'Iyer Household', 'Joshi Household', 'Rao Household', 'Singh Household', 'Desai Household')];

if (existing > 0) {
    System.debug(LoggingLevel.ERROR, 'RESULT: sample data already exists (' + existing + ' accounts) - nothing created');
} else {
    List<String> fam    = new List<String>{'Mehta', 'Nair', 'Kulkarni', 'Iyer', 'Joshi', 'Rao', 'Singh', 'Desai'};
    List<String> first  = new List<String>{'Priya', 'Arjun', 'Sneha', 'Karthik', 'Anita', 'Vikram', 'Harpreet', 'Rohan'};
    List<String> tiers  = new List<String>{'Gold', 'Silver', 'Bronze', 'Gold', 'Silver', 'Bronze', 'Silver', 'Gold'};
    List<Integer> points = new List<Integer>{4200, 1800, 350, 5100, 2200, 120, 1500, 3900};
    List<Integer> daysAgo = new List<Integer>{20, 45, 90, 150, 200, 260, 400, 30};

    // 1. Accounts (households)
    List<Account> accs = new List<Account>();
    for (String f : fam) accs.add(new Account(Name = f + ' Household', Description = TAG));
    insert accs;

    // 2. Contacts
    List<Contact> cons = new List<Contact>();
    for (Integer i = 0; i < 8; i++) {
        cons.add(new Contact(FirstName = first[i], LastName = fam[i], AccountId = accs[i].Id,
            Email = first[i].toLowerCase() + '.' + fam[i].toLowerCase() + '@example.com', Description = TAG));
    }
    insert cons;

    // 3. Products
    List<String> pNames = new List<String>{'Oslo 3-Seater Sofa', 'Teak Dining Table', 'Queen Bed Frame',
        'FrostFree Refrigerator 340L', 'FrontLoad Washer 7kg', 'AeroFry Air Fryer'};
    List<String> pCats = new List<String>{'Furniture', 'Furniture', 'Furniture',
        'Large Appliance', 'Large Appliance', 'Small Appliance'};
    List<Product2> prods = new List<Product2>();
    for (Integer i = 0; i < 6; i++) {
        prods.add(new Product2(Name = pNames[i], ProductCode = 'NH-P0' + (i + 1), IsActive = true, Description = TAG));
    }
    insert prods;

    // 4. Orders (one per household)
    List<Order> ords = new List<Order>();
    for (Integer i = 0; i < 8; i++) {
        ords.add(new Order(AccountId = accs[i].Id, EffectiveDate = Date.today().addDays(-daysAgo[i]),
            Status = 'Draft', Description = TAG));
    }
    insert ords;

    // 5. Loyalty Members
    List<Loyalty_Member__c> mems = new List<Loyalty_Member__c>();
    for (Integer i = 0; i < 8; i++) {
        mems.add(new Loyalty_Member__c(Contact__c = cons[i].Id, Tier__c = tiers[i], Points_Balance__c = points[i],
            Member_Since__c = Date.today().addDays(-365 * (Math.mod(i, 3) + 1)), Active__c = (i != 5)));
    }
    insert mems;

    // 6. Warranties - end date follows NovaHome policy (Gold members get +1 year)
    List<Integer> wAcc  = new List<Integer>{0, 0, 1, 2, 3, 3, 4, 5, 6, 7};
    List<Integer> wProd = new List<Integer>{0, 3, 1, 5, 2, 4, 3, 5, 5, 0};
    List<Warranty__c> wars = new List<Warranty__c>();
    for (Integer k = 0; k < 10; k++) {
        Integer a = wAcc[k];
        Integer p = wProd[k];
        Integer years = pCats[p] == 'Furniture' ? 2 : (pCats[p] == 'Large Appliance' ? 3 : 1);
        if (tiers[a] == 'Gold') years += 1;
        Date startD = ords[a].EffectiveDate;
        Date endD = startD.addYears(years).addDays(-1);
        String status = endD < Date.today() ? 'Expired' : 'Active';
        if (k == 4) status = 'Claimed';
        wars.add(new Warranty__c(Account__c = accs[a].Id, Contact__c = cons[a].Id, Order__c = ords[a].Id,
            Product__c = prods[p].Id, Product_Category__c = pCats[p], Serial_Number__c = 'NH-SN-' + (1001 + k),
            Start_Date__c = startD, End_Date__c = endD, Status__c = status));
    }
    insert wars;

    // 7. Shipments (one per order)
    List<String> shipStatus = new List<String>{'In Transit', 'Delivered', 'Delivered', 'Delivered',
        'Delivered', 'Returned', 'Delivered', 'Shipped'};
    List<String> carriers = new List<String>{'Delhivery', 'Blue Dart', 'DTDC', 'NovaHome Fleet'};
    List<Shipment__c> ships = new List<Shipment__c>();
    for (Integer i = 0; i < 8; i++) {
        Date shipped = ords[i].EffectiveDate.addDays(1);
        ships.add(new Shipment__c(Order__c = ords[i].Id, Carrier__c = carriers[Math.mod(i, 4)],
            Tracking_Number__c = 'TRK' + (500100 + i), Status__c = shipStatus[i], Shipped_Date__c = shipped,
            Expected_Delivery__c = shipped.addDays(5),
            Delivered_Date__c = shipStatus[i] == 'Delivered' ? shipped.addDays(4) : null));
    }
    insert ships;

    Integer total = accs.size() + cons.size() + prods.size() + ords.size() + mems.size() + wars.size() + ships.size();
    System.debug(LoggingLevel.ERROR, 'RESULT: created ' + total + ' records (8 accounts, 8 contacts, 6 products, 8 orders, 8 members, 10 warranties, 8 shipments)');
}