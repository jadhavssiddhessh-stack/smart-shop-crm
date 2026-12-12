trigger OrderTrigger on OrderSmartShop_1__c (after update) {

    List<Delivery1__c> deliveries = new List<Delivery1__c>();
    List<Payment1__c> payments = new List<Payment1__c>();

    for (OrderSmartShop_1__c ord : Trigger.new) {

        OrderSmartShop_1__c oldOrd = Trigger.oldMap.get(ord.Id);

        if (ord.Order_Status__c == 'Confirmed' &&
            oldOrd.Order_Status__c != 'Confirmed') {

            // Create Delivery
            Delivery1__c delivery = new Delivery1__c();

            delivery.OrderSmartShop_1__c = ord.Id;
            delivery.Delivery_Date__c = Date.today();
            delivery.Delivery_Status__c = 'Pending';

            deliveries.add(delivery);


            // Create Payment
            Payment1__c payment = new Payment1__c();

            payment.OrderSmartShop_1__c = ord.Id;
            payment.Amount__c = ord.Total_Amount__c;
            payment.Payment_Method__c = 'UPI';
            payment.Payment_Status__c = 'Pending';
            payment.Payment_date__c = Date.today();

            payments.add(payment);
        }
    }

    if (!deliveries.isEmpty()) {
        insert deliveries;
    }

    if (!payments.isEmpty()) {
        insert payments;
    }
}