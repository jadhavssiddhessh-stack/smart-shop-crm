@isTest
private class OrderControllerTest {

    private static Customer_Smartshop_1__c makeCustomer() {
        Customer_Smartshop_1__c c = new Customer_Smartshop_1__c(
            Name = 'Test Customer',
            Email__c = 'testcustomer@example.com',
            Mobile__c = '9876543210',
            Address__c = 'Pune'
        );
        insert c;
        return c;
    }

    private static Product_Smartshop1__c makeProduct(String n, Decimal price, Decimal stock) {
        Product_Smartshop1__c p = new Product_Smartshop1__c(
            Name = n,
            Price__c = price,
            Stock__c = stock,
            Available__c = true,
            Product_Image__c = 'https://example.com/test.png'
        );
        insert p;
        return p;
    }

    private static OrderController.CartLine line(Id pid, Integer q) {
        OrderController.CartLine l = new OrderController.CartLine();
        l.productId = pid;
        l.quantity = q;
        return l;
    }

    @isTest
    static void placeOrderSuccess() {
        Customer_Smartshop_1__c c = makeCustomer();
        Product_Smartshop1__c p1 = makeProduct('Mobile', 15000, 10);
        Product_Smartshop1__c p2 = makeProduct('Laptop', 45000, 5);

        Id orderId = OrderController.createOrder(c.Id, new List<OrderController.CartLine>{
            line(p1.Id, 2), line(p2.Id, 1)
        });

        OrderSmartShop_1__c o = [
            SELECT Total_Amount__c, Order_Status__c, Payment_Status__c
            FROM OrderSmartShop_1__c WHERE Id = :orderId
        ];
        System.assertEquals(75000, o.Total_Amount__c);
        System.assertEquals('Pending', o.Order_Status__c);
        System.assertEquals('Pending', o.Payment_Status__c);
        System.assertEquals(2, [SELECT COUNT() FROM Order_Item1__c WHERE OrderSmartShop_1__c = :orderId]);
    }

    @isTest
    static void placeOrderViaJson() {
        Customer_Smartshop_1__c c = makeCustomer();
        Product_Smartshop1__c p = makeProduct('Mobile', 15000, 10);
        String linesJson = '[{"productId":"' + p.Id + '","quantity":2}]';

        Id orderId = OrderController.placeOrder(c.Id, linesJson);

        System.assertEquals(30000,
            [SELECT Total_Amount__c FROM OrderSmartShop_1__c WHERE Id = :orderId].Total_Amount__c);
    }

    @isTest
    static void insufficientStockFails() {
        Customer_Smartshop_1__c c = makeCustomer();
        Product_Smartshop1__c p = makeProduct('Mobile', 15000, 1);
        Boolean thrown = false;
        try {
            OrderController.createOrder(c.Id, new List<OrderController.CartLine>{ line(p.Id, 5) });
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown, 'Expected an exception for insufficient stock');
        System.assertEquals(0, [SELECT COUNT() FROM OrderSmartShop_1__c]);
    }

    @isTest
    static void emptyCartFails() {
        Customer_Smartshop_1__c c = makeCustomer();
        Boolean thrown = false;
        try {
            OrderController.createOrder(c.Id, new List<OrderController.CartLine>());
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown, 'Expected an exception for empty cart');
    }

    @isTest
    static void noCustomerFails() {
        Product_Smartshop1__c p = makeProduct('Mobile', 15000, 5);
        Boolean thrown = false;
        try {
            OrderController.createOrder(null, new List<OrderController.CartLine>{ line(p.Id, 1) });
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown, 'Expected an exception when customer is missing');
    }

    @isTest
    static void bulkLinesSuccess() {
        Customer_Smartshop_1__c c = makeCustomer();
        List<Product_Smartshop1__c> prods = new List<Product_Smartshop1__c>();
        for (Integer i = 0; i < 50; i++) {
            prods.add(new Product_Smartshop1__c(
                Name = 'P' + i,
                Price__c = 100,
                Stock__c = 10,
                Available__c = true,
                Product_Image__c = 'https://example.com/test.png'
            ));
        }
        insert prods;

        List<OrderController.CartLine> lines = new List<OrderController.CartLine>();
        for (Product_Smartshop1__c p : prods) {
            lines.add(line(p.Id, 2));
        }

        Id orderId = OrderController.createOrder(c.Id, lines);
        System.assertEquals(50, [SELECT COUNT() FROM Order_Item1__c WHERE OrderSmartShop_1__c = :orderId]);
    }

    // ---------- Navin tests (coverage vadhvayla) ----------

    @isTest
    static void invalidQuantityFails() {
        Customer_Smartshop_1__c c = makeCustomer();
        Product_Smartshop1__c p = makeProduct('Mobile', 15000, 5);
        Boolean thrown = false;
        try {
            OrderController.createOrder(c.Id, new List<OrderController.CartLine>{ line(p.Id, 0) });
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown, 'Expected an exception for zero quantity');
    }

    @isTest
    static void unavailableProductFails() {
        Customer_Smartshop_1__c c = makeCustomer();
        Product_Smartshop1__c p = makeProduct('Hidden', 100, 5);
        p.Available__c = false;
        update p;
        Boolean thrown = false;
        try {
            OrderController.createOrder(c.Id, new List<OrderController.CartLine>{ line(p.Id, 1) });
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown, 'Expected an exception for unavailable product');
    }

    @isTest
    static void duplicateProductLinesAreMerged() {
        Customer_Smartshop_1__c c = makeCustomer();
        Product_Smartshop1__c p = makeProduct('Mobile', 15000, 10);

        Id orderId = OrderController.createOrder(c.Id, new List<OrderController.CartLine>{
            line(p.Id, 2), line(p.Id, 3)
        });

        System.assertEquals(75000,
            [SELECT Total_Amount__c FROM OrderSmartShop_1__c WHERE Id = :orderId].Total_Amount__c);
        System.assertEquals(1, [SELECT COUNT() FROM Order_Item1__c WHERE OrderSmartShop_1__c = :orderId]);
    }
}