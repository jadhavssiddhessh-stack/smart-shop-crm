trigger OrderStockTrigger on OrderSmartShop_1__c (before update) {
    OrderStockService.deductStock(Trigger.new, Trigger.oldMap);
}