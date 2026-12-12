public class InventoryManager {

    // 1. Add Products
    public static void addProducts() {

        Id electronicsId = 'a0Jg5000000Wr2nEAC';

        List<Product_Smartshop1__c> productList =
            new List<Product_Smartshop1__c>();

        productList.add(new Product_Smartshop1__c(
            Name = 'Mobile',
            Product_Image__c = 'https://placehold.co/300x300',
            Price__c = 15000,
            Stock__c = 29,
            Available__c = true,
            Category_smartshop_1__c = electronicsId
        ));

        productList.add(new Product_Smartshop1__c(
            Name = 'Laptop',
            Product_Image__c = 'https://placehold.co/300x300',
            Price__c = 45000,
            Stock__c = 10,
            Available__c = true,
            Category_smartshop_1__c = electronicsId
        ));

        productList.add(new Product_Smartshop1__c(
            Name = 'Computer',
            Product_Image__c = 'https://placehold.co/300x300',
            Price__c = 35000,
            Stock__c = 50,
            Available__c = true,
            Category_smartshop_1__c = electronicsId
        ));

        insert productList;

        System.debug('Products Created: ' + productList.size());
    }

    // 2. Classify Stock
    public static void classifyStock() {

        List<Product_Smartshop1__c> productList = [
            SELECT Name, Stock__c
            FROM Product_Smartshop1__c
            WHERE Available__c = true
        ];

        for (Product_Smartshop1__c prod : productList) {

            if (prod.Stock__c == 0) {
                System.debug('OUT OF STOCK: ' + prod.Name);
            }
            else if (prod.Stock__c <= 10) {
                System.debug('LOW STOCK: ' + prod.Name);
            }
            else {
                System.debug('IN STOCK: ' + prod.Name);
            }
        }
    }

    // 3. Restock Products
    public static void restockProducts(Integer newStock) {

        List<Product_Smartshop1__c> productList = [
            SELECT Id, Name, Stock__c
            FROM Product_Smartshop1__c
            WHERE Stock__c = 0
        ];

        for (Product_Smartshop1__c prod : productList) {
            prod.Stock__c = newStock;
        }

        if (!productList.isEmpty()) {
            update productList;
        }

        System.debug('Restocked Products: ' + productList.size());
    }

    // 4. Count Products By Category
    public static void getCategoryCount() {

        List<Product_Smartshop1__c> productList = [
            SELECT Id, Category_smartshop_1__c
            FROM Product_Smartshop1__c
        ];

        Map<Id, Integer> categoryMap = new Map<Id, Integer>();

        for (Product_Smartshop1__c prod : productList) {

            if (prod.Category_smartshop_1__c != null) {

                Id categoryId = prod.Category_smartshop_1__c;

                if (categoryMap.containsKey(categoryId)) {
                    categoryMap.put(
                        categoryId,
                        categoryMap.get(categoryId) + 1
                    );
                }
                else {
                    categoryMap.put(categoryId, 1);
                }
            }
        }

        System.debug('Category Product Count: ' + categoryMap);
    }
}