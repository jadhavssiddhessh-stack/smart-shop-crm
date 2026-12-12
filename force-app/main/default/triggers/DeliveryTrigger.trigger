trigger DeliveryTrigger on Delivery1__c (after update) {

    List<OrderSmartShop_1__c> ordersToUpdate =
        new List<OrderSmartShop_1__c>();

    Set<Id> orderIds = new Set<Id>();

    for (Delivery1__c delivery : Trigger.new) {

        Delivery1__c oldDelivery =
            Trigger.oldMap.get(delivery.Id);

        if (delivery.Delivery_Status__c == 'Delivered' &&
            oldDelivery.Delivery_Status__c != 'Delivered' &&
            delivery.OrderSmartShop_1__c != null) {

            orderIds.add(delivery.OrderSmartShop_1__c);
        }
    }

    if (!orderIds.isEmpty()) {

        for (Id orderId : orderIds) {

            OrderSmartShop_1__c ord =
                new OrderSmartShop_1__c(
                    Id = orderId,
                    Payment_Status__c = 'Paid'
                );

            ordersToUpdate.add(ord);
        }

        update ordersToUpdate;

        List<Payment1__c> paymentsToUpdate =
            new List<Payment1__c>();

        for (Payment1__c payment : [
            SELECT Id, Payment_Status__c
            FROM Payment1__c
            WHERE OrderSmartShop_1__c IN :orderIds
        ]) {

            if (payment.Payment_Status__c != 'Paid') {
                payment.Payment_Status__c = 'Paid';
                paymentsToUpdate.add(payment);
            }
        }

        if (!paymentsToUpdate.isEmpty()) {
            update paymentsToUpdate;
        }
    }
}