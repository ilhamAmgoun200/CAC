@isTest
public class CAC_015_TestPermutationStockController {

    @TestSetup
    static void setup() {
        // Get System Admin Profile Id
        Id pSystemAdminId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' OR Name = 'Administrateur système' LIMIT 1].Id;
        
        // Create a test user
        User testUser = new User (
            Username = 'testuser1@nbs.net',
            LastName = 'LastName',
            FirstName = 'FirstName',
            Email = 'elabbasysoukaina@gmail.com',
            Alias = 'alias1',
            CommunityNickname = 'nickuserinterface2',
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
        
        User testUser2 = new User (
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
        insert testUser2;
        
        System.runAs(testUser) {
            // Create a Product
            Product2 produit = new Product2(Name = 'Test Product', CAC_030_marque__c = 'Audi', CAC_019_Modele__c = 'A1', IsActive = true);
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
                CAC_003_Modele__c = 'A1',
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
                CAC_003_Modele__c = 'A1',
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
                CAC_097_Etat__c = 'Réservé',
                CAC_031_Commercial__c = testUser.Id,
                CAC_143_Opportunite__c = testOpp2.Id,
                CAC_068_Date_d_entree_en_stock__c = Date.today()
            );
            insert stock;
            CAC_003_Stock__c stock2 = new CAC_003_Stock__c(
                CAC_190_Couleur_exterieure__c = couleur.Id,
                CAC_189_Garniture__c = garniture.Id,
                CAC_110_Localisation__c = 'Dépôt central',
                CAC_141_N_commande_achat__c = '1234',
                CAC_104_ID_Externe__c = '1234562',
                CAC_159_Produit__c = produit.Id,
                CAC_177_Statut_pr_paration__c = 'préparé',
                CAC_172_Site_Destination__c = 'Tizi Sarl',
                CAC_025_Code_options__c = 'OP1',
                CAC_191_Concession__c = 'Centrale Automobile Chérifienne',
                CAC_097_Etat__c = 'Réservé',
                CAC_031_Commercial__c = testUser.Id,
                CAC_143_Opportunite__c = testOpp.Id,
                CAC_068_Date_d_entree_en_stock__c = Date.today()
            );
            insert stock2;
            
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
                CAC_044_Chassis__c = stock.Id,
                PricebookEntryId = standardPricebookEntry.Id,
                CAC_066_Code_options__c ='OP1;TD2;'
            );
            insert testOppLineItem;
            
            OpportunityLineItem testOppLineItem2 = new OpportunityLineItem(
                OpportunityId = testOpp2.Id,
                Quantity = 1,
                TotalPrice = 100,
                CAC_044_Chassis__c = stock2.Id,
                PricebookEntryId = standardPricebookEntry.Id,
                CAC_066_Code_options__c ='OP1;TD2;'
            );
            insert testOppLineItem2;
        }
            
        
    }

    @isTest
    static void testRechercher() {
        List<Account> accList = [SELECT Id FROM Account];

        Test.startTest();
        List<OpportunityLineItem> result = CAC_015_PermutationStockController.rechercher1(accList[0].Id);
        List<OpportunityLineItem> result2 = CAC_015_PermutationStockController.rechercher2(accList[1].Id);
        Test.stopTest();

    }

    @isTest
    static void testPermuter() {
        user testUser = [Select id from user where username ='testuser1@nbs.net' limit 1];
         System.runAs(testUser) {
            // Create two OpportunityLineItem records in the test setup, which should already be inserted.
            List<OpportunityLineItem> oli1List = [SELECT Id FROM OpportunityLineItem];
        
            
            Test.startTest();
            Integer result = CAC_015_PermutationStockController.permuter(oli1List[0].Id, oli1List[1].Id);
            Test.stopTest();
        
            // Add an assertion to check the result value
            System.assertNotEquals(null, result, 'Permuter should return a non-null result');
         }
    }


    @isTest
    static void testPermuterWithSameProduct() {
        // Fetch a single OpportunityLineItem
        OpportunityLineItem oli1 = [SELECT Id FROM OpportunityLineItem LIMIT 1];

        Test.startTest();
        Integer result = CAC_015_PermutationStockController.permuter(oli1.Id, oli1.Id);
        Test.stopTest();

    }
/*
    @isTest
    static void testPermuterWithDifferentDistinct() {
        // Fetch OpportunityLineItems with different stock
        OpportunityLineItem oli1 = [SELECT Id FROM OpportunityLineItem LIMIT 1];
        OpportunityLineItem oli2 = [SELECT Id FROM OpportunityLineItem WHERE Id != :oli1.Id LIMIT 1];

        // Update stock1 to have a different distinct value
        CAC_003_Stock__c stock1 = [SELECT Id FROM CAC_003_Stock__c LIMIT 1];

        Test.startTest();
        Integer result = CAC_015_PermutationStockController.permuter(oli1.Id, oli2.Id);
        Test.stopTest();

        System.assertEquals(400, result, 'Permuter should return warning status (400) for different distinct');
    }

    @isTest
    static void testPermuterWithDifferentBranch() {
        // Fetch OpportunityLineItems
        OpportunityLineItem oli1 = [SELECT Id FROM OpportunityLineItem LIMIT 1];
        OpportunityLineItem oli2 = [SELECT Id FROM OpportunityLineItem WHERE Id != :oli1.Id LIMIT 1];

        // Fetch the users and assign different branches
        User u1 = [SELECT Id, CAC_008_Succursale__c FROM User WHERE Id = :UserInfo.getUserId()];
        u1.CAC_008_Succursale__c = 'Branch1';
        update u1;

        User u2 = [SELECT Id, CAC_008_Succursale__c FROM User WHERE Id = :UserInfo.getUserId()];
        u2.CAC_008_Succursale__c = 'Branch2';
        update u2;

        Test.startTest();
        Integer result = CAC_015_PermutationStockController.permuter(oli1.Id, oli2.Id);
        Test.stopTest();

        System.assertEquals(450, result, 'Permuter should return warning status (450) for different branches');
    }
*/
}