@isTest
public class CAC_006_TestProformaController {
    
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
                OpportunityLineItemId = testOppLineItem.Id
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
                OpportunityLineItemId = testOppLineItem.Id
            );
            insert qli2;
        }
    }
    
    @isTest
    static void testSavepdfProforma() {
        
        //Get test user
        User testUser = [select Id from User where IsActive = true limit 1];
        
        System.runAs(testUser) {
        
            // Get the test Quote record
            Quote proforma = [SELECT Id, QuoteNumber FROM Quote where RecordType.DeveloperName ='CAC_Proforma' LIMIT 1 ];
            
            
            // Put Id into the current page Parameters
            ApexPages.currentPage().getParameters().put('id',proforma.Id);
            
            // Create a test instance of the class containing the savepdf method
            CAC_006_ProformaController controller = new CAC_006_ProformaController();
            
            Test.startTest();
            
            // Call the savepdf method
            PageReference result = controller.savepdf();
            
            Test.stopTest();
        }
    }
    
    @isTest
    static void testSavepdfBonDeCommande() {
        
        //Get test user
        User testUser = [select Id from User where IsActive = true limit 1];
        
        System.runAs(testUser) {
        
            // Get the test Quote record
            Quote proforma = [SELECT Id, QuoteNumber FROM Quote where RecordType.DeveloperName ='Bon_de_commande' LIMIT 1 ];
            
            
            // Put Id into the current page Parameters
            ApexPages.currentPage().getParameters().put('id',proforma.Id);
            
            // Create a test instance of the class containing the savepdf method
            CAC_006_ProformaController controller = new CAC_006_ProformaController();
            
            Test.startTest();
            
            // Call the savepdf method
            PageReference result = controller.savepdf();
            
            Test.stopTest();
        }
    }
    
    @isTest
    static void testSavepdfBC() {
        
        //Get test user
        User testUser = [select Id from User where IsActive = true limit 1];
        
        System.runAs(testUser) {
        
            // Get the test Quote record
            Quote proforma = [SELECT Id, QuoteNumber FROM Quote where RecordType.DeveloperName ='CAC_Proforma' LIMIT 1 ];
            
            
            // Put Id into the current page Parameters
            ApexPages.currentPage().getParameters().put('id',proforma.Id);
            
            // Create a test instance of the class containing the savepdf method
            CAC_006_ProformaController controller = new CAC_006_ProformaController();
            
        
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
            CAC_006_ProformaController controller = new CAC_006_ProformaController();
            
        
            // Call the Cancel method
            PageReference result = controller.Cancel();
            
        }
    }
    
    @isTest
    static void testcreateQuoteLinesOptions(){
        // Get test user
        User testUser = [SELECT Id FROM User LIMIT 1];
        
        // Get the test Quote record
        Quote proforma = [SELECT Id, QuoteNumber FROM Quote WHERE RecordType.DeveloperName ='Bon_de_commande' LIMIT 1 ];
        
        // Get opportunity products
        OpportunityLineItem oppProduct = [SELECT Id FROM OpportunityLineItem LIMIT 1 ];
        Id oppId = oppProduct.Id;
        
        // Initialize the list of Ids
        List<Id> idList = new List<Id>();
        
        if (oppId != null) {
            idList.add(oppId);
        }
        
        // Create a list of QuoteLinesInfo instances
        List<CAC_006_ProformaController.QuoteLinesInfo> quoteLinesInfo = new List<CAC_006_ProformaController.QuoteLinesInfo>();
        CAC_006_ProformaController.QuoteLinesInfo qliInfo = new CAC_006_ProformaController.QuoteLinesInfo();
        qliInfo.listIds = idList;
        qliInfo.quoteId = proforma.Id;
        quoteLinesInfo.add(qliInfo);
        
        // Call the method
        Test.startTest();
        CAC_006_ProformaController.createQuoteLinesOptions(quoteLinesInfo);
        Test.stopTest();
    }
    
}