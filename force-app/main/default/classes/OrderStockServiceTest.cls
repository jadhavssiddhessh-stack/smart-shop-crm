@IsTest
private class OrderStockServiceTest {

    private static Id setupOrder(Decimal stock, Decimal qty) {
        Customer_Smartshop_1__c c = new Customer_Smartshop_1__c(
            Name = 'Stock Test Customer',
            Email__c = 'stock@example.com',
            Mobile__c = '9876543299',
            Address__c = 'Pune'
        );
        insert c;

        Product_Smartshop1__c p = new Product_Smartshop1__c(
            Name = 'Stock Test Mobile',
            Price__c = 1000,
            Stock__c = stock,
            Available__c = true,
            Product_Image__c = 'https://example.com/test.png'
        );
        insert p;

        OrderSmartShop_1__c o = new OrderSmartShop_1__c(
            Customer_Smartshop_1__c = c.Id,
            Order_Name__c = 'Stock Order',
            Order_Date__c = Date.today(),
            Order_Status__c = 'Pending',
            Payment_Status__c = 'Pending',
            Total_Amount__c = 1000 * qty
        );
        insert o;

        insert new Order_Item1__c(
            OrderSmartShop_1__c = o.Id,
            Product_Smartshop1__c = p.Id,
            Qantity__c = qty,
            Unit_Price__c = 1000
        );
        return o.Id;
    }

    @IsTest
    static void stockReducedOnConfirm() {
        Id oid = setupOrder(10, 3);

        update new OrderSmartShop_1__c(Id = oid, Order_Status__c = 'Confirmed');

        Product_Smartshop1__c p = [SELECT Stock__c FROM Product_Smartshop1__c LIMIT 1];
        System.assertEquals(7, p.Stock__c);
        System.assertEquals(true,
            [SELECT Stock_Deducted__c FROM OrderSmartShop_1__c WHERE Id = :oid].Stock_Deducted__c);
    }

    @IsTest
    static void noDoubleDeduction() {
        Id oid = setupOrder(10, 3);

        update new OrderSmartShop_1__c(Id = oid, Order_Status__c = 'Confirmed');
        update new OrderSmartShop_1__c(Id = oid, Order_Status__c = 'Shipped');
        update new OrderSmartShop_1__c(Id = oid, Order_Status__c = 'Confirmed');

        System.assertEquals(7, [SELECT Stock__c FROM Product_Smartshop1__c LIMIT 1].Stock__c);
    }

    @IsTest
    static void insufficientStockBlocksConfirm() {
        Id oid = setupOrder(2, 5);
        Boolean thrown = false;

        try {
            update new OrderSmartShop_1__c(Id = oid, Order_Status__c = 'Confirmed');
        } catch (DmlException e) {
            thrown = true;
            System.assert(e.getMessage().contains('stock is lower'));
        }
        System.assert(thrown, 'Expected a DmlException for insufficient stock');
        System.assertEquals(2, [SELECT Stock__c FROM Product_Smartshop1__c LIMIT 1].Stock__c);
    }
}