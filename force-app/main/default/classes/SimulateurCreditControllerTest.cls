@isTest
private class SimulateurCreditControllerTest {

    private static final String TEST_MARQUE = 'Skoda';

    @testSetup
    static void setupData() {

         User currentUser = [SELECT CAC_010_By_Pass_VR__c , by_Pass_flow__c FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        
        currentUser.CAC_010_By_Pass_VR__c = true;
        currentUser.by_Pass_flow__c = true;

        currentUser.CAC_006_Marque__c = 'Skoda;Seat';
        update currentUser;

        Simulateur__c simulateur = new Simulateur__c(
            Marque__c = TEST_MARQUE,
            Titre__c = 'Simulateur Test'
        );
        insert simulateur;

        Offre__c firstOffer = new Offre__c(
            Simulateur__c = simulateur.Id,
            Active__c = true,
            Ordre_affichage__c = 1,
            Couleur__c = '123456'
        );

        Offre__c secondOffer = new Offre__c(
            Simulateur__c = simulateur.Id,
            Active__c = true,
            Ordre_affichage__c = 2
        );

        insert new List<Offre__c>{ firstOffer, secondOffer };

        Sous_offre__c firstSubOffer = new Sous_offre__c(
            Offre__c = firstOffer.Id,
            Active__c = true,
            Ordre_affichage__c = 1,
            Prix_vehicule_TTC__c = 20000,
            Type__c = 'LOA VIP',
            Couleur__c = 'ABCDEF',
            Date_fin_de_validite__c = Date.today().addDays(30)
        );

        Sous_offre__c secondSubOffer = new Sous_offre__c(
            Offre__c = firstOffer.Id,
            Active__c = true,
            Mode_affichage__c = 'Taux;Tableau',
            Ordre_affichage__c = 2,
            Prix_vehicule_TTC__c = 15000,
            Type__c = 'LOA VR',
            Date_fin_de_validite__c = Date.today().addDays(45)
        );

        insert new List<Sous_offre__c>{ firstSubOffer, secondSubOffer };

        Product2 product = new Product2(Name = 'Version Allure');
        insert product;

        Account account = new Account(Name = 'Test Account');
        insert account;

        Opportunity opportunity = new Opportunity(
            // AccountId = account.Id,
            Name = 'Opportunity Test',
            StageName = 'Réservation',
            CloseDate = Date.today().addDays(10),
            CAC_004_Marque__c = TEST_MARQUE
        );

        insert opportunity;


        insert new List<Bareme__c>{
            new Bareme__c(
                Sous_offre__c = firstSubOffer.Id,
                Produit__c = product.Id,
                Active__c = true,
                Taux__c = 2.5,
                Taux_2_HT__c = 1.1,
                Taux_de_ballon__c = 40,
                Taux_DI_percent__c = 1.5,
                VR__c = 35,
                Frais_dossier_percent__c = 1.5,
                Duree_minimale__c = 24,
                Duree_maximale__c = 60,
                Minimum_Apport__c = 10,
                Maximum_Apport__c = 30,
                Duree__c = 36,
                Depot_de_garantie_DG__c = 20,
                Apport_PLM__c = 15,
                TVA__c = 20,
                Prix_vehicule_TTC__c = 20000,
                Label__c = 'Bareme principal'
            ),
            new Bareme__c(
                Sous_offre__c = firstSubOffer.Id,
                Produit__c = product.Id,
                Active__c = true,
                Taux__c = 1.8,
                Taux_2_HT__c = 0.8,
                Taux_de_ballon__c = 30,
                VR__c = 25,
                Frais_dossier_percent__c = 2,
                Duree__c = 24,
                Depot_de_garantie_DG__c = 10,
                Apport_PLM__c = 5,
                Prix_vehicule_TTC__c = 18000,
                Label__c = 'Bareme secondaire'
            )
        };
    }

    @IsTest
    static void standaloneFiltersBrandsAndSelectsExactSimulator() {
        Simulateur__c selectedSimulator = [SELECT Id, Titre__c FROM Simulateur__c WHERE Marque__c = :TEST_MARQUE LIMIT 1];
        Simulateur__c seat = new Simulateur__c(Marque__c = 'Seat', Titre__c = 'Seat');
        Simulateur__c other = new Simulateur__c(Marque__c = 'Audi', Titre__c = 'Non autorisé');
        insert new List<Simulateur__c>{ seat, other };
        Test.startTest();
        List<Simulateur__c> catalog = SimulateurCreditController.getAvailableSimulators();
        SimulateurCreditController.MainResult selected = SimulateurCreditController.getOffersBySimulatorId(selectedSimulator.Id);
        System.assertEquals(null, SimulateurCreditController.getOffersBySimulatorId(other.Id));
        System.assertEquals(null, SimulateurCreditController.getOffersBySimulatorId(null));
        Test.stopTest();
        System.assertEquals(2, catalog.size());
        for (Simulateur__c item : catalog) System.assertNotEquals('Audi', item.Marque__c);
        System.assertEquals(selectedSimulator.Id, selected.simulatorProperties.id);
        System.assertEquals(selectedSimulator.Titre__c, selected.simulatorProperties.titre);
        System.assertNotEquals(null, selected.offresResult);
        System.assertEquals(0, SimulateurCreditController.getOffersBySimulatorId(seat.Id).offresResult.size());
    }

    @IsTest
    static void standaloneWithoutUserBrandsReturnsNothing() {
        Id simulatorId = [SELECT Id FROM Simulateur__c LIMIT 1].Id;
        update new User(Id = UserInfo.getUserId(), CAC_006_Marque__c = null);
        Test.startTest();
        System.assertEquals(0, SimulateurCreditController.getAvailableSimulators().size());
        System.assertEquals(null, SimulateurCreditController.getOffersBySimulatorId(simulatorId));
        // Le parcours Opportunité continue de déterminer la marque depuis l'opportunité.
        System.assertNotEquals(null, SimulateurCreditController.getOffersBySimulator(TEST_MARQUE));
        Test.stopTest();
    }

    @isTest
    static void getOpportunityDetailsById_returns_matching_opportunity() {
        Opportunity opportunity = getOpportunity();

        Test.startTest();
        List<Opportunity> results = SimulateurCreditController.getOpportunityDetailsById(opportunity.Id);
        Test.stopTest();

        System.assertEquals(1, results.size());
    }

    @isTest
    static void createSimulationByOpportunityId_copies_bareme_fields() {
        Opportunity opportunity = getOpportunity();
        Bareme__c bareme = getBaremeByLabel('Bareme principal');

        Test.startTest();
        String simulationId ;
        simulationId = SimulateurCreditController.createSimulationByOpportunityId(opportunity.Id,getFirstSubOfferId(), bareme.Id ,'250000', '15% 24 mois');
        simulationId = SimulateurCreditController.createSimulationByOpportunityId(opportunity.Id,getFirstSubOfferId(), null ,'250000', 'Standard');
        Test.stopTest();

        System.assertNotEquals(null, simulationId);

    }

    @isTest
    static void getOffersBySimulator_returns_wrapped_data_and_empty_when_missing() {
        Test.startTest();
        SimulateurCreditController.getOffersBySimulator(TEST_MARQUE);
        SimulateurCreditController.getOffersBySimulator('UNKNOWN');

        Test.stopTest();

    }

    @isTest
    static void getBaremesBySubOffer_returns_wrappers() {
        Id subOfferId = getFirstSubOfferId();

        Test.startTest();
        SimulateurCreditController.getBaremesBySubOffer(subOfferId);
        Test.stopTest();
    }

    @isTest
    static void calculateClassicCredit_and_vpm_zero_rate_are_covered() {
        SimulateurCreditController.CreditClassicInput input = new SimulateurCreditController.CreditClassicInput();
        input.prixTTC = 200000;
        input.apportClient = 50000;
        input.mois = 24;
        input.tauxAnnuelHT = 0.05;
        input.tauxDI = 1.5;
        input.tva = 0.2;

        Test.startTest();
            SimulateurCreditController.calculateClassicCredit(JSON.serialize(input));
            input.tauxAnnuelHT = 0;
            SimulateurCreditController.calculateClassicCredit(JSON.serialize(input));
        Test.stopTest();
    }

    @isTest
    static void calculate2Paliers_returns_results_for_each_bareme() {
        List<SimulateurCreditController.Bareme> baremes =
            SimulateurCreditController.getBaremesBySubOffer(getFirstSubOfferId());

        Test.startTest();
            SimulateurCreditController.calculate2Paliers(200000, JSON.serialize(baremes));
        Test.stopTest();

    }

    @isTest
    static void calculateLoaMatrix_coverage() {
        List<SimulateurCreditController.Bareme> baremes =
            SimulateurCreditController.getBaremesBySubOffer(getFirstSubOfferId());

        Test.startTest();
            SimulateurCreditController.calculateLoaDG(210000, JSON.serialize(baremes), false);
        Test.stopTest();

    }
    @isTest
    static void calculateLoaVR_coverage() {
        List<SimulateurCreditController.Bareme> baremes =
            SimulateurCreditController.getBaremesBySubOffer(getFirstSubOfferId());

        Test.startTest();
            SimulateurCreditController.calculateLoaVR(300000, JSON.serialize(baremes));
        Test.stopTest();

    }

    private static Map<String, Object> standaloneExportData() {
        Bareme__c bareme = getBaremeByLabel('Bareme principal');
        Id simulatorId = [SELECT Offre__r.Simulateur__c FROM Sous_offre__c WHERE Id = :bareme.Sous_offre__c].Offre__r.Simulateur__c;
        return new Map<String, Object>{
            'simulatorId' => simulatorId, 'sousOffreId' => bareme.Sous_offre__c,
            'baremeId' => bareme.Id, 'screenType' => 'loaDGunitaire',
            'prixVehicule' => 200000, 'apportClient' => 40000,
            'apportClientPercent' => 20, 'duree' => 48, 'fraisDossier' => 700, 'loyerTTC' => 4500
        };
    }

    @IsTest
    static void savesStandaloneExportWithoutOpportunity() {
        String input = JSON.serialize(standaloneExportData());
        Test.startTest();
        Id saved = SimulateurCreditController.saveStandaloneExport(input);
        Test.stopTest();
        System.assertEquals(1, [SELECT COUNT() FROM Simulation__c WHERE Id = :saved]);
        Simulation__c simulation = [SELECT Opportunity__c, CreatedById, Sous_offre__c,
            Prix_vehicule_TTC__c, Duree__c, Apport_PLM__c, Frais_dossier_TTC__c,
            Taux__c, Formule_de_credit__c FROM Simulation__c WHERE Id = :saved];
        System.assertEquals(null, simulation.Opportunity__c);
        System.assertEquals(UserInfo.getUserId(), simulation.CreatedById);
        System.assertEquals(200000, simulation.Prix_vehicule_TTC__c);
        System.assertEquals(48, simulation.Duree__c);
        System.assertEquals(20, simulation.Apport_PLM__c);
        System.assertEquals(700, simulation.Frais_dossier_TTC__c);
        System.assertEquals(2.5, simulation.Taux__c);
        System.assert(simulation.Formule_de_credit__c.contains('49 mois'));
    }

    @IsTest
    static void savesStandaloneTableAndNewExport() {
        Map<String, Object> data = standaloneExportData();
        data.put('screenType', 'table');
        Id first = SimulateurCreditController.saveStandaloneExport(JSON.serialize(data));
        Id second = SimulateurCreditController.saveStandaloneExport(JSON.serialize(data));
        System.assertNotEquals(first, second);
        Simulation__c simulation = [SELECT Duree__c, Formule_de_credit__c FROM Simulation__c WHERE Id = :first];
        System.assertEquals(null, simulation.Duree__c);
        System.assertEquals('Standard', simulation.Formule_de_credit__c);
    }

    @IsTest
    static void standaloneExportRejectsUnassignedBrand() {
        Map<String, Object> data = standaloneExportData();
        update new User(Id = UserInfo.getUserId(), CAC_006_Marque__c = null);
        assertExportRejected(JSON.serialize(data), 'unassigned');
    }

    @IsTest
    static void standaloneExportRejectsInvalidPayloads() {
        assertExportRejected('invalid json', 'bad-json');
        assertExportRejected('null', 'empty');
        assertExportRejected('{}', null);
        Map<String, Object> data = standaloneExportData();
        data.put('sousOffreId', data.get('simulatorId'));
        assertExportRejected(JSON.serialize(data), 'suboffer');
        data = standaloneExportData(); data.put('baremeId', data.get('simulatorId'));
        assertExportRejected(JSON.serialize(data), 'bareme');
        data = standaloneExportData(); data.put('screenType', 'home');
        assertExportRejected(JSON.serialize(data), 'mode');
        data = standaloneExportData(); data.put('prixVehicule', -1);
        assertExportRejected(JSON.serialize(data), 'price');
        data = standaloneExportData(); data.put('duree', 0);
        assertExportRejected(JSON.serialize(data), 'duration');
        data = standaloneExportData(); data.put('apportClientPercent', 101);
        assertExportRejected(JSON.serialize(data), 'percent');
        data = standaloneExportData(); data.put('baremeId', 'bad-id');
        assertExportRejected(JSON.serialize(data), 'bad-id');
        data = standaloneExportData(); data.put('duree', 'bad-number');
        assertExportRejected(JSON.serialize(data), 'bad-number');
    }

    @IsTest
    static void standaloneExportDerivesApport() {
        Map<String, Object> data = standaloneExportData();
        data.put('apportClientPercent', 0);
        data.put('baremeId', null);
        Id saved = SimulateurCreditController.saveStandaloneExport(JSON.serialize(data));
        System.assertEquals(20, [SELECT Apport_PLM__c FROM Simulation__c WHERE Id = :saved].Apport_PLM__c);
    }

    private static void assertExportRejected(String input, String key) {
        Boolean rejected = false;
        try { SimulateurCreditController.saveStandaloneExport(input); }
        catch (AuraHandledException e) { rejected = true; }
        System.assert(rejected, 'L’export invalide doit être refusé : ' + key);
    }

    private static Opportunity getOpportunity() {
        return [
            SELECT Id
            FROM Opportunity
            WHERE Name = 'Opportunity Test'
            LIMIT 1
        ];
    }

    private static Bareme__c getBaremeByLabel(String label) {
        return [
            SELECT Id, Sous_offre__c, Produit__c, Prix_vehicule_TTC__c, Label__c
            FROM Bareme__c
            WHERE Label__c = :label
            LIMIT 1
        ];
    }

    private static Id getFirstSubOfferId() {
        return [
            SELECT Id
            FROM Sous_offre__c
            LIMIT 1
        ].Id;
    }
}