public with sharing class OrderStockService {

    public static void deductStock(List<OrderSmartShop_1__c> newOrders,
                                   Map<Id, OrderSmartShop_1__c> oldMap) {

        Map<Id, OrderSmartShop_1__c> toProcess = new Map<Id, OrderSmartShop_1__c>();
        for (OrderSmartShop_1__c o : newOrders) {
            OrderSmartShop_1__c old = oldMap.get(o.Id);
            if (o.Order_Status__c == 'Confirmed'
                && old != null
                && old.Order_Status__c != 'Confirmed'
                && o.Stock_Deducted__c != true) {
                toProcess.put(o.Id, o);
            }
        }
        if (toProcess.isEmpty()) return;

        Map<Id, Decimal> qtyByProduct = new Map<Id, Decimal>();
        for (Order_Item1__c i : [
            SELECT Product_Smartshop1__c, Qantity__c
            FROM Order_Item1__c
            WHERE OrderSmartShop_1__c IN :toProcess.keySet()
        ]) {
            if (i.Product_Smartshop1__c == null || i.Qantity__c == null) continue;
            Decimal cur = qtyByProduct.containsKey(i.Product_Smartshop1__c)
                ? qtyByProduct.get(i.Product_Smartshop1__c) : 0;
            qtyByProduct.put(i.Product_Smartshop1__c, cur + i.Qantity__c);
        }

        if (!qtyByProduct.isEmpty()) {
            List<Product_Smartshop1__c> products = [
                SELECT Id, Name, Stock__c
                FROM Product_Smartshop1__c
                WHERE Id IN :qtyByProduct.keySet()
                FOR UPDATE
            ];

            for (Product_Smartshop1__c p : products) {
                Decimal need = qtyByProduct.get(p.Id);
                Decimal have = p.Stock__c == null ? 0 : p.Stock__c;
                if (need > have) {
                    for (OrderSmartShop_1__c o : toProcess.values()) {
                        o.addError(p.Name + ': stock is lower than required (need ' + need + ', available ' + have + ').');
                    }
                    return;
                }
                p.Stock__c = have - need;
            }
            update products;
        }

        for (OrderSmartShop_1__c o : toProcess.values()) {
            o.Stock_Deducted__c = true;
        }
    }
}