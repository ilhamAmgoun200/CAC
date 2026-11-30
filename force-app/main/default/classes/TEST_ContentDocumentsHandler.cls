@isTest
public class TEST_ContentDocumentsHandler {

    @isTest static void ContentDocs_Test(){
        
        User currentUser = [SELECT Id FROM User WHERE Id =:UserInfo.getUserId()];
        system.runAs(currentUser){
            Id AccountRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();


           Account acc =new Account(FirstName='Soukaina', LastName='Test',Phone='00212523284640',CAC_025_Convention__c=true,RecordTypeId=AccountRT,type='Client');
           insert acc; 
            
           Id PieceRechange_RT = Schema.SObjectType.Ligne_du_dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Piece_de_rechange').getRecordTypeId();
           Id MO_RT = Schema.SObjectType.Ligne_du_dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Main_d_oeuvre').getRecordTypeId();
           Dossier_Sinistre__c dossier = new Dossier_Sinistre__c(Account__c = acc.id,Remise_PR__c = 10, Remise_MO__c = 10, statut__c = 'Nouveau dossier');
           insert dossier;
		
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
            
           Ligne_du_dossier_sinistre__c lignedossier2 = new Ligne_du_dossier_sinistre__c(recordtypeid = MO_RT,
                                                                                        Dossier_Sinistre__c = dossier.id,
                                                                                        Reference_MO_PI__c = 'Réf MO TEST',
                                                                                        Designation_MO_PI__c = 'Désignation MO TEST',
                                                                                        Prix_MO_PI__c = 100,
                                                                                        Quantite__c = 2,
                                                                                         retirer_des_elements_de_devis__c = false
       																			       );
          insert lignedossier2;
            
          
           Devis_sinistre__c DevisSinistre1 = new Devis_sinistre__c(Statut__c = 'Nouveau',
           													       Dossier__c = dossier.id,
           													       Numero_Facture__c = '100',
           													       Actif__c = true);
           insert DevisSinistre1;
            
           Dossier_Sinistre__c DS1 = new Dossier_Sinistre__c(Account__c = acc.id, statut__c = '	Nouveau dossier', TECH_Last_AutoNumber_DevisEnCours__c = 1);
           insert DS1;
            
           Dossier_Sinistre__c DS2 = new Dossier_Sinistre__c(Account__c = acc.id , statut__c = 'Fin des travaux', TECH_LastVersionNum_FinTravaux__c = 2);
           insert DS2;            
            
           ContentVersion contentversion=new ContentVersion(); 
            
           contentversion.Title='carrosserie_Picture1'; 
           contentversion.PathOnClient='/' + contentversion.Title + '.jpg'; 
           Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
           contentversion.VersionData=bodyBlob; 
            
           contentversion.origin = 'H';
           insert contentversion; 
            
           ContentVersion contentversion2=new ContentVersion(); 
           contentversion2.Title='Avant_reparation_test'; 
           contentversion2.PathOnClient='/' + contentversion.Title + '.jpg'; 
           Blob bodyBlob2=Blob.valueOf('Unit Test ContentVersion Body'); 
           contentversion2.VersionData=bodyBlob2;  
           contentversion2.origin = 'H';
           insert contentversion2; 
            
           ContentVersion contentversion3=new ContentVersion(); 
           contentversion3.Title='Apres_reparation_test'; 
           contentversion3.PathOnClient='/' + contentversion.Title + '.jpg'; 
           Blob bodyBlob3=Blob.valueOf('Unit Test ContentVersion Body'); 
           contentversion3.VersionData=bodyBlob3;  
           contentversion3.origin = 'H';
           insert contentversion3; 
            
           ContentVersion contentversion4=new ContentVersion(); 
           contentversion4.Title='test_Devis-t'; 
           contentversion4.PathOnClient='/' + contentversion.Title + '.jpg'; 
           Blob bodyBlob4=Blob.valueOf('Unit Test ContentVersion Body'); 
           contentversion4.VersionData=bodyBlob4;  
           contentversion4.origin = 'H';
           insert contentversion4; 

			ContentDocumentLink contentlink1=new ContentDocumentLink();
            contentlink1.LinkedEntityId=DS1.id;
            contentlink1.contentdocumentid=[select contentdocumentid from contentversion where id =: contentversion.id].contentdocumentid;
            contentlink1.ShareType = 'I';
            contentlink1.Visibility = 'AllUsers'; 
            insert contentlink1; 
            
            ContentDocumentLink contentlink2=new ContentDocumentLink();
            contentlink2.LinkedEntityId=DS2.id;
            contentlink2.contentdocumentid=[select contentdocumentid from contentversion where id =: contentversion.id].contentdocumentid;
            contentlink2.ShareType = 'I';
            contentlink2.Visibility = 'AllUsers'; 
            insert contentlink2; 
            
            ContentDocumentLink contentlink3=new ContentDocumentLink();
            contentlink3.LinkedEntityId=DS1.id;
            contentlink3.contentdocumentid=[select contentdocumentid from contentversion where id =: contentversion2.id].contentdocumentid;
            contentlink3.ShareType = 'I';
            contentlink3.Visibility = 'AllUsers'; 
            insert contentlink3; 
            
            ContentDocumentLink contentlink4=new ContentDocumentLink();
            contentlink4.LinkedEntityId=DS1.id;
            contentlink4.contentdocumentid=[select contentdocumentid from contentversion where id =: contentversion3.id].contentdocumentid;
            contentlink4.ShareType = 'I';
            contentlink4.Visibility = 'AllUsers'; 
            insert contentlink4; 
            
            ContentDocumentLink contentlink5=new ContentDocumentLink();
            contentlink5.LinkedEntityId=DevisSinistre1.id;
            contentlink5.contentdocumentid=[select contentdocumentid from contentversion where id =: contentversion4.id].contentdocumentid;
            contentlink5.ShareType = 'I';
            contentlink5.Visibility = 'AllUsers'; 
            insert contentlink5; 
            
            ContentVersion version = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id = :contentversion.Id LIMIT 1];
            List<ContentDocument> ContentDocuments = [SELECT Id, Title FROM ContentDocument];
            List<ContentDocumentLink> ContentDocumentLinks = [SELECT Id,contentdocumentid,LinkedEntityId,LinkedEntity.type FROM ContentDocumentLink where contentdocumentid =: contentlink1.contentdocumentid];
           
            system.assertEquals(ContentDocuments.size(), 4);
            Set<Id> newIds = (new Map<Id,ContentDocumentLink>(ContentDocumentLinks)).keySet();
                       
            
            ContentDocuments_Handler.ChangeDocumentLink_Title(ContentDocumentLinks , newIds);
            ContentDocuments_Handler.BeforeDelete_Check(ContentDocuments);

			delete ContentDocuments;            

            
        }
		
    }
    @isTest
    static void testBeforeDelete_Check(){
                    
        List<ContentDocument> ContentDocuments = [SELECT Id, Title FROM ContentDocument];

        //ContentDocuments_Handler.BeforeDelete_Check(ContentDocuments);
    }
    
    
    
}