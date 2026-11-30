@isTest
public class TEST_DevisSinistreHandler {
    
    @isTest static void GenererLigneDevis_Test(){
        User currentUser = [SELECT Id FROM User WHERE Id =:UserInfo.getUserId()];
        Id PieceRechange_RT = Schema.SObjectType.Ligne_du_dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Piece_de_rechange').getRecordTypeId();
        Id MO_RT = Schema.SObjectType.Ligne_du_dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Main_d_oeuvre').getRecordTypeId();
        
        system.runAs(currentUser){
          Id AccountRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();


           Account acc = new Account(FirstName ='Naoual', LastName='Test', Phone='00212523284640', CAC_025_Convention__c=true, RecordTypeId=AccountRT, type='Client');
           insert acc;
            
           Dossier_Sinistre__c dossier = new Dossier_Sinistre__c(Account__c = acc.id, Remise_PR__c = 10, Remise_MO__c = 10, statut__c = 'Nouveau dossier');
           insert dossier;
		
           Piece_de_rechange__c PR = new Piece_de_rechange__c(name = 'PR test', Designation__c = 'DES test', Prix_unitaire_HT__c = 1200);
           insert PR;
            
           Ligne_du_dossier_sinistre__c lignedossier1 = new Ligne_du_dossier_sinistre__c(recordtypeid = PieceRechange_RT, Dossier_Sinistre__c = dossier.id, Reference_piece_de_rechange__c =  PR.id, Quantite__c = 2, retirer_des_elements_de_devis__c = false); 
           insert lignedossier1 ;

           Ligne_du_dossier_sinistre__c lignedossier2 = new Ligne_du_dossier_sinistre__c(recordtypeid = MO_RT, Dossier_Sinistre__c = dossier.id, Reference_MO_PI__c = 'Réf MO TEST', Designation_MO_PI__c = 'Désignation MO TEST', Prix_MO_PI__c = 100, Quantite__c = 2, retirer_des_elements_de_devis__c = false);
           insert lignedossier2;

           Devis_sinistre__c DevisSinistre1 = new Devis_sinistre__c(Statut__c = 'Nouveau', Dossier__c = dossier.id, Numero_Facture__c = '100', Actif__c = true);
           insert DevisSinistre1;
           
           DevisSinistre1.Statut__c = 'Accord expert avec reserve';
           update DevisSinistre1;

           // Assert that the DevisSinistre1 was updated correctly
           DevisSinistre1 = [SELECT Statut__c,Dossier__c FROM Devis_sinistre__c WHERE Id =: DevisSinistre1.Id];
           System.assertEquals('Accord expert avec reserve', DevisSinistre1.Statut__c);
           
           Devis_sinistre__c DevisSinistre2 = new Devis_sinistre__c(Statut__c = 'Nouveau', Dossier__c = dossier.id, Numero_Facture__c = '120', Actif__c = true);
           
           try{
             DevisSinistre2.Statut__c = 'Travaux encours d\'approbation';
             insert DevisSinistre2; 
           } catch(Exception e) {
             //System.Assert(e.getMessage().contains('Impossible de créer le devis'));
           }

           DevisSinistre1.Statut__c = 'Fin des travaux';
           update DevisSinistre1;

           Dossier_Sinistre__c DossierRelatif = [select id, statut__c from Dossier_Sinistre__c where id =: DevisSinistre1.Dossier__c];
           List<Element_de_devis_sinistre__c> ElementDevis = [SELECT id, name, Devis_sinistre__c from Element_de_devis_sinistre__c where Devis_sinistre__c =: DevisSinistre1.id];  

           // Add more assertions here to validate the correctness of your test
           // For example:
           // System.assertEquals(2, ElementDevis.size());
           // System.assertEquals('Expected Value', DossierRelatif.statut__c);
        }        
    }
}