public with sharing class CAC_014_OpportunityService {

    // Define the invocable method to be called from Flow
    @InvocableMethod(label='Fill Apport and Duree' description='Updates Apport, Duree, and Datefindecredit for Opportunities based on certain conditions')
    public static void fillApportAndDuree(List<OpportunityWrapper> opportunityWrappers) {
        // List to store Opportunities to update
        List<Opportunity> opportunitiesToUpdate = new List<Opportunity>();

        // Get the current user's permissions and details
        User utilisateurConnecte = [SELECT Id
                                    FROM User WHERE Id = :UserInfo.getUserId()];

        // Loop through the provided opportunity wrapper list
        for (OpportunityWrapper wrapper : opportunityWrappers) {
            Opportunity currentNewOpp = wrapper.opportunity;

            if (currentNewOpp.CAC_040_Mode_de_reglement__c == Label.Credit_conventionne_CAC || 
                currentNewOpp.CAC_040_Mode_de_reglement__c == Label.Credit_bancaire_classique || 
                currentNewOpp.CAC_040_Mode_de_reglement__c == Label.Leasing || 
                currentNewOpp.CAC_040_Mode_de_reglement__c == Label.LOA) {

                if (!String.isEmpty(currentNewOpp.CAC_043_Formule_credit__c)) {
                    currentNewOpp.CAC_011_Apport__c = currentNewOpp.CAC_043_Formule_credit__c.split(' ').get(0).replace('%', '');
                    currentNewOpp.CAC_024_Duree_de_Credit__c = currentNewOpp.CAC_043_Formule_credit__c.split(' ').get(1);
                }

            } else if (currentNewOpp.CAC_040_Mode_de_reglement__c == 'Comptant') {
                currentNewOpp.CAC_011_Apport__c = null;
                currentNewOpp.CAC_024_Duree_de_Credit__c = null;
                currentNewOpp.CAC_021_Date_fin_de_credit__c = null;
                currentNewOpp.CAC_110_organisme_de_credit__c = null;
            }

            
            // Update Date_fin_de_credit if Apport and Duree are set
            if (currentNewOpp.CAC_011_Apport__c != null && 
                currentNewOpp.CAC_024_Duree_de_Credit__c != null && 
                currentNewOpp.CAC_019_Date_de_livraison_effective__c != null) {

                currentNewOpp.CAC_021_Date_fin_de_credit__c = 
                    currentNewOpp.CAC_019_Date_de_livraison_effective__c.addMonths(Integer.valueOf(currentNewOpp.CAC_024_Duree_de_Credit__c));
            }

            // Add the opportunity to the list for updating
            opportunitiesToUpdate.add(currentNewOpp);
        }

        // Update all the opportunities in bulk, with error handling
        if (!opportunitiesToUpdate.isEmpty()) {
            try {
                update opportunitiesToUpdate;
            } catch (DmlException e) {
                // Handle exception if any DML errors occur
                for (Opportunity opp : opportunitiesToUpdate) {
                    opp.addError('Error updating opportunity: ' + e.getMessage());
                }
            }
        }
    }

    // Define an invocable wrapper class to pass Opportunities into the Flow
    public class OpportunityWrapper {
        @InvocableVariable(required=true)
        public Opportunity opportunity;
    }
}