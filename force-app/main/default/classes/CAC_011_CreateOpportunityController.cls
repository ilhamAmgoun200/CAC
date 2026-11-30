public class CAC_011_CreateOpportunityController {

    @InvocableMethod
    public static List<Opportunity> createOpportunity(List<Id> accountId) {
        
        // get information related to the account
        Account currentAccount = [ select id, RecordType.DeveloperName, CAC_035_Ville_d_immatriculation__c from Account where Id = :accountId[0] LIMIT 1 ];

        // get information about the connected user
        User connectedUser = [ select Id, CAC_006_Marque__c, CAC_007_TechMarque__c from user where Id =: Userinfo.getUserId() limit 1 ];
        Id recordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CAC_Vente_Normale').getRecordTypeId();
        Date todayDate = Date.today();

        // get connected user marque
        Integer numberOfMarques = 0;
        List<String> marqueList = new List<String>();
        if(String.isNotBlank(connectedUser.CAC_006_Marque__c)){
            marqueList = connectedUser.CAC_006_Marque__c.split(';');
            numberOfMarques = marqueList.size();
        } 

        // Assign opportunity values
        List<Opportunity> oppList = new List<Opportunity>();
        Opportunity opportunityToCreate = new Opportunity();
        opportunityToCreate.RecordTypeId = recordTypeId ;
        opportunityToCreate.CAC_005_Ville_d_immatriculation__c = currentAccount.CAC_035_Ville_d_immatriculation__c;
        opportunityToCreate.CloseDate = todayDate + 30;
        if(numberOfMarques == 1 )
            opportunityToCreate.CAC_004_Marque__c = marqueList[0] ;
        opportunityToCreate.StageName = 'Analyse';
        opportunityToCreate.AccountId = currentAccount.Id;
        opportunityToCreate.CAC_138_Marque__c = connectedUser.CAC_006_Marque__c;
        opportunityToCreate.CAC_136_Ville_immat_a_approuve__c = currentAccount.CAC_035_Ville_d_immatriculation__c;

        oppList.add(opportunityToCreate);

        return oppList;
    }

}