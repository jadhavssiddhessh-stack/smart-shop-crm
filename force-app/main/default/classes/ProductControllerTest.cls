@isTest
private class ProductControllerTest {

    @isTest
    static void testGetProducts() {
        Product_Smartshop1__c p = new Product_Smartshop1__c(
            Name = 'Test Mobile',
            Price__c = 15000,
            Stock__c = 5,
            Available__c = true,
            Product_Image__c = 'https://example.com/test.png'
        );
        insert p;

        Test.startTest();
        List<ProductController.ProductWrapper> res = ProductController.getProducts();
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assertEquals('Test Mobile', res[0].name);
        System.assertEquals(5, res[0].stock);
        System.assertEquals('Uncategorized', res[0].category);
    }

    @isTest
    static void testUnavailableExcluded() {
        insert new Product_Smartshop1__c(
            Name = 'Hidden',
            Price__c = 100,
            Stock__c = 1,
            Available__c = false,
            Product_Image__c = 'https://example.com/test.png'
        );
        System.assertEquals(0, ProductController.getProducts().size());
    }
}