// Create a complete test order for browser verification
// This creates: Customer -> Order -> Order Items -> Ready for payment

// Get or create test customer
List<Account> existingCustomers = [
    SELECT Id, Name 
    FROM Account 
    WHERE Name = 'Browser Test Customer' 
    LIMIT 1
];

Account testCustomer;
if (existingCustomers.isEmpty()) {
    testCustomer = new Account(
        Name = 'Browser Test Customer',
        Phone = '555-0100',
        BillingCity = 'San Francisco',
        BillingState = 'CA',
        BillingPostalCode = '94105'
    );
    insert testCustomer;
    System.debug('Created customer: ' + testCustomer.Name);
} else {
    testCustomer = existingCustomers[0];
    System.debug('Using existing customer: ' + testCustomer.Name);
}

// Get products
List<Product2> products = [
    SELECT Id, Name, ProductCode 
    FROM Product2 
    WHERE IsActive = true 
    LIMIT 3
];

if (products.isEmpty()) {
    System.debug('ERROR: No products found. Please initialize sample products first.');
} else {
    System.debug('Found ' + products.size() + ' products');
    
    // Get standard pricebook
    Id pricebookId = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;
    
    // Create order in Draft status
    Order testOrder = new Order(
        AccountId = testCustomer.Id,
        EffectiveDate = Date.today(),
        Status = 'Draft',
        Pricebook2Id = pricebookId
    );
    insert testOrder;
    System.debug('Created order: ' + testOrder.Id);
    System.debug('Order Number: ' + testOrder.OrderNumber);
    System.debug('Order Status: ' + testOrder.Status);
    
    // Create order items
    List<OrderItem> orderItems = new List<OrderItem>();
    List<PricebookEntry> pricebookEntries = [
        SELECT Id, Product2Id, UnitPrice 
        FROM PricebookEntry 
        WHERE Product2Id IN :products 
          AND Pricebook2Id = :pricebookId 
          AND IsActive = true 
        LIMIT 3
    ];
    
    Decimal totalAmount = 0;
    for (PricebookEntry pbe : pricebookEntries) {
        OrderItem item = new OrderItem(
            OrderId = testOrder.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 2,
            UnitPrice = pbe.UnitPrice
        );
        orderItems.add(item);
        totalAmount += (pbe.UnitPrice * 2);
    }
    
    if (!orderItems.isEmpty()) {
        insert orderItems;
        System.debug('Created ' + orderItems.size() + ' order items');
        System.debug('Order Subtotal: $' + totalAmount);
        System.debug('Tax (10%): $' + (totalAmount * 0.10));
        System.debug('Final Total: $' + (totalAmount * 1.10));
        System.debug('');
        System.debug('✅ Test Order Ready for Browser Testing:');
        System.debug('   Customer: ' + testCustomer.Name + ' (ID: ' + testCustomer.Id + ')');
        System.debug('   Order ID: ' + testOrder.Id);
        System.debug('   Order Number: ' + testOrder.OrderNumber);
        System.debug('   Status: ' + testOrder.Status);
        System.debug('   Items: ' + orderItems.size());
        System.debug('   Total: $' + (totalAmount * 1.10));
        System.debug('');
        System.debug('You can now test the order details and payment flow in the browser.');
    } else {
        System.debug('ERROR: No pricebook entries found. Please ensure products are in standard pricebook.');
    }
}

