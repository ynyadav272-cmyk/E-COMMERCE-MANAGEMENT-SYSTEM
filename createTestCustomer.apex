// Create a test customer for browser testing
Account testCustomer = new Account(
    Name = 'Browser Test Customer',
    Phone = '555-0100',
    BillingCity = 'San Francisco',
    BillingState = 'CA',
    BillingPostalCode = '94105'
);
insert testCustomer;
System.debug('Created test customer: ' + testCustomer.Id + ' - ' + testCustomer.Name);
System.debug('Customer Name: ' + testCustomer.Name);

