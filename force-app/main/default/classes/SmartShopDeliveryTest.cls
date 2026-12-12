@IsTest
private class SmartShopDeliveryTest {

    @IsTest
    static void testDeliveryMarksOrderAndPaymentPaid() {

        Customer_Smartshop_1__c customer =
            new Customer_Smartshop_1__c(
                Email__c = 'testcustomer@example.com'
            );
        insert customer;

        OrderSmartShop_1__c ord = new OrderSmartShop_1__c(
            Customer_Smartshop_1__c = customer.Id,
            Order_Name__c = 'Test Order',
            Order_Status__c = 'Pending',
            Payment_Status__c = 'Pending',
            Order_Date__c = Date.today(),
            Total_Amount__c = 2500
        );
        insert ord;

        Test.startTest();

        // Update to Confirmed to fire OrderTrigger
        ord.Order_Status__c = 'Confirmed';
        update ord;

        Delivery1__c delivery = [
            SELECT Id, Delivery_Status__c
            FROM Delivery1__c
            WHERE OrderSmartShop_1__c = :ord.Id
            LIMIT 1
        ];

        Payment1__c payment = [
            SELECT Id, Payment_Status__c
            FROM Payment1__c
            WHERE OrderSmartShop_1__c = :ord.Id
            LIMIT 1
        ];

        // Mark delivery as Delivered
        delivery.Delivery_Status__c = 'Delivered';
        update delivery;

        Test.stopTest();

        OrderSmartShop_1__c updatedOrder = [
            SELECT Payment_Status__c
            FROM OrderSmartShop_1__c
            WHERE Id = :ord.Id
        ];

        Payment1__c updatedPayment = [
            SELECT Payment_Status__c
            FROM Payment1__c
            WHERE Id = :payment.Id
        ];

        System.assertEquals(
            'Paid',
            updatedOrder.Payment_Status__c,
            'Order Payment Status should be Paid'
        );

        System.assertEquals(
            'Paid',
            updatedPayment.Payment_Status__c,
            'Payment Status should be Paid'
        );
    }
}