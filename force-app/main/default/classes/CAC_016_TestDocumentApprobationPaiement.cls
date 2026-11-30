@isTest
public class CAC_016_TestDocumentApprobationPaiement {
    
     @isTest
    public static void Test_method()
    {
        
    	// Create a Product
            Product2 produit = new Product2(Name = 'Test Product', CAC_030_marque__c = 'Audi', CAC_019_Modele__c = 'Q8', IsActive = true);
            insert produit;
            
            // Create an Option
            CAC_004_Option__c option = new CAC_004_Option__c(
                CAC_006_Code_option__c = 'OP1',
                Name = 'Option 1',
                CAC_001_Produit__c = produit.Id,
                CAC_002_Prix_option__c = 10000,
                CAC_003_Option_supplementaire__c = true
            );
            insert option;
            
            // Create a Garniture
            CAC_006_Garniture__c garniture = new CAC_006_Garniture__c(Name = 'Garniture Test', CAC_003_Code__c = '11J', CAC_001_Produit__c = produit.Id);
            insert garniture;
            
            // Create a Couleur extérieure
            CAC_007_Couleur_exterieure__c couleur = new CAC_007_Couleur_exterieure__c(
                CAC_002_Prix__c = 100,
                CAC_001_Produit__c = produit.Id,
                Name = 'Test',
                CAC_004_Code__c = 'VVF'
            );
            insert couleur;
            CAC_007_Couleur_exterieure__c couleur2 = new CAC_007_Couleur_exterieure__c(
                CAC_002_Prix__c = 100,
                CAC_001_Produit__c = produit.Id,
                Name = 'Test',
                CAC_004_Code__c = 'VVF'
            );
            insert couleur2;
    
            
            // Create a Zoning
            CAC_001_Zoning__c testZoning = new CAC_001_Zoning__c(
                Name = 'Casablanca',
                CAC_003_Region__c = 'Casablanca',
                CAC_002_isActive__c = true,
                CAC_004_isCRC__c = true
            );
            insert testZoning;
            
            // Get Account Record Type
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();
            
            // Create an Account
            Account compte = new Account(
                FirstName = 'test2',
                LastName = 'El Abbasy',
                RecordTypeId = recordTypeId,
                CAC_035_Ville_d_immatriculation__c = testZoning.Id
            );
            insert compte;
            
            Account compte2 = new Account(
                FirstName = 'test',
                LastName = 'test',
                RecordTypeId = recordTypeId,
                CAC_035_Ville_d_immatriculation__c = testZoning.Id
            );
            insert compte2;
            
            // Get Opportunity Record Type
            Id oppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CAC_Vente_Normale').getRecordTypeId();
            
            // Create Opportunity and associate with standard pricebook
            Id pricebookId = Test.getStandardPricebookId();
            Opportunity testOpp = new Opportunity(
                Name = 'Test Opportunity',
                CAC_004_Marque__c = 'Audi',
                CAC_003_Modele__c = 'Q8',
                RecordTypeId = oppRecordTypeId,
                CAC_005_Ville_d_immatriculation__c = testZoning.Id,
                CloseDate = Date.today(),
                Pricebook2Id = pricebookId,
                AccountId = compte.Id,
                StageName = 'Réservation'
            );
            insert testOpp;
            
            Opportunity testOpp2 = new Opportunity(
                Name = 'Test Opportunity',
                CAC_004_Marque__c = 'Audi',
                CAC_003_Modele__c = 'Q8',
                RecordTypeId = oppRecordTypeId,
                CAC_005_Ville_d_immatriculation__c = testZoning.Id,
                CloseDate = Date.today(),
                Pricebook2Id = pricebookId,
                AccountId = compte2.Id,
                StageName = 'Réservation'
            );
            insert testOpp2;
            
            // Create Stock
            CAC_003_Stock__c stock = new CAC_003_Stock__c(
                CAC_190_Couleur_exterieure__c = couleur.Id,
                CAC_189_Garniture__c = garniture.Id,
                CAC_110_Localisation__c = 'Dépôt central',
                CAC_141_N_commande_achat__c = '1234',
                CAC_104_ID_Externe__c = '123456',
                CAC_159_Produit__c = produit.Id,
                CAC_177_Statut_pr_paration__c = 'Préparé',
                CAC_172_Site_Destination__c = 'Tizi Sarl',
                CAC_025_Code_options__c = 'OP1',
                CAC_039_Date_d_enregistrement_Incadea__c = Date.newInstance(2025, 05, 17),
                CAC_191_Concession__c = 'Centrale Automobile Chérifienne',
                CAC_097_Etat__c = 'Livré',
                CAC_047_Date_de_livraison__c = Date.today(),
                CAC_068_Date_d_entree_en_stock__c = Date.today()
            );
        insert stock;
                
        RecordType stockFacture = [select id, name, developerName from recordtype where developerName = 'CAC_001_Restitution_de_marge' limit 1];
        
        List<CAC_010_Demande_de_support__c > dmdSupportList = new List<CAC_010_Demande_de_support__c >();
        
        for(Integer i=0;i<2;i++){
            
            dmdSupportList.add(new CAC_010_Demande_de_support__c (CAC_036_Statut__c = 'Approuvée',CAC_006_Stock__c = stock.id,CAC_001_Active__c  = true, recordTypeid = stockFacture.id));
            
        }
        insert dmdSupportList;
        
        
        CAC_015_Demande_de_paiement_de_support__c  dmPaiement = new CAC_015_Demande_de_paiement_de_support__c (CAC_021_Statut__c  = 'Approuvée' , CAC_001_Active__c = true, CAC_004_Demande_de_support__c  = dmdSupportList.get(1).Id);
                
        insert dmPaiement;
        
        
        CAC_015_Demande_de_paiement_de_support__c  DPS = [SELECT id,CAC_023_TECH_DocPaiementGenere__c  from CAC_015_Demande_de_paiement_de_support__c  where id =: dmPaiement.id];
        
        ApexPages.StandardController stdPaiement = new ApexPages.StandardController(DPS);
		CAC_016_DocumentApprobationPaiement ctrl = new CAC_016_DocumentApprobationPaiement(stdPaiement); 

		Test.startTest();
        	        	
            ctrl.CheckValidity(); 
        	ctrl.CheckValidity();//Génération 2ème version
        
        Test.stopTest(); 
        
        
        
        
    }
    

}