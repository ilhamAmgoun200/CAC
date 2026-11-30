@isTest
public class Ctrl047_GenerateCustomQuote_Test {
    
    @testSetup static void setup() {
        Id sysAdminProfil = [Select Id, Name from Profile where  Name = 'System Administrator' Or Name ='Administrateur Système'].Id;
        User admin = new User(Alias = 'naoual',CAC_008_Succursale__c='ADV', Email='elfatanaoual@gmail.com',EmailEncodingKey='UTF-8', LastName='Test', LanguageLocaleKey='en_US',LocaleSidKey='en_US', ProfileId = sysAdminProfil ,TimeZoneSidKey='America/Los_Angeles', UserName='el.test@test.com',CAC_010_By_Pass_VR__c = true,CAC_001_Societe__c = 'Centrale Automobile Chérifienne'); 
        insert admin;
        System.runAs(admin){
            //Insert Person Account  
            Account Accnt = new Account( 
                RecordTypeID= Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId(),
                FirstName='Test FName',
                LastName='Test LName',            
                PersonMailingStreet='test@yahoo.com', 
                PersonMailingPostalCode='12345', 
                PersonMailingCity='SFO',
                type='Client'
            ); 
            insert Accnt;
          
            Product2 produit = new Product2(Name='testproduit',CAC_030_marque__c ='AUDI',CAC_019_Modele__c ='Q8', isActive = true);
            insert produit;
            CAC_006_Garniture__c garniture = new CAC_006_Garniture__c(Name='garniture',CAC_003_Code__c='11J',CAC_001_Produit__c=produit.Id);
            insert garniture;
            CAC_007_Couleur_exterieure__c cext=new CAC_007_Couleur_exterieure__c(CAC_002_Prix__c=100,CAC_001_Produit__c=produit.Id,Name='TestColor',CAC_004_Code__c='VVF');
            insert cext;
            
            CAC_003_Stock__c stock =new CAC_003_Stock__c();
            stock.CAC_190_Couleur_exterieure__c=cext.Id;
            stock.CAC_189_Garniture__c= garniture.Id;
            stock.CAC_110_Localisation__c='Sud Concession Automobile';
            stock.CAC_141_N_commande_achat__c='9999';
            stock.CAC_104_ID_Externe__c='19191919';
            stock.CAC_159_Produit__c = produit.Id;
            stock.CAC_0192_Tech_Marque__c ='AUDI' ;
            stock.CAC_032_Compte__c = Accnt.id;
            insert stock;
            Id AccountRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

            Account acc =new Account(FirstName='soukaina', LastName='el abbasy',Phone='00212523284640',CAC_025_Convention__c=true,RecordTypeId=AccountRT, type='Client');
           insert acc;  
            
            Dossier_Sinistre__c dossier = new Dossier_Sinistre__c(Account__c = acc.id,Statut__c = 'Nouveau dossier',Chassis__c = stock.id,Remise_PR__c = 10, Remise_MO__c = 10);
            insert dossier;
            //DossierSinistreHandler.Update_DSFields(new List<Dossier_Sinistre__c>{dossier}  , new Set<Id>{stock.id});
            
            
            system.debug('dossier : ' + dossier);
            
            //Pièces de rechanges, MO et peintures
            Id PieceRechange_RT = Schema.SObjectType.Ligne_du_dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Piece_de_rechange').getRecordTypeId();
        	Id MO_RT = Schema.SObjectType.Ligne_du_dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Main_d_oeuvre').getRecordTypeId();
		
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
            
            //Devis Sinistre
            Devis_sinistre__c devis = new Devis_sinistre__c();
            devis.Statut__c = 'Nouveau';
            devis.Dossier__c = dossier.id;
            insert devis;
            Element_de_devis_sinistre__c elementDevis = new Element_de_devis_sinistre__c();
            elementDevis.Devis_sinistre__c = devis.Id;
            elementDevis.type__c = 'Peinture';
            elementDevis.Prix__c = 200;
            Insert elementDevis;  
            Element_de_devis_sinistre__c elementDevis2 = new Element_de_devis_sinistre__c();
            elementDevis2.Devis_sinistre__c = devis.Id;
            elementDevis2.type__c = 'Peinture';
            elementDevis2.Prix__c = 400;
            Insert elementDevis2;   
        }
    }
    
    Private Static testmethod void TestController(){ 
        Test.startTest();
        Devis_sinistre__c devis = [SELECT ID, Dossier__c, Dossier__r.Chassis__c from Devis_sinistre__c limit 1];
        ApexPages.StandardController stdDevis = new ApexPages.StandardController(devis);
        Ctrl047_GenerateCustomQuote controller = new Ctrl047_GenerateCustomQuote(stdDevis);
        
        Account account = new Account(Name = 'test 2', 
                                      RecordTypeID= Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CAC_Professionnel').getRecordTypeId(),
                                      BillingStreet='test@yahoo.com', 
                                      BillingPostalCode='12345', 
                                      BillingCity='SFO',
                                      type='Client');
        insert account;
        CAC_003_Stock__c stock = [Select id, CAC_032_Compte__c FROM CAC_003_Stock__c WHERE id= :devis.Dossier__r.Chassis__c];
        stock.CAC_032_Compte__c = account.id;
        update stock;
       	
        Dossier_Sinistre__c dossier = [SELECT id, Account__c FROM Dossier_Sinistre__c WHERE id = :devis.dossier__c ];
        dossier.Account__c = account.id;
        update dossier;

        stdDevis = new ApexPages.StandardController(devis);
        controller = new Ctrl047_GenerateCustomQuote(stdDevis);
        
        Ctrl047_GenerateCustomQuote.saveDevisPDF(devis.id);
        devis.Devis_genere__c = true;
        Ctrl047_GenerateCustomQuote.saveDevisPDF(devis.id);
        Test.stopTest();
   
    }
    
    
}