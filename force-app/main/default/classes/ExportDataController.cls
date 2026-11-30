public with sharing class ExportDataController {
    
    @AuraEnabled(cacheable=true)
    public static List<CAC_003_Stock__c> getAccountDataToExport(){
        List<CAC_003_Stock__c> lstContacts = [SELECT Id, Name, CAC_136_Numero_de_chassis__c, CAC_024_Marque__c, CAC_118_Modele__c
FROM CAC_003_Stock__c];
        return lstContacts;
    }
}