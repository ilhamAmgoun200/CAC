/**
* @File Name : CTL001_TestSearchProductFilterController.cls
* @Description : Test classe for CTL001_SearchProductFilterController classe
* @Author : Soukaina el abbasy
* @Last Modified By : Soukaina el abbasy
* @Last Modified On : September 8, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 8, 2024 |   | Initial Version
**/
@isTest
public class CTL001_TestSearchProductFilterController {
    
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
            Product2 produit = new Product2(Name = 'Test Product',CAC_018_Frais_d_immatriculation__c=1000, CAC_030_marque__c = 'Audi', CAC_019_Modele__c = 'A1', IsActive = true);
            insert produit;
            
            // Create Derogation
            CAC_008_Derogation__c derogation = new CAC_008_Derogation__c(
                CAC_008_Remise_N__c	= 1,
                CAC_007_Remise_N_1__c = 1, 
                CAC_006_Remise_N_2__c = 1, 
                CAC_005_Remise_N_3__c = 0, 
                CAC_004_Remise_N_4__c = 2, 
                CAC_002_Remise_N_5__c = 1, 
                CAC_003_Remise_N_6__c = 1, 
                CAC_009_Produit__c = produit.Id, 
                CAC_001_Succursale__c = 'ADV'
            );
            insert derogation;
                                                         
            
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
                CAC_003_Modele__c = 'A1',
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
                CAC_066_Code_options__c ='OP1;TD2;',
                Product2Id = produit.Id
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
     @IsTest
    static void testGetFields() {
        // Test the getFields() method
        
        // Mock the field set with fields for testing
        Map<String, Schema.SObjectType> globalDescribe = Schema.getGlobalDescribe();
        Schema.SObjectType productObjectType = globalDescribe.get('CAC_003_Stock__c');
        Schema.DescribeSObjectResult productDescribe = productObjectType.getDescribe();
        
        // Ensure the field set exists in your org or mock the field set logic
        Map<String, Schema.SObjectField> productFieldsMap = productDescribe.fields.getMap();
        
        // Call the getFields method
        Map<String, CTL001_SearchProductFilterController.FieldWrapper> fields = 
            CTL001_SearchProductFilterController.getFields('CAC_003_Stock__c', false, '', '');
        
        // Validate that the field wrappers are correctly populated
        System.assert(fields.size() > 0, 'Expected fields to be returned for Product2');
        
        for (String fieldName : fields.keySet()) {
            CTL001_SearchProductFilterController.FieldWrapper fieldWrapper = fields.get(fieldName);
            System.assertNotEquals(fieldWrapper.name, null, 'Field name should not be null');
            System.assertNotEquals(fieldWrapper.label, null, 'Field label should not be null');
            System.assertNotEquals(fieldWrapper.fieldtype, null, 'Field type should not be null');
        }
    }

    @IsTest
    static void testGetType() {
        // Test the getType() method
        
        // Test for a numeric field type
        String fieldType = CTL001_SearchProductFilterController.getType(Schema.DisplayType.Currency);
        System.assertEquals('CURRENCY', fieldType, 'Expected type for Currency to be CURRENCY');

        // Test for a string field type
        fieldType = CTL001_SearchProductFilterController.getType(Schema.DisplayType.String);
        System.assertEquals('STRING', fieldType, 'Expected default type for String to be STRING');
    }

    @IsTest
    static void testGetOptions() {
        // Test the getOptions() method for picklist fields
        
        // Mock or fetch a picklist field from Product2 or any other object
        Schema.DescribeFieldResult picklistField = Product2.ProductCode.getDescribe();
        
        // Call the getOptions method
        List<CTL001_SearchProductFilterController.PicklistOption> options = 
            CTL001_SearchProductFilterController.getOptions(Product2.ProductCode);
        
        for (CTL001_SearchProductFilterController.PicklistOption option : options) {
            System.assertNotEquals(option.label, null, 'Picklist option label should not be null');
            System.assertNotEquals(option.value, null, 'Picklist option value should not be null');
        }
    }

    @IsTest
    static void testGetOperators() {
        // Test the getOperators() method

        // Test for numeric field operators
        List<CTL001_SearchProductFilterController.PicklistOption> numericOperators = 
            CTL001_SearchProductFilterController.getOperators('CURRENCY');
        System.assert(numericOperators.size() > 0, 'Expected operators for numeric fields');
        
        // Test for string field operators
        List<CTL001_SearchProductFilterController.PicklistOption> stringOperators = 
            CTL001_SearchProductFilterController.getOperators('STRING');
        System.assert(stringOperators.size() > 0, 'Expected operators for string fields');
        
        // Test for boolean field (should not have string operators)
        List<CTL001_SearchProductFilterController.PicklistOption> booleanOperators = 
            CTL001_SearchProductFilterController.getOperators('BOOLEAN');
        System.assert(booleanOperators.size() == 2, 'Expected only basic operators for BOOLEAN');
    }

    @IsTest
    static void testSetWrapper() {
        // Test the setWrapper() method

        // Mock a field from the Product2 object
        Schema.DescribeFieldResult productField = Product2.ProductCode.getDescribe();
        
        // Call the setWrapper method
        CTL001_SearchProductFilterController.FieldWrapper fieldWrapper = 
            CTL001_SearchProductFilterController.setWrapper(productField, 'Product2', false, '', '');
        
        // Validate the FieldWrapper object
        System.assertNotEquals(fieldWrapper.name, null, 'Field name should not be null');
        System.assertNotEquals(fieldWrapper.label, null, 'Field label should not be null');
        System.assertNotEquals(fieldWrapper.fieldtype, null, 'Field type should not be null');
    }
}