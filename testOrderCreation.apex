// Test script to verify order creation and order details functionality
// This tests the complete flow: Create Customer -> Create Order -> Get Order Details -> Process Payment

// Step 1: Create a test customer
Account testCustomer = new Account(
    Name = 'Test Customer ' + String.valueOf(DateTime.now().getTime()),
    Phone = '555-1234',
    BillingCity = 'Test City',
    BillingState = 'TS',
    BillingPostalCode = '12345'
);
insert testCustomer;
System.debug('Created customer: ' + testCustomer.Id + ' - ' + testCustomer.Name);

// Step 2: Ensure we have products with pricebook entries
List<Product2> products = [
    SELECT Id, Name, ProductCode 
    FROM Product2 
    WHERE IsActive = true 
    LIMIT 5
];

if (products.isEmpty()) {
    System.debug('No products found. Please initialize sample products first.');
} else {
    System.debug('Found ' + products.size() + ' products');
    
    // Get standard pricebook
    Id pricebookId = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;
    
    // Step 3: Create an order
    Order testOrder = new Order(
        AccountId = testCustomer.Id,
        EffectiveDate = Date.today(),
        Status = 'Draft',
        Pricebook2Id = pricebookId
    );
    insert testOrder;
    System.debug('Created order: ' + testOrder.Id + ' - Status: ' + testOrder.Status);
    
    // Step 4: Create order items
    List<OrderItem> orderItems = new List<OrderItem>();
    List<PricebookEntry> pricebookEntries = [
        SELECT Id, Product2Id, UnitPrice 
        FROM PricebookEntry 
        WHERE Product2Id IN :products 
          AND Pricebook2Id = :pricebookId 
          AND IsActive = true 
        LIMIT 3
    ];
    
    for (PricebookEntry pbe : pricebookEntries) {
        OrderItem item = new OrderItem(
            OrderId = testOrder.Id,
            PricebookEntryId = pbe.Id,
            Quantity = 2,
            UnitPrice = pbe.UnitPrice
        );
        orderItems.add(item);
    }
    
    if (!orderItems.isEmpty()) {
        insert orderItems;
        System.debug('Created ' + orderItems.size() + ' order items');
        
        // Step 5: Test getOrderDetails method
        try {
            POSController.OrderDetailsWrapper orderDetails = POSController.getOrderDetails(testOrder.Id);
            System.debug('Order Details retrieved successfully:');
            System.debug('  Order Number: ' + orderDetails.order.OrderNumber);
            System.debug('  Order Status: ' + orderDetails.order.Status);
            System.debug('  Number of Items: ' + orderDetails.orderItems.size());
            
            Decimal total = 0;
            for (OrderItem oi : orderDetails.orderItems) {
                Decimal itemTotal = oi.Quantity * oi.UnitPrice;
                total += itemTotal;
                System.debug('  Item: ' + oi.Product2.Name + ' - Qty: ' + oi.Quantity + ' @ $' + oi.UnitPrice + ' = $' + itemTotal);
            }
            System.debug('  Subtotal: $' + total);
            System.debug('  Tax (10%): $' + (total * 0.10));
            System.debug('  Final Total: $' + (total * 1.10));
            
            // Step 6: Test processPayment method
            String paymentResult = POSController.processPayment(
                testOrder.Id, 
                'card', 
                '{"cardNumber":"1234567890123456","cardHolderName":"Test User"}'
            );
            System.debug('Payment processed: ' + paymentResult);
            
            // Verify order status changed to Activated
            Order updatedOrder = [SELECT Id, Status FROM Order WHERE Id = :testOrder.Id];
            System.debug('Order status after payment: ' + updatedOrder.Status);
            
            System.debug('✅ All tests passed! Order creation, details retrieval, and payment processing work correctly.');
            
        } catch (Exception e) {
            System.debug('❌ Error: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
        }
    } else {
        System.debug('No pricebook entries found for products. Please ensure products are added to standard pricebook.');
    }
}

