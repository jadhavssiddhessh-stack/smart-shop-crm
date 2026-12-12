@IsTest
private class DeliveryTriggerTest {

    @IsTest
    static void testDeliveryMarkedDelivered() {

        // 1. Create Test Customer
        Customer_Smartshop_1__c customer =
            new Customer_Smartshop_1__c(
                Name = 'Delivery Test Customer',
                Email__c = 'deliverytest@example.com'
            );
        insert customer;

        // 2. Create Test Order
        OrderSmartShop_1__c orderRecord =
            new OrderSmartShop_1__c(
                Customer_Smartshop_1__c = customer.Id,
                Order_Name__c = 'Del Test Order',
                Order_Date__c = Date.today(),
                Order_Status__c = 'Pending',
                Total_Amount__c = 1000,
                Payment_Status__c = 'Pending'
            );
        insert orderRecord;

        // 3. Create Pending Payment
        Payment1__c payment =
            new Payment1__c(
                OrderSmartShop_1__c = orderRecord.Id,
                Amount__c = 1000,
                Payment_Method__c = 'UPI',
                Payment_Status__c = 'Pending'
            );
        insert payment;

        // 4. Create Pending Delivery
        Delivery1__c delivery =
            new Delivery1__c(
                OrderSmartShop_1__c = orderRecord.Id,
                Delivery_Status__c = 'Pending',
                Delivery_Date__c = Date.today(),
                City__c = 'Pune'
            );
        insert delivery;

        // 5. Update Delivery to Delivered
        Test.startTest();

        delivery.Delivery_Status__c = 'Delivered';
        update delivery;

        Test.stopTest();

        // 6. Verify Order Payment Status
        OrderSmartShop_1__c updatedOrder = [
            SELECT Payment_Status__c
            FROM OrderSmartShop_1__c
            WHERE Id = :orderRecord.Id
        ];

        System.assertEquals(
            'Paid',
            updatedOrder.Payment_Status__c,
            'Order should become Paid after Delivery.'
        );

        // 7. Verify Payment Status
        Payment1__c updatedPayment = [
            SELECT Payment_Status__c
            FROM Payment1__c
            WHERE Id = :payment.Id
        ];

        System.assertEquals(
            'Paid',
            updatedPayment.Payment_Status__c,
            'Payment should become Paid after Delivery.'
        );
    }
}
