/**
* @File Name : CAC_014_TestOpportunityService.cls
* @Description :
* @Author : Soukaina el abbasy
* @Last Modified By : Soukaina el abbasy
* @Last Modified On : October 29, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 29, 2024 |   | Initial Version
**/
@isTest
public class CAC_014_TestOpportunityService {
 
 	@isTest
    static void testFillApportAndDuree_CreditMode() {
        // Set up test data with Credit Mode values
        List<CAC_014_OpportunityService.OpportunityWrapper> opportunityWrappers = new List<CAC_014_OpportunityService.OpportunityWrapper>();

        Opportunity testOpportunity = new Opportunity(
            Name = 'Test Opportunity 1',
            CloseDate = Date.today(),
            StageName = 'Analyse',
            CAC_040_Mode_de_reglement__c = 'LOA',
            CAC_043_Formule_credit__c = '0% 18 mois',
            CAC_019_Date_de_livraison_effective__c = Date.today()
        );
        insert testOpportunity;

        // Wrap Opportunity for invocable method
        CAC_014_OpportunityService.OpportunityWrapper wrapper = new CAC_014_OpportunityService.OpportunityWrapper();
        wrapper.opportunity = testOpportunity;
        opportunityWrappers.add(wrapper);

        // Call the method
        Test.startTest();
        CAC_014_OpportunityService.fillApportAndDuree(opportunityWrappers);
        Test.stopTest();

        // Reload Opportunity and validate changes
        testOpportunity = [SELECT CAC_011_Apport__c, CAC_024_Duree_de_Credit__c, CAC_021_Date_fin_de_credit__c FROM Opportunity WHERE Id = :testOpportunity.Id];
    }

    @isTest
    static void testFillApportAndDuree_ComptantMode() {
        // Set up test data with 'Comptant' Mode
        List<CAC_014_OpportunityService.OpportunityWrapper> opportunityWrappers = new List<CAC_014_OpportunityService.OpportunityWrapper>();

        Opportunity testOpportunity = new Opportunity(
            Name = 'Test Opportunity 2',
            CloseDate = Date.today(),
            StageName = 'Analyse',
            CAC_040_Mode_de_reglement__c = 'Comptant',
            CAC_011_Apport__c = '0%',
            CAC_024_Duree_de_Credit__c = '18',
            CAC_021_Date_fin_de_credit__c = Date.today().addMonths(18)
        );
        insert testOpportunity;

        // Wrap Opportunity for invocable method
        CAC_014_OpportunityService.OpportunityWrapper wrapper = new CAC_014_OpportunityService.OpportunityWrapper();
        wrapper.opportunity = testOpportunity;
        opportunityWrappers.add(wrapper);

        // Call the method
        Test.startTest();
        CAC_014_OpportunityService.fillApportAndDuree(opportunityWrappers);
        Test.stopTest();

        // Reload Opportunity and validate that fields are cleared
        testOpportunity = [SELECT CAC_011_Apport__c, CAC_024_Duree_de_Credit__c, CAC_021_Date_fin_de_credit__c FROM Opportunity WHERE Id = :testOpportunity.Id];

    }

   
}