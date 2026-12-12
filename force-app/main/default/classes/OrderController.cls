public with sharing class OrderController {

    public class CartLine {
        @AuraEnabled public Id productId;
        @AuraEnabled public Integer quantity;
    }

    @AuraEnabled
    public static Id placeOrder(Id customerId, String linesJson) {
        List<CartLine> lines = (List<CartLine>) JSON.deserialize(linesJson, List<CartLine>.class);
        return createOrder(customerId, lines);
    }

    public static Id createOrder(Id customerId, List<CartLine> lines) {
        if (customerId == null) {
            throw new AuraHandledException('Customer nivda.');
        }
        if (lines == null || lines.isEmpty()) {
            throw new AuraHandledException('Cart rikama ahe.');
        }

        Map<Id, Integer> qtyByProduct = new Map<Id, Integer>();
        for (CartLine l : lines) {
            if (l.productId == null || l.quantity == null || l.quantity <= 0) {
                throw new AuraHandledException('Invalid cart item.');
            }
            Integer existing = qtyByProduct.containsKey(l.productId) ? qtyByProduct.get(l.productId) : 0;
            qtyByProduct.put(l.productId, existing + l.quantity);
        }

        Map<Id, Product_Smartshop1__c> products = new Map<Id, Product_Smartshop1__c>([
            SELECT Id, Name, Price__c, Stock__c, Available__c
            FROM Product_Smartshop1__c
            WHERE Id IN :qtyByProduct.keySet()
            WITH USER_MODE
        ]);

        Decimal total = 0;
        for (Id pid : qtyByProduct.keySet()) {
            Product_Smartshop1__c p = products.get(pid);
            Integer qty = qtyByProduct.get(pid);
            if (p == null || p.Available__c != true) {
                throw new AuraHandledException('Product available nahi.');
            }
            Decimal stock = p.Stock__c == null ? 0 : p.Stock__c;
            if (qty > stock) {
                throw new AuraHandledException(p.Name + ': fakt ' + stock + ' stock ahe.');
            }
            total += (p.Price__c == null ? 0 : p.Price__c) * qty;
        }

        Savepoint sp = Database.setSavepoint();
        try {
            OrderSmartShop_1__c ord = new OrderSmartShop_1__c(
                Customer_Smartshop_1__c = customerId,
                Order_Date__c = Date.today(),
                Order_Name__c = 'ORD-' + Datetime.now().format('yyMMddHHmmss'),
                Order_Status__c = 'Pending',
                Payment_Status__c = 'Pending',
                Total_Amount__c = total
            );
            insert as user ord;

            List<Order_Item1__c> items = new List<Order_Item1__c>();
            for (Id pid : qtyByProduct.keySet()) {
                items.add(new Order_Item1__c(
                    OrderSmartShop_1__c = ord.Id,
                    Product_Smartshop1__c = pid,
                    Qantity__c = qtyByProduct.get(pid),
                    Unit_Price__c = products.get(pid).Price__c
                ));
            }
            insert as user items;
            return ord.Id;
        } catch (Exception e) {
            Database.rollback(sp);
            throw new AuraHandledException('Order fail zala: ' + e.getMessage());
        }
    }
}