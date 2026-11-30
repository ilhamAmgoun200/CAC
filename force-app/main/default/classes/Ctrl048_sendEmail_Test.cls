@isTest
public class Ctrl048_sendEmail_Test {

    @isTest static void EmailInfos_Test(){
        Id PieceRechange_RT = Schema.SObjectType.Ligne_du_dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Piece_de_rechange').getRecordTypeId();
        Id MO_RT = Schema.SObjectType.Ligne_du_dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Main_d_oeuvre').getRecordTypeId();
        Id AccountRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

        Account acc =new Account(FirstName='Name', LastName='Test',Phone='00212523284640',CAC_025_Convention__c=true,RecordTypeId=AccountRT, type='Client');
        insert acc;
                    
        Id leadrecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

        Lead ld = new Lead(RecordTypeId=leadrecordTypeId,lastname='ldTest', company='comptest', Salutation='Mme');
		insert ld;
            
        Dossier_Sinistre__c dossier = new Dossier_Sinistre__c(Account__c = acc.id,Remise_PR__c = 10, Remise_MO__c = 10, statut__c = 'Nouveau dossier');
        insert dossier;
        
        Dossier_Sinistre__c dossier2 = new Dossier_Sinistre__c(lead__c = ld.id,Remise_PR__c = 10, Remise_MO__c = 10, statut__c = 'Nouveau dossier');
        insert dossier2;
		
        Piece_de_rechange__c PR = new Piece_de_rechange__c(name = 'PR test',
           												      Designation__c = 'DES test',
            												  Prix_unitaire_HT__c = 1200
           												      );
        insert PR;
            
        Ligne_du_dossier_sinistre__c lignedossier1 = new Ligne_du_dossier_sinistre__c(recordtypeid = PieceRechange_RT,
                                                                                        Dossier_Sinistre__c = dossier.id,
                                                                                        Reference_piece_de_rechange__c =  PR.id,
                                                                                        Quantite__c = 2,
                                                                                         retirer_des_elements_de_devis__c = false
       																			       ); 
        insert lignedossier1 ;
        
        Ligne_du_dossier_sinistre__c lignedossier1_doss2 = new Ligne_du_dossier_sinistre__c(recordtypeid = PieceRechange_RT,
                                                                                        Dossier_Sinistre__c = dossier2.id,
                                                                                        Reference_piece_de_rechange__c =  PR.id,
                                                                                        Quantite__c = 2,
                                                                                         retirer_des_elements_de_devis__c = false
       																			       ); 
        insert lignedossier1_doss2 ;
            
        Ligne_du_dossier_sinistre__c lignedossier2 = new Ligne_du_dossier_sinistre__c(recordtypeid = MO_RT,
                                                                                        Dossier_Sinistre__c = dossier.id,
                                                                                        Reference_MO_PI__c = 'Réf MO TEST',
                                                                                        Designation_MO_PI__c = 'Désignation MO TEST',
                                                                                        Prix_MO_PI__c = 100,
                                                                                        Quantite__c = 2,
                                                                                         retirer_des_elements_de_devis__c = false
       																			       );
        insert lignedossier2;
        
        Ligne_du_dossier_sinistre__c lignedossier2_doss2 = new Ligne_du_dossier_sinistre__c(recordtypeid = MO_RT,
                                                                                        Dossier_Sinistre__c = dossier2.id,
                                                                                        Reference_MO_PI__c = 'Réf MO TEST',
                                                                                        Designation_MO_PI__c = 'Désignation MO TEST',
                                                                                        Prix_MO_PI__c = 100,
                                                                                        Quantite__c = 2,
                                                                                         retirer_des_elements_de_devis__c = false
       																			       );
        insert lignedossier2_doss2;
            
          
        Devis_sinistre__c DevisSinistre1 = new Devis_sinistre__c(Statut__c = 'Nouveau',
           													       Dossier__c = dossier.id,
           													       Numero_Facture__c = '100',
           													       Actif__c = true);         
        insert DevisSinistre1;
        
        Devis_sinistre__c DevisSinistre2 = new Devis_sinistre__c(Statut__c = 'Nouveau',
           													       Dossier__c = dossier2.id,
           													       Numero_Facture__c = '100',
           													       Actif__c = true);
        insert DevisSinistre2;

        Ctrl048_sendEmail.emailInfos(DevisSinistre1.id , true);
        Ctrl048_sendEmail.emailInfos(DevisSinistre2.id , true);
        
        
        ContentVersion contentversion=new ContentVersion();   
           contentversion.Title='carrosserie_Picture1'; 
           contentversion.PathOnClient='/' + contentversion.Title + '.jpg'; 
           Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
           contentversion.VersionData=bodyBlob; 
           contentversion.origin = 'H';
           insert contentversion; 
        
         boolean result = Ctrl048_sendEmail.sendMailMethod('test.t@gmail.com', 'test.copie@gmail.com', 'test.cci@gmail.com', String.valueOf(contentversion.id), 'Subject Test', 'Body Test', String.valueOf(DevisSinistre1.id), String.valueOf(acc.id));
         system.assertEquals(result, true);
    }
    
    
    
}