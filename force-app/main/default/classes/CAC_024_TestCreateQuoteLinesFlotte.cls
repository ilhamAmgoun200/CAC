/**
* @File Name : CAC_024_TestCreateQuoteLinesFlotte.cls
* @Description : Test Class for CAC_024_CreateQuoteLinesFlotte
* @Author :
* @Last Modified On : December 11, 2025
**/

@isTest
public class CAC_024_TestCreateQuoteLinesFlotte {
    
    @TestSetup
    static void setup() {

        // Profile System Admin
        Id pSystemAdminId = [
            SELECT Id 
            FROM Profile 
            WHERE Name IN ('System Administrator', 'Administrateur système') 
            LIMIT 1
        ].Id;

        // Create User
        User testUser = new User (
            Username = 'testuser@nbs.net',
            LastName = 'LastName',
            FirstName = 'FirstName',
            Email = 'souka@nbs.net',
            Alias = 'alias1',
            CommunityNickname = 'nicktest',
            TimeZoneSidKey = 'Europe/Paris',
            LocaleSidKey = 'fr_FR_EURO',
            EmailEncodingKey = 'UTF-8',
            ProfileId = pSystemAdminId,
            LanguageLocaleKey = 'fr',
            IsActive = true
        );
        insert testUser;

        System.runAs(testUser) {

            // --- Product ---
            Product2 produit = new Product2(
                Name = 'Test Product', CAC_030_marque__c = 'Audi', CAC_019_Modele__c = 'Q8', IsActive = true
            );
            insert produit;

            // Pricebook
            Id pricebookId = Test.getStandardPricebookId();
            PricebookEntry pbe = new PricebookEntry(
                Product2Id = produit.Id,
                Pricebook2Id = pricebookId,
                UnitPrice = 100,
                IsActive = true
            );
            insert pbe;

            // --- Account ---
            Account acc = new Account(
                Name = 'Client Test'
            );
            insert acc;

            // --- Opportunity ---
            Opportunity opp = new Opportunity(
                Name = 'Test Opp',
                StageName = 'Prospecting',
                CloseDate = Date.today(),
                Pricebook2Id = pricebookId,
                AccountId = acc.Id
            );
            insert opp;

            // --- Opportunity Line Item ---
            OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 1,
                TotalPrice = 100,
                PricebookEntryId = pbe.Id
            );
            insert oli;

            // --- Quote Record Types ---
            Id bcRecordTypeId = Schema.SObjectType.Quote
                .getRecordTypeInfosByDeveloperName()
                .get('Bon_de_commande')
                .getRecordTypeId();

            // --- Quote Validée ---
            Quote bc = new Quote(
                Name = 'Test Quote',
                OpportunityId = opp.Id,
                RecordTypeId = bcRecordTypeId,
                Status = 'Validé',
                Id_opportunity_product__c = oli.Id
            );
            insert bc;
        }
    }


    @isTest
    static void testCreateQuoteLinesFlotte() {

        // Retrieve Opportunity
        Opportunity opp = [
            SELECT Id FROM Opportunity LIMIT 1
        ];

        // Build Input Wrapper for Invocable Method
        CAC_024_CreateQuoteLinesFlotte.QuoteLinesInfo input =
            new CAC_024_CreateQuoteLinesFlotte.QuoteLinesInfo();
        input.oppId = new List<Id>{ opp.Id };

        List<CAC_024_CreateQuoteLinesFlotte.QuoteLinesInfo> inputList =
            new List<CAC_024_CreateQuoteLinesFlotte.QuoteLinesInfo>{ input };

        Test.startTest();
        CAC_024_CreateQuoteLinesFlotte.createQuoteLinesFlotte(inputList);
        Test.stopTest();

        // Validate Quote Line Item Creation
        QuoteLineItem createdQLI = [
            SELECT Id, Quantity, Product2Id, QuoteId
            FROM QuoteLineItem
            LIMIT 1
        ];

        System.assertNotEquals(null, createdQLI, 'QuoteLineItem should be created');

        // Validate Quote Name Updated
        Quote bcUpdated = [
            SELECT Name
            FROM Quote
            WHERE Id = :createdQLI.QuoteId
        ];

        System.assert(
            bcUpdated.Name.startsWith('Bon de commande - '),
            'Quote Name should be updated'
        );
    }
}