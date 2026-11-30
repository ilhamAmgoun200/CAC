/**
 * ─────────────────────────────────────────────────────────────────────────────
 * Class Name       : VVLOGApiCallout
 * Author           : Soukaina El Abbasy
 * Created Date     : May 15, 2026
 * Description      : Test class for Callout VVLOG - Annulation autorisation de sortie & Annulation affectation 
 * ─────────────────────────────────────────────────────────────────────────────
 */

@isTest
private class VVLOGApiCalloutTest {
    
	
	// Mock success response 
	private class VVLOGSuccessMock implements HttpCalloutMock {

        public HttpResponse respond(HttpRequest req) {

            HttpResponse res = new HttpResponse();

            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');

            res.setBody(
                '{' +
                    '"result": {' +
                        '"status": "success",' +
                        '"message": "Demande traitée avec succès."' +
                    '},' +
                    '"run": {' +
                        '"id": "12345",' +
                        '"url": "https://test.com"' +
                    '}' +
                '}'
            );

            return res;
        }
    }

	// Mock error response 
	private class VVLOGErrorMock implements HttpCalloutMock {

        public HttpResponse respond(HttpRequest req) {

            HttpResponse res = new HttpResponse();

            res.setStatusCode(400);
            res.setHeader('Content-Type', 'application/json');

            res.setBody(
                '{' +
                    '"result": {' +
                        '"status": "error",' +
                        '"message": "VIN introuvable chez VVLOG ou déjà expédié."' +
                    '}' +
                '}'
            );

            return res;
        }
    }
    
    @TestSetup
    static void setup(){

        // get System Admin Profile Id
        Id pSystemAdminId = [Select Id, Name from Profile where Name = 'System Administrator' Or Name = 'Administrateur système'].Id;
        // Créer un utilisateur de test
        User testUser = new User (Username= 'testuser@nbs.net',
                                        LastName= 'LastName',
                                        FirstName= 'firstName',
                                        Email= 'elabbasysoukaina@gmail.com',
                                        Alias= 'alias',
                                        CommunityNickname= 'nickuserinterface',
                                        TimeZoneSidKey='Europe/Paris',  
                                        LocaleSidKey='fr_FR_EURO',
                                        EmailEncodingKey='ISO-8859-1',
                                        ProfileId = pSystemAdminId ,
                                        LanguageLocaleKey='fr',
                                        CAC_010_By_Pass_VR__c=true,
                                        CAC_005_Type__c='Importateur',
                                        Phone='00212615204741',
                                        CAC_001_Societe__c='Centrale Automobile Chérifienne',
                                        CAC_008_Succursale__c='ADV',
                                        CAC_006_Marque__c='Audi; Skoda;',
                                        isActive=true,
                                        CAC_012_Categorie_concessionnaire__c = 'A'
                                    );
        insert testUser;

        System.runAs(testUser){

            // Créer un Produit
            Product2 produit = new Product2(Name='test',CAC_030_marque__c ='Audi',CAC_019_Modele__c ='Q8', isActive=true);
            insert produit;

            // Créer une Option
            CAC_004_Option__c option = new CAC_004_Option__c(CAC_006_Code_option__c = 'OP1',Name='Option x',CAC_001_Produit__c = produit.Id, CAC_002_Prix_option__c = 10000, CAC_003_Option_supplementaire__c=true);
            insert option;

            // Créer une Garniture
            CAC_006_Garniture__c garniture = new CAC_006_Garniture__c(Name='garniture test',CAC_003_Code__c = '11J',CAC_001_Produit__c = produit.Id);
            insert garniture;

            // Créer une Couleur extérieure
            CAC_007_Couleur_exterieure__c couleur = new CAC_007_Couleur_exterieure__c(CAC_002_Prix__c=100,CAC_001_Produit__c=produit.Id,Name='Test',CAC_004_Code__c='VVF');
            insert couleur;

            // Créer un Stock
            CAC_003_Stock__c stock =new CAC_003_Stock__c();
            stock.CAC_190_Couleur_exterieure__c = couleur.Id;
            stock.CAC_189_Garniture__c = garniture.Id;
            stock.CAC_110_Localisation__c = 'Dépôt central';
            stock.CAC_141_N_commande_achat__c = '1234';
            stock.CAC_104_ID_Externe__c='123456';
            stock.CAC_159_Produit__c=produit.Id;
            stock.CAC_177_Statut_pr_paration__c='Soumis';
            stock.CAC_172_Site_Destination__c='Tizi Sarl';
            stock.CAC_025_Code_options__c='OP1'; 
            stock.CAC_039_Date_d_enregistrement_Incadea__c = date.newinstance(2025,05,17); 
            stock.CAC_191_Concession__c ='Centrale Automobile Chérifienne';
            stock.CAC_098_Etat_concessionnaire_Succursale__c ='';
            stock.CAC_068_Date_d_entree_en_stock__c =Date.Today();
            stock.CAC_136_Numero_de_chassis__c='VF123456789';
            insert stock; 
            
        }
    }

	// Test success Case 
	@isTest
    static void testAnnulerAutorisationDeSortieSuccess() {

        Test.setMock(HttpCalloutMock.class, new VVLOGSuccessMock());

        VVLOGApiCallout.RequestInput req =
            new VVLOGApiCallout.RequestInput();

        req.vin = 'VF123456789';
        req.token = 'TOKEN_TEST';
        req.eventType = 'blocage_sortie';

        List<VVLOGApiCallout.RequestInput> requests =
            new List<VVLOGApiCallout.RequestInput>{ req };

        Test.startTest();

        List<VVLOGApiCallout.ResponseOutput> responses =
            VVLOGApiCallout.annulerAutorisationDeSortie(requests);

        Test.stopTest();

        System.assertEquals(1, responses.size());

        VVLOGApiCallout.ResponseOutput response = responses[0];

        System.assertEquals(200, response.statusCode);
        System.assertEquals(true, response.success);

        System.assertNotEquals(null, response.responseBody);
    }

	// Test Error Case 
    @isTest
    static void testAnnulerAutorisationDeSortieError() {

        Test.setMock(HttpCalloutMock.class, new VVLOGErrorMock());

        VVLOGApiCallout.RequestInput req =
            new VVLOGApiCallout.RequestInput();

        req.vin = 'VF999999999';
        req.token = 'BAD_TOKEN';
        req.eventType = 'blocage_sortie';

        List<VVLOGApiCallout.RequestInput> requests =
            new List<VVLOGApiCallout.RequestInput>{ req };

        Test.startTest();

        List<VVLOGApiCallout.ResponseOutput> responses =
            VVLOGApiCallout.annulerAutorisationDeSortie(requests);

        Test.stopTest();

        System.assertEquals(1, responses.size());

        VVLOGApiCallout.ResponseOutput response = responses[0];

        System.assertEquals(400, response.statusCode);
        System.assertEquals(false, response.success);
        System.assertEquals(
            'VIN introuvable chez VVLOG ou déjà expédié.',
            response.message
        );

        System.assertNotEquals(null, response.responseBody);
    }

    /**
     * TEST EXCEPTION
     */
    @isTest
    static void testAnnulerAutorisationDeSortieException() {

        VVLOGApiCallout.RequestInput req =
            new VVLOGApiCallout.RequestInput();

        req.vin = 'VF000000000';
        req.token = 'TOKEN_TEST';
        req.eventType = 'blocage_sortie';

        List<VVLOGApiCallout.RequestInput> requests =
            new List<VVLOGApiCallout.RequestInput>{ req };

        Test.startTest();

        // No mock => exception
        List<VVLOGApiCallout.ResponseOutput> responses =
            VVLOGApiCallout.annulerAutorisationDeSortie(requests);

        Test.stopTest();

        System.assertEquals(1, responses.size());

        VVLOGApiCallout.ResponseOutput response = responses[0];

        System.assertEquals(500, response.statusCode);
        System.assertEquals(false, response.success);
        System.assertNotEquals(null, response.responseBody);
    }
    
    @IsTest
    static void testAnnulerDepuisLWC_Annulation_Success() {

        CAC_003_Stock__c stock = [
            SELECT Id, CAC_136_Numero_de_chassis__c
            FROM CAC_003_Stock__c
            LIMIT 1
        ];

        Test.setMock(
            HttpCalloutMock.class,
            new VVLOGSuccessMock()
        );

        Test.startTest();

        VVLOGApiCallout.ResponseWrapper result =
            VVLOGApiCallout.annulerDepuisLWC(
                stock.Id,
                'annulation'
            );

        Test.stopTest();


        CAC_003_Stock__c updatedStock = [
            SELECT
                CAC_173_Sortie_autorisee__c,
                CAC_172_Site_Destination__c,
                Date_m_j_sortie_autoris_e__c
            FROM CAC_003_Stock__c
            WHERE Id = :stock.Id
        ];

        System.assertEquals(false, updatedStock.CAC_173_Sortie_autorisee__c);
        System.assertEquals(null, updatedStock.CAC_172_Site_Destination__c);
    }

    @IsTest
    static void testAnnulerDepuisLWC_BlocageSortie_Success() {

        CAC_003_Stock__c stock = [
            SELECT Id,CAC_136_Numero_de_chassis__c
            FROM CAC_003_Stock__c
            LIMIT 1
        ];

        Test.setMock(
            HttpCalloutMock.class,
            new VVLOGSuccessMock()
        );

        Test.startTest();

        VVLOGApiCallout.ResponseWrapper result =
            VVLOGApiCallout.annulerDepuisLWC(
                stock.Id,
                'blocage_sortie'
            );

        Test.stopTest();

        System.assertEquals(true, result.success);

        CAC_003_Stock__c updatedStock = [
            SELECT
                CAC_173_Sortie_autorisee__c,
                Date_m_j_sortie_autoris_e__c
            FROM CAC_003_Stock__c
            WHERE Id = :stock.Id
        ];

        System.assertEquals(false, updatedStock.CAC_173_Sortie_autorisee__c);
        System.assertEquals(null, updatedStock.Date_m_j_sortie_autoris_e__c);
    }

    @IsTest
    static void testAnnulerDepuisLWC_Exception() {

        Test.startTest();

        VVLOGApiCallout.ResponseWrapper result =
            VVLOGApiCallout.annulerDepuisLWC(
                null,
                'annulation'
            );

        Test.stopTest();

        System.assertEquals(false, result.success);
        System.assertEquals(500, result.statusCode);
    }
}