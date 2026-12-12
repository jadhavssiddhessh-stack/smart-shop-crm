@IsTest
private class OrderTriggerTest {

    @IsTest
    static void testOrderDeliveryAndPaymentAutomation() {

        // 1. Create a test Customer
        Customer_Smartshop_1__c customer =
            new Customer_Smartshop_1__c(
                Name = 'Test Customer',
                Email__c = 'testcustomer@example.com',
                Mobile__c = '9876543210',
                Address__c = 'Pune'
            );

        insert customer;

        // 2. Create an Order in pending status
        OrderSmartShop_1__c orderRecord =
            new OrderSmartShop_1__c(
                Customer_Smartshop_1__c = customer.Id,
                Order_Name__c = 'Test Order',
                Order_Date__c = Date.today(),
             Order_Status__c = 'Pending',
                Total_Amount__c = 2500,
                Payment_Status__c = 'Pending'
            );

        insert orderRecord;

        // 3. Change Order status to Confirmed
        Test.startTest();

        orderRecord.Order_Status__c = 'Confirmed';
        update orderRecord;

        Test.stopTest();

        // 4. Verify Delivery was created
        List<Delivery1__c> deliveries = [
            SELECT Id, OrderSmartShop_1__c, Delivery_Status__c
            FROM Delivery1__c
            WHERE OrderSmartShop_1__c = :orderRecord.Id
        ];

        System.assertEquals(
            1, deliveries.size(),
            'One Delivery record should be created.'
        );

        System.assertEquals(
            'Pending', deliveries[0].Delivery_Status__c,
            'Delivery status should be Pending.'
        );

        // 5. Verify Payment was created
        List<Payment1__c> payments = [
            SELECT Id, OrderSmartShop_1__c, Amount__c,
                   Payment_Method__c, Payment_Status__c
            FROM Payment1__c
            WHERE OrderSmartShop_1__c = :orderRecord.Id
        ];

        System.assertEquals(
            1, payments.size(),
            'One Payment record should be created.'
        );

        System.assertEquals(
            2500, payments[0].Amount__c,
            'Payment amount should match the Order amount.'
        );

        System.assertEquals(
            'Pending', payments[0].Payment_Status__c,
            'Payment status should be Pending.'
        );

        // 6. Mark Delivery as Delivered
        deliveries[0].Delivery_Status__c = 'Delivered';
        update deliveries[0];

        // 7. Verify Order Payment Status becomes Paid
        OrderSmartShop_1__c updatedOrder = [
            SELECT Id, Payment_Status__c
            FROM OrderSmartShop_1__c
            WHERE Id = :orderRecord.Id
        ];

        System.assertEquals(
            'Paid', updatedOrder.Payment_Status__c,
            'Order payment status should become Paid.'
        );
    }
    
@IsTest
static void testNoDuplicateDeliveryOrPayment() {

    Customer_Smartshop_1__c customer =
        new Customer_Smartshop_1__c(
            Name = 'Duplicate Test Customer',
            Email__c = 'duplicate@example.com',
            Mobile__c = '9876543211',
            Address__c = 'Pune'
        );
    insert customer;

    OrderSmartShop_1__c orderRecord =
    new OrderSmartShop_1__c(
        Customer_Smartshop_1__c = customer.Id,
        Order_Name__c = 'Duplicate Order',
        Order_Date__c = Date.today(),
        Order_Status__c = 'Pending',
        Total_Amount__c = 1500,
        Payment_Status__c = 'Pending'
    );
insert orderRecord;

    Test.startTest();

    // First update: Pending -> Confirmed
    orderRecord.Order_Status__c = 'Confirmed';
    update orderRecord;

    // Second update: Confirmed -> Confirmed
    orderRecord = [
        SELECT Id, Order_Status__c
        FROM OrderSmartShop_1__c
        WHERE Id = :orderRecord.Id
    ];
    update orderRecord;

    Test.stopTest();

    List<Delivery1__c> deliveries = [
        SELECT Id
        FROM Delivery1__c
        WHERE OrderSmartShop_1__c = :orderRecord.Id
    ];

    List<Payment1__c> payments = [
        SELECT Id
        FROM Payment1__c
        WHERE OrderSmartShop_1__c = :orderRecord.Id
    ];

    System.assertEquals(
        1, deliveries.size(),
        'Only one Delivery should exist.'
    );

    System.assertEquals(
        1, payments.size(),
        'Only one Payment should exist.'
    );
    Payment1__c updatedPayment = [
    SELECT Id, Payment_Status__c
    FROM Payment1__c
    WHERE OrderSmartShop_1__c = :orderRecord.Id
    LIMIT 1
];

System.assertEquals(
    'Pending',
    updatedPayment.Payment_Status__c,
    'Payment should remain Pending until delivery is completed.'
);
}

@IsTest
static void testBulkOrderConfirmation() {

    // 1. Create one test customer
    Customer_Smartshop_1__c customer =
        new Customer_Smartshop_1__c(
            Name = 'Bulk Test Customer',
            Email__c = 'bulkcustomer@example.com',
            Mobile__c = '9876543212',
            Address__c = 'Pune'
        );

    insert customer;

    // 2. Create 200 Pending Orders
    List<OrderSmartShop_1__c> orders =
        new List<OrderSmartShop_1__c>();

    for (Integer i = 0; i < 200; i++) {
        orders.add(
            new OrderSmartShop_1__c(
                Customer_Smartshop_1__c = customer.Id,
                Order_Name__c = 'Bulk Order ' + i,
                Order_Date__c = Date.today(),
                Order_Status__c = 'Pending',
                Total_Amount__c = 1000,
                Payment_Status__c = 'Pending'
            )
        );
    }

    insert orders;

    // 3. Confirm all 200 Orders together
    Test.startTest();

    for (OrderSmartShop_1__c orderRecord : orders) {
        orderRecord.Order_Status__c = 'Confirmed';
    }

    update orders;

    Test.stopTest();

    // 4. Verify 200 Deliveries were created
    List<Delivery1__c> deliveries = [
        SELECT Id
        FROM Delivery1__c
        WHERE OrderSmartShop_1__c IN :orders
    ];

    System.assertEquals(
        200,
        deliveries.size(),
        'A Delivery should be created for every Order.'
    );

    // 5. Verify 200 Payments were created
    List<Payment1__c> payments = [
        SELECT Id
        FROM Payment1__c
        WHERE OrderSmartShop_1__c IN :orders
    ];

    System.assertEquals(
        200,
        payments.size(),
        'A Payment should be created for every Order.'
    );
}

    @IsTest
    static void testConfirmedToShippedDoesNotCreateDuplicates() {

        Customer_Smartshop_1__c customer =
            new Customer_Smartshop_1__c(
                Name = 'Status Test Customer',
                Email__c = 'statustest@example.com',
                Mobile__c = '9876543212',
                Address__c = 'Pune'
            );
        insert customer;

        OrderSmartShop_1__c orderRecord =
            new OrderSmartShop_1__c(
                Customer_Smartshop_1__c = customer.Id,
                Order_Name__c = 'Status Test Order',
                Order_Date__c = Date.today(),
                Order_Status__c = 'Pending',
                Total_Amount__c = 2000,
                Payment_Status__c = 'Pending'
            );
        insert orderRecord;

        orderRecord.Order_Status__c = 'Confirmed';
        update orderRecord;

        orderRecord.Order_Status__c = 'Shipped';
        update orderRecord;

        List<Delivery1__c> deliveries = [
            SELECT Id
            FROM Delivery1__c
            WHERE OrderSmartShop_1__c = :orderRecord.Id
        ];

        List<Payment1__c> payments = [
            SELECT Id
            FROM Payment1__c
            WHERE OrderSmartShop_1__c = :orderRecord.Id
        ];

        System.assertEquals(1, deliveries.size(),
            'Shipped should not create duplicate Delivery.');

        System.assertEquals(1, payments.size(),
            'Shipped should not create duplicate Payment.');
    }
}

