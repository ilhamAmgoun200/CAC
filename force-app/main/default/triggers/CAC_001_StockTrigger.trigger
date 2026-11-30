trigger CAC_001_StockTrigger on CAC_003_Stock__c (before insert, before update, after delete) {

    new CAC_004_StockTriggerHandler().run();
}