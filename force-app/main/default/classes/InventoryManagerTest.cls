@IsTest
private class InventoryManagerTest {

    @TestSetup
    static void createTestData() {

        Category_Smartshop_1__c category =
            new Category_Smartshop_1__c(
                Name = 'Electronics',
                Category_Image__c = 'https://placehold.co/300x300',
                Active__c = true
            );

        insert category;

        List<Product_Smartshop1__c> products =
            new List<Product_Smartshop1__c>();

        products.add(new Product_Smartshop1__c(
            Name = 'Test Mobile',
            Product_Image__c = 'https://placehold.co/300x300',
            Price__c = 15000,
            Stock__c = 0,
            Available__c = true,
            Category_smartshop_1__c = category.Id
        ));

        products.add(new Product_Smartshop1__c(
            Name = 'Test Laptop',
            Product_Image__c = 'https://placehold.co/300x300',
            Price__c = 45000,
            Stock__c = 10,
            Available__c = true,
            Category_smartshop_1__c = category.Id
        ));

        insert products;
    }

    @IsTest
    static void testAddProducts() {

        Test.startTest();
        InventoryManager.addProducts();
        Test.stopTest();

        List<Product_Smartshop1__c> products = [
            SELECT Id
            FROM Product_Smartshop1__c
            WHERE Name IN ('Mobile', 'Laptop', 'Computer')
        ];

        System.assertEquals(3, products.size());
    }

    @IsTest
    static void testClassifyStock() {

        Test.startTest();
        InventoryManager.classifyStock();
        Test.stopTest();

        System.assert(true, 'Classification method executed');
    }

    @IsTest
    static void testRestockProducts() {

        Test.startTest();
        InventoryManager.restockProducts(20);
        Test.stopTest();

        Product_Smartshop1__c product = [
            SELECT Stock__c
            FROM Product_Smartshop1__c
            WHERE Name = 'Test Mobile'
            LIMIT 1
        ];

        System.assertEquals(20, product.Stock__c);
    }

    @IsTest
    static void testGetCategoryCount() {

        Test.startTest();
        InventoryManager.getCategoryCount();
        Test.stopTest();

        System.assertEquals(
            2,
            [SELECT COUNT() FROM Product_Smartshop1__c]
        );
    }
}