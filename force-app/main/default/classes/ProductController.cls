public with sharing class ProductController {

    @AuraEnabled(cacheable=true)
    public static List<ProductWrapper> getProducts() {
        List<ProductWrapper> result = new List<ProductWrapper>();

        for (Product_Smartshop1__c p : [
            SELECT Id, Name, Price__c, Stock__c, Available__c,
                   Product_Image__c,
                   Category_smartshop_1__r.Name
            FROM Product_Smartshop1__c
            WHERE Available__c = true
            WITH USER_MODE
            ORDER BY Name
            LIMIT 200
        ]) {
            ProductWrapper w = new ProductWrapper();
            w.id       = p.Id;
            w.name     = p.Name;
            w.price    = p.Price__c;
            w.stock    = p.Stock__c == null ? 0 : Integer.valueOf(p.Stock__c);
            w.image    = p.Product_Image__c;
            w.category = p.Category_smartshop_1__r != null
                         ? p.Category_smartshop_1__r.Name
                         : 'Uncategorized';
            result.add(w);
        }
        return result;
    }

    public class ProductWrapper {
        @AuraEnabled public String  id;
        @AuraEnabled public String  name;
        @AuraEnabled public Decimal price;
        @AuraEnabled public Integer stock;
        @AuraEnabled public String  image;
        @AuraEnabled public String  category;
    }
}