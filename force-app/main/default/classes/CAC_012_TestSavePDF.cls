@isTest
public class CAC_012_TestSavePDF {
    
    @TestSetup
    static void setup() {
        // Get System Admin Profile Id
        Id pSystemAdminId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' OR Name = 'Administrateur système' LIMIT 1].Id;
        
        // Create a test user
        User testUser = new User (
            Username = 'testuser@nbs.net',
            LastName = 'LastName',
            FirstName = 'FirstName',
            Email = 'elabbasysoukaina@gmail.com',
            Alias = 'alias',
            CommunityNickname = 'nickuserinterface',
            TimeZoneSidKey = 'Europe/Paris',
            LocaleSidKey = 'fr_FR_EURO',
            EmailEncodingKey = 'ISO-8859-1',
            ProfileId = pSystemAdminId,
            LanguageLocaleKey = 'fr',
            CAC_010_By_Pass_VR__c = true,
            CAC_005_Type__c = 'Importateur',
            Phone = '00212615204741',
            CAC_001_Societe__c = 'Centrale Automobile Chérifienne',
            CAC_008_Succursale__c = 'ADV',
            CAC_006_Marque__c = 'Audi; Skoda;',
            IsActive = true
        );
        insert testUser;
        // Create a commercial flotte user
        User flotteUser = new User (
            Username = 'flotteuser@nbs.net',
            LastName = 'LastName',
            FirstName = 'FirstName',
            Email = 'soukaina.elabbasy@nbs-consulting.net',
            Alias = 'flotte',
            is_Flotte__c  = true,
            CommunityNickname = 'flotteuserinterface',
            TimeZoneSidKey = 'Europe/Paris',
            LocaleSidKey = 'fr_FR_EURO',
            EmailEncodingKey = 'ISO-8859-1',
            ProfileId = pSystemAdminId,
            LanguageLocaleKey = 'fr',
            CAC_010_By_Pass_VR__c = true,
            CAC_005_Type__c = 'Importateur',
            Phone = '00212615204741',
            CAC_001_Societe__c = 'Centrale Automobile Chérifienne',
            CAC_008_Succursale__c = 'ADV',
            CAC_006_Marque__c = 'Audi; Skoda;',
            IsActive = true
        );
        insert flotteUser;
        
        System.runAs(testUser) {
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
            
            // Create a Stock
            CAC_003_Stock__c stock = new CAC_003_Stock__c(
                CAC_190_Couleur_exterieure__c = couleur.Id,
                CAC_189_Garniture__c = garniture.Id,
                CAC_110_Localisation__c = 'Dépôt central',
                CAC_141_N_commande_achat__c = '1234',
                CAC_104_ID_Externe__c = '123456',
                CAC_159_Produit__c = produit.Id,
                CAC_177_Statut_pr_paration__c = 'Soumis',
                CAC_172_Site_Destination__c = 'Tizi Sarl',
                CAC_025_Code_options__c = 'OP1',
                CAC_039_Date_d_enregistrement_Incadea__c = Date.newInstance(2025, 05, 17),
                CAC_191_Concession__c = 'Centrale Automobile Chérifienne',
                CAC_068_Date_d_entree_en_stock__c = Date.today()
            );
            insert stock;
            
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
                FirstName = 'Soukaina',
                LastName = 'El Abbasy',
                RecordTypeId = recordTypeId,
                CAC_035_Ville_d_immatriculation__c = testZoning.Id
            );
            insert compte;
            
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
                StageName = 'Prospecting'
            );
            insert testOpp;
            
            
            // Create a standard pricebook entry
            PricebookEntry standardPricebookEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = produit.Id,
                UnitPrice = 100,
                IsActive = true
            );
            insert standardPricebookEntry;
            
            
            // Create OpportunityLineItem records using the standard pricebook entry
            OpportunityLineItem testOppLineItem = new OpportunityLineItem(
                OpportunityId = testOpp.Id,
                Quantity = 1,
                TotalPrice = 100,
                PricebookEntryId = standardPricebookEntry.Id,
                CAC_066_Code_options__c ='OP1;TD2;'
            );
            insert testOppLineItem;
            CAC_021_Impression__c impression1 = new CAC_021_Impression__c(
                CAC_005_Type__c = 'Marque',
                CAC_006_Marque__c = 'Audi',
                CAC_003_Header__c = 'https://testLogoMarque.com/'
            );
            insert impression1;
            CAC_021_Impression__c impression2 = new CAC_021_Impression__c(
                CAC_005_Type__c = 'Succursale',
                CAC_007_Succursale__c = 'ADV',
                CAC_003_Header__c = 'https://testLogoMarque.com/'
            );
            insert impression2;
            
            // Create a Quote
            // Get Quote Record Type
            Id proformaRecordTypeId = Schema.SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('CAC_Proforma').getRecordTypeId();
            Id bcRecordTypeId = Schema.SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Bon_de_commande').getRecordTypeId();

            Quote proforma = new Quote(
                Name = 'Test Quote',
                OpportunityId = testOpp.Id,
                RecordTypeId = proformaRecordTypeId
            );
            insert proforma;
            
            // Create Bon de commande
            Quote bc = new Quote(
                Name = 'Test Quote',
                OpportunityId = testOpp.Id,
                RecordTypeId = bcRecordTypeId
            );
            insert bc;
            // Insert QuotelineItems
            QuoteLineItem qli = new QuoteLineItem(
                Quantity = 1,
                CAC_042_Couleur_exterieure__c = couleur.Id,
                CAC_043_Garniture__c= garniture.Id,
                UnitPrice = 100,
                QuoteId = proforma.Id,
                Product2Id = produit.Id,
                PricebookEntryId = standardPricebookEntry.Id,
                OpportunityLineItemId = testOppLineItem.Id,
                CAC_001_Type__c = 'Produit'
            );
            insert qli;
            
            QuoteLineItem qli2 = new QuoteLineItem(
                Quantity = 1,
                CAC_042_Couleur_exterieure__c = couleur.Id,
                CAC_043_Garniture__c= garniture.Id,
                UnitPrice = 100,
                QuoteId = bc.Id,
                Product2Id = produit.Id,
                PricebookEntryId = standardPricebookEntry.Id,
                OpportunityLineItemId = testOppLineItem.Id,
                CAC_001_Type__c = 'Produit'
            );
            insert qli2;
        }
        System.runAs(flotteUser) {
            // Create a Product
            Product2 produit2 = new Product2(Name = 'Test Product', CAC_030_marque__c = 'Audi', CAC_019_Modele__c = 'Q8', IsActive = true);
            insert produit2;
            
            // Create an Option
            CAC_004_Option__c option2 = new CAC_004_Option__c(
                CAC_006_Code_option__c = 'OP1',
                Name = 'Option 1',
                CAC_001_Produit__c = produit2.Id,
                CAC_002_Prix_option__c = 10000,
                CAC_003_Option_supplementaire__c = true
            );
            insert option2;
            
            // Create a Garniture
            CAC_006_Garniture__c garniture2 = new CAC_006_Garniture__c(Name = 'Garniture Test', CAC_003_Code__c = '11J', CAC_001_Produit__c = produit2.Id);
            insert garniture2;
            
            // Create a Couleur extérieure
            CAC_007_Couleur_exterieure__c couleur2 = new CAC_007_Couleur_exterieure__c(
                CAC_002_Prix__c = 100,
                CAC_001_Produit__c = produit2.Id,
                Name = 'Test',
                CAC_004_Code__c = 'VVF'
            );
            insert couleur2;
            
            // Create a Stock
            CAC_003_Stock__c stock2 = new CAC_003_Stock__c(
                CAC_190_Couleur_exterieure__c = couleur2.Id,
                CAC_189_Garniture__c = garniture2.Id,
                CAC_110_Localisation__c = 'Dépôt central',
                CAC_141_N_commande_achat__c = '12342',
                CAC_104_ID_Externe__c = '1234562',
                CAC_159_Produit__c = produit2.Id,
                CAC_177_Statut_pr_paration__c = 'Soumis',
                CAC_172_Site_Destination__c = 'Tizi Sarl',
                CAC_025_Code_options__c = 'OP1',
                CAC_039_Date_d_enregistrement_Incadea__c = Date.newInstance(2025, 05, 17),
                CAC_191_Concession__c = 'Centrale Automobile Chérifienne',
                CAC_068_Date_d_entree_en_stock__c = Date.today()
            );
            insert stock2;
            
            // Create a Zoning
            CAC_001_Zoning__c testZoning2 = new CAC_001_Zoning__c(
                Name = 'Casablanca',
                CAC_003_Region__c = 'Casablanca',
                CAC_002_isActive__c = true,
                CAC_004_isCRC__c = true
            );
            insert testZoning2;
            
            // Get Account Record Type
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();
            
            // Create an Account
            Account compte2 = new Account(
                FirstName = 'Soukaina',
                LastName = 'El Abbasy',
                RecordTypeId = recordTypeId,
                CAC_035_Ville_d_immatriculation__c = testZoning2.Id
            );
            insert compte2;
            
            // Get Opportunity Record Type
            Id oppRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('CAC_Vente_Normale').getRecordTypeId();
            
            // Create Opportunity and associate with standard pricebook
            Id pricebookId = Test.getStandardPricebookId();
            Opportunity testOpp2 = new Opportunity(
                Name = 'Test Opportunity',
                CAC_004_Marque__c = 'Audi',
                CAC_003_Modele__c = 'Q8',
                RecordTypeId = oppRecordTypeId,
                CAC_005_Ville_d_immatriculation__c = testZoning2.Id,
                CloseDate = Date.today(),
                Pricebook2Id = pricebookId,
                AccountId = compte2.Id,
                StageName = 'Prospecting',
                Generer_plusieurs_BC_Proforma__c = true
            );
            insert testOpp2;
            
            
            // Create a standard pricebook entry
            PricebookEntry standardPricebookEntry2 = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = produit2.Id,
                UnitPrice = 100,
                IsActive = true
            );
            insert standardPricebookEntry2;
            
            
            // Create OpportunityLineItem records using the standard pricebook entry
            OpportunityLineItem testOppLineItem2 = new OpportunityLineItem(
                OpportunityId = testOpp2.Id,
                Quantity = 1,
                TotalPrice = 100,
                PricebookEntryId = standardPricebookEntry2.Id,
                CAC_066_Code_options__c ='OP1;TD2;'
            );
            insert testOppLineItem2;
            CAC_021_Impression__c impression11 = new CAC_021_Impression__c(
                CAC_005_Type__c = 'Marque',
                CAC_006_Marque__c = 'Audi',
                CAC_003_Header__c = 'https://testLogoMarque.com/'
            );
            insert impression11;
            CAC_021_Impression__c impression22 = new CAC_021_Impression__c(
                CAC_005_Type__c = 'Succursale',
                CAC_007_Succursale__c = 'ADV',
                CAC_003_Header__c = 'https://testLogoMarque.com/'
            );
            insert impression22;
            
            // Create a Quote
            // Get Quote Record Type
            Id proformaRecordTypeId2 = Schema.SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('CAC_Proforma').getRecordTypeId();
            Id bcRecordTypeId2 = Schema.SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('Bon_de_commande').getRecordTypeId();

            Quote proforma2 = new Quote(
                Name = 'Test Quote',
                OpportunityId = testOpp2.Id,
                RecordTypeId = proformaRecordTypeId2
            );
            insert proforma2;
            
            // Create Bon de commande
            Quote bc2 = new Quote(
                Name = 'Test Quote',
                OpportunityId = testOpp2.Id,
                RecordTypeId = bcRecordTypeId2
            );
            insert bc2;
            // Insert QuotelineItems
            QuoteLineItem qli22 = new QuoteLineItem(
                Quantity = 1,
                CAC_042_Couleur_exterieure__c = couleur2.Id,
                CAC_043_Garniture__c= garniture2.Id,
                UnitPrice = 100,
                QuoteId = proforma2.Id,
                Product2Id = produit2.Id,
                PricebookEntryId = standardPricebookEntry2.Id,
                OpportunityLineItemId = testOppLineItem2.Id,
                CAC_001_Type__c = 'Produit'
            );
            insert qli22;
            
            QuoteLineItem qli21 = new QuoteLineItem(
                Quantity = 1,
                CAC_042_Couleur_exterieure__c = couleur2.Id,
                CAC_043_Garniture__c= garniture2.Id,
                UnitPrice = 100,
                QuoteId = bc2.Id,
                Product2Id = produit2.Id,
                PricebookEntryId = standardPricebookEntry2.Id,
                OpportunityLineItemId = testOppLineItem2.Id,
                CAC_001_Type__c = 'Produit'
            );
            insert qli21;
        }
    }
    
    @isTest
    static void testSavepdfProforma() {
        
        //Get test user
        User testUser = [select Id from User where IsActive = true limit 1];
        
        System.runAs(testUser) {
        
            // Get the test Proforma record
            Quote proforma = [SELECT Id, QuoteNumber FROM Quote where RecordType.DeveloperName ='CAC_Proforma' LIMIT 1 ];
            
            
            // Put Id into the current page Parameters
            ApexPages.currentPage().getParameters().put('id',proforma.Id);
            
            // Create a test instance of the class containing the savepdf method
            ApexPages.StandardController stdController = new ApexPages.StandardController(proforma);
            CAC_012_SavePDF controller = new CAC_012_SavePDF(stdController);
            
            Test.startTest();
            
            // Call the savepdf method
            PageReference result = controller.savepdf();
            
            Test.stopTest();
        }
    }
    
    @isTest
    static void testSavepdfmultiProforma() {
        
        //Get test user
        User testUser = [select Id from User where IsActive = true AND is_flotte__c = true AND Username = 'flotteuser@nbs.net' limit 1];
        
        System.runAs(testUser) {
        
            // Get the test Proforma record
            Quote proforma = [SELECT Id, QuoteNumber FROM Quote where RecordType.DeveloperName ='CAC_Proforma' AND Opportunity.Owner.is_Flotte__c = true LIMIT 1 ];
            
            
            // Put Id into the current page Parameters
            ApexPages.currentPage().getParameters().put('id',proforma.Id);
            
            // Create a test instance of the class containing the savepdf method
            ApexPages.StandardController stdController = new ApexPages.StandardController(proforma);
            CAC_012_SavePDF controller = new CAC_012_SavePDF(stdController);
            
            Test.startTest();
            
            // Call the savepdf method
            PageReference result = controller.savepdf();
            
            Test.stopTest();
        }
    }
    
    @isTest
    static void testSavepdfBonCommande() {
        
        //Get test user
        User testUser = [select Id from User where IsActive = true limit 1];
        
        System.runAs(testUser) {
        
            // Get the test Bon de commande record
            Quote bonCommande = [SELECT Id, QuoteNumber FROM Quote where RecordType.DeveloperName ='Bon_de_commande' LIMIT 1 ];
            
            
            // Put Id into the current page Parameters
            ApexPages.currentPage().getParameters().put('id',bonCommande.Id);
            
            // Create a test instance of the class containing the savepdf method
            ApexPages.StandardController stdController = new ApexPages.StandardController(bonCommande);
            CAC_012_SavePDF controller = new CAC_012_SavePDF(stdController);
            
            Test.startTest();
            
            // Call the savepdf method
            PageReference result = controller.savepdf();
            
            Test.stopTest();
        }
    }
    
    @isTest
    static void testCancel() {
        
        //Get test user
        User testUser = [select Id from User where IsActive = true limit 1];
        
        System.runAs(testUser) {
        
            // Get the test Quote record
            Quote proforma = [SELECT Id, QuoteNumber FROM Quote where RecordType.DeveloperName ='CAC_Proforma' LIMIT 1 ];
            
            
            // Put Id into the current page Parameters
            ApexPages.currentPage().getParameters().put('id',proforma.Id);
            
            // Create a test instance of the class containing the savepdf method
            ApexPages.StandardController stdController = new ApexPages.StandardController(proforma);
            CAC_012_SavePDF controller = new CAC_012_SavePDF(stdController);
            
        
            // Call the Cancel method
            PageReference result = controller.Cancel();
            
        }
    }
   

}