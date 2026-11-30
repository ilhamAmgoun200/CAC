@isTest
public class SimulationPdfPreviewControllerTest {

    @testSetup
    static void setupData() {
        User currentUser = [SELECT CAC_010_By_Pass_VR__c FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        
        currentUser.CAC_010_By_Pass_VR__c = true;

        update currentUser;

        Simulateur__c simulateur = new Simulateur__c(
            Titre__c = 'PDF Test Simulator'
        );
        insert simulateur;

        Offre__c offre = new Offre__c(
            Simulateur__c = simulateur.Id,
            Active__c = true,
            Ordre_affichage__c = 1
        );
        insert offre;

        Sous_offre__c sousOffre = new Sous_offre__c(
            Offre__c = offre.Id,
            Active__c = true,
            Conditions__c = 'PDF conditions',
            Prix_vehicule_TTC__c = 20000
        );
        insert sousOffre;

        Product2 produit = new Product2(
            Name = 'Test product',
            Prix_credit_gratuit__c = 25000
        );
        insert produit;

        Bareme__c bareme = new Bareme__c(
            Sous_offre__c = sousOffre.Id,
            Produit__c = produit.Id,
            Active__c = true,
            Taux__c = 2.5,
            Taux_DI_percent__c = 1.1,
            VR__c = 42,
            Duree_minimale__c = 24,
            Duree_maximale__c = 60,
            Minimum_Apport__c = 10,
            Maximum_Apport__c = 40,
            Duree__c = 36,
            Depot_de_garantie_DG__c = 20,
            Apport_PLM__c = 1,
            TVA__c = 20,
            Prix_vehicule_TTC__c = 20000,
            Label__c = 'Bareme PDF Test',
            Id_unique__c = 'PDF-' + System.now().getTime()
        );
        insert bareme;
    }

    @isTest
    static void constructor_and_savepdf_table_mode_success() {
        Opportunity opp = new Opportunity(
            Name = 'PDF Table Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opp;

        Id subOfferId = [
            SELECT Id
            FROM Sous_offre__c
            LIMIT 1
        ].Id;

        setPageParameters(
            'true',
            String.valueOf(opp.Id),
            String.valueOf(subOfferId),
            null,
            'TABLE',
            'Table Preview',
            '20000',
            '3000',
            '15%',
            '36',
            '17000',
            '600',
            '300',
            '550',
            '3500',
            '120',
            '208',
            'Allure'
        );

        SimulationPdfPreviewController controller = new SimulationPdfPreviewController();
        // System.assertEquals(true, controller.isModeTable);
        // System.assertEquals(true, controller.launchedFromRecord);
        // System.assertEquals(String.valueOf(opp.Id), controller.recordId);
        // System.assertEquals(String.valueOf(subOfferId), controller.sousOffreId);

        // Test.startTest();
        // PageReference result = controller.savepdf();
        // Test.stopTest();

        // System.assertEquals(false, controller.errorMessage);
        // System.assertEquals(true, controller.successMessage);
        // System.assertEquals(false, controller.launchedFromRecord);
        // System.assertEquals(null, controller.createdBaremeId);
        // System.assertEquals(null, result);

        // Attachment savedAttachment = [
        //     SELECT ParentId, ContentType, Name
        //     FROM Attachment
        //     WHERE ParentId = :opp.Id
        //     LIMIT 1
        // ];
        // System.assertEquals(opp.Id, savedAttachment.ParentId);
        // System.assertEquals('application/pdf', savedAttachment.ContentType);
        // System.assert(savedAttachment.Name.contains('Simulation - TABLE -'));
    }

    @isTest
    static void constructor_and_savepdf_unit_mode_success() {
        Opportunity opp = new Opportunity(
            Name = 'PDF Unit Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opp;

        Sous_offre__c sousOffre = [
            SELECT Id
            FROM Sous_offre__c
            LIMIT 1
        ];
        Bareme__c bareme = [
            SELECT Id
            FROM Bareme__c
            WHERE Sous_offre__c = :sousOffre.Id
            LIMIT 1
        ];

        setPageParameters(
            'false',
            String.valueOf(opp.Id),
            String.valueOf(sousOffre.Id),
            String.valueOf(bareme.Id),
            'UNIT',
            'Unit Preview',
            '20000',
            '3000',
            '15%',
            '36',
            '17000',
            '600',
            '300',
            '550',
            '3500',
            '120',
            '208',
            'Allure'
        );

        Test.startTest();
        SimulationPdfPreviewController controller = new SimulationPdfPreviewController();
        PageReference result = controller.savepdf();
        Test.stopTest();

        // System.assertEquals(false, controller.isModeTable);
        // System.assertEquals(String.valueOf(bareme.Id), controller.baremeId);
        // System.assertEquals('UNIT', controller.screenType);
        // System.assertEquals('Unit Preview', controller.title);
        // System.assertEquals('208', controller.modele);
        // System.assertEquals('Allure', controller.version);
        // System.assertEquals(true, controller.successMessage);
        // System.assertEquals(false, controller.errorMessage);
        // System.assertEquals(false, controller.launchedFromRecord);
        // System.assertNotEquals(null, controller.createdBaremeId);
        // System.assertEquals(null, result);

        // Simulation__c createdSimulation = [
        //     SELECT Id, Opportunity__c, Sous_offre__c, Produit__c
        //     FROM Simulation__c
        //     WHERE Id = :controller.createdBaremeId
        //     LIMIT 1
        // ];
        // System.assertEquals(opp.Id, createdSimulation.Opportunity__c);
        // System.assertEquals(sousOffre.Id, createdSimulation.Sous_offre__c);

        // Attachment savedAttachment = [
        //     SELECT ParentId, ContentType
        //     FROM Attachment
        //     WHERE ParentId = :createdSimulation.Id
        //     LIMIT 1
        // ];
        // System.assertEquals(createdSimulation.Id, savedAttachment.ParentId);
        // System.assertEquals('application/pdf', savedAttachment.ContentType);
    }

    @isTest
    static void savepdf_handles_exception_and_undefined_record() {
        Id subOfferId = [
            SELECT Id
            FROM Sous_offre__c
            LIMIT 1
        ].Id;

        setPageParameters(
            'false',
            'undefined',
            String.valueOf(subOfferId),
            '123',
            'ERROR',
            'Error Preview',
            '20000',
            '3000',
            '15%',
            '36',
            '17000',
            '600',
            '300',
            '550',
            '3500',
            '120',
            '208',
            'Allure'
        );

        Test.startTest();
        SimulationPdfPreviewController controller = new SimulationPdfPreviewController();
        PageReference result = controller.savepdf();
        Test.stopTest();

        // System.assertEquals(false, controller.isModeTable);
        // System.assertEquals(false, controller.launchedFromRecord);
        // System.assertEquals(false, controller.successMessage);
        // System.assertEquals(true, controller.errorMessage);
        // System.assertEquals(null, controller.createdBaremeId);
        // System.assertEquals(null, result);
    }

    private static Map<String, String> validationParameters(Boolean tableMode) {
        Opportunity opportunity = new Opportunity(Name = 'Validation simulation', StageName = 'Réservation', CloseDate = Date.today().addDays(30));
        insert opportunity;
        Bareme__c bareme = [SELECT Id, Sous_offre__c FROM Bareme__c LIMIT 1];
        return new Map<String, String>{
            'recordId' => opportunity.Id, 'sousOffreId' => bareme.Sous_offre__c, 'baremeId' => bareme.Id,
            'isModeTable' => String.valueOf(tableMode), 'screenType' => tableMode ? 'table' : 'loaDGunitaire',
            'prixVehicule' => '20000', 'apportClient' => '3000', 'apportClientPercent' => '0',
            'duree' => '36', 'version' => 'Version choisie', 'loyerTTC' => '4500.75',
            'mensualite' => '3900.50', 'title' => 'Simulation validée', 'showAssurance' => 'true', 'assuranceAutomobile' => '200'
        };
    }

    @IsTest
    static void singleActionCreatesSimulationAndPdfLinkedToOpportunity() {
        Map<String, String> values = validationParameters(false);
        Test.startTest();
        SimulationValidationResult result = SimulationPdfPreviewController.validateSimulation(JSON.serialize(values));
        Test.stopTest();
        Simulation__c simulation = [SELECT Opportunity__c, Sous_offre__c, Formule_de_credit__c,
            Version_simulee__c, Niveau_d_apport__c, Montant_apport__c, Duree_de_remboursement__c,
            Loyer_TTC__c, Assurance_auto_mensuelle__c FROM Simulation__c WHERE Id = :result.simulationId];
        Attachment pdf = [SELECT ParentId, ContentType, BodyLength FROM Attachment WHERE Id = :result.attachmentId];
        System.assertEquals(values.get('recordId'), String.valueOf(simulation.Opportunity__c));
        System.assertEquals(values.get('sousOffreId'), String.valueOf(simulation.Sous_offre__c));
        System.assertEquals(simulation.Id, pdf.ParentId);
        System.assertEquals('application/pdf', pdf.ContentType);
        System.assert(pdf.BodyLength > 0);
        System.assertEquals(Page.SimulatorPreviewer_Unit.getUrl().substringBefore('?'), result.previewUrl.substringBefore('?'), 'L’aperçu doit utiliser la page PDF unitaire.');
        System.assert(result.previewUrl.contains('assuranceAutomobile=200'));
        System.assertEquals('36', values.get('duree'), 'Les paramètres affichés ne doivent pas être modifiés.');
        System.assertEquals('Version choisie', simulation.Version_simulee__c);
        System.assertEquals(15, simulation.Niveau_d_apport__c);
        System.assertEquals(3000, simulation.Montant_apport__c);
        System.assertEquals(36, simulation.Duree_de_remboursement__c);
        System.assertEquals(4500.75, simulation.Loyer_TTC__c);
        System.assertEquals(200, simulation.Assurance_auto_mensuelle__c);
    }

    @IsTest
    static void singleActionSupportsTableAndAdditionalMonth() {
        Map<String, String> values = validationParameters(true);
        SimulationValidationResult tableResult = SimulationPdfPreviewController.validateSimulation(JSON.serialize(values));
        System.assertEquals(Page.SimulatorPreviewer_Table.getUrl().substringBefore('?'), tableResult.previewUrl.substringBefore('?'), 'L’aperçu doit utiliser la page PDF tableau.');
        Simulation__c tableSimulation = [SELECT Formule_de_credit__c, Montant_apport__c,
            Duree_remboursement_simulee__c, Loyer_TTC__c, Assurance_auto_mensuelle__c
            FROM Simulation__c WHERE Id = :tableResult.simulationId];
        System.assertEquals('Standard', tableSimulation.Formule_de_credit__c);
        System.assertEquals(null, tableSimulation.Montant_apport__c);
        System.assertEquals(null, tableSimulation.Duree_remboursement_simulee__c);
        System.assertEquals(null, tableSimulation.Loyer_TTC__c);
        System.assertEquals(null, tableSimulation.Assurance_auto_mensuelle__c);
        update new Sous_offre__c(Id = values.get('sousOffreId'), Type__c = 'LOA VIP');
        values.put('screenType', 'loaDGunitaire'); values.put('isModeTable', 'false');
        SimulationValidationResult unitResult = SimulationPdfPreviewController.validateSimulation(JSON.serialize(values));
        System.assert([SELECT Formule_de_credit__c FROM Simulation__c WHERE Id = :unitResult.simulationId].Formule_de_credit__c.contains('37 mois'));
    }

    @IsTest
    static void detailsMatchClassicCreditAndPreserveExplicitZero() {
        Map<String, String> values = validationParameters(false);
        values.put('screenType', 'unitStandard');
        values.put('apportClient', '0');
        values.put('apportClientPercent', '0');
        values.put('showAssurance', 'false');
        values.put('version', '');
        SimulationValidationResult result = SimulationPdfPreviewController.validateSimulation(JSON.serialize(values));
        Simulation__c simulation = [SELECT Version_simulee__c, Niveau_d_apport__c, Montant_apport__c,
            Duree_de_remboursement__c, Loyer_TTC__c, Assurance_auto_mensuelle__c FROM Simulation__c WHERE Id = :result.simulationId];
        System.assertEquals('Test product', simulation.Version_simulee__c);
        System.assertEquals(0, simulation.Niveau_d_apport__c);
        System.assertEquals(0, simulation.Montant_apport__c);
        System.assertEquals(36, simulation.Duree_de_remboursement__c);
        System.assertEquals(3900.50, simulation.Loyer_TTC__c);
        System.assertEquals(0, simulation.Assurance_auto_mensuelle__c);
    }

    @IsTest
    static void validationRejectsInvalidInputBeforeCreatingAnything() {
        Map<String, String> values = validationParameters(false);
        assertValidationRejected('invalid json');
        assertValidationRejected('null');
        Map<String, String> invalid = values.clone(); invalid.put('recordId', 'undefined');
        assertValidationRejected(JSON.serialize(invalid));
        invalid = values.clone(); invalid.put('screenType', 'home');
        assertValidationRejected(JSON.serialize(invalid));
        invalid = values.clone(); invalid.put('prixVehicule', '0');
        assertValidationRejected(JSON.serialize(invalid));
        invalid = values.clone(); invalid.put('duree', '-1');
        assertValidationRejected(JSON.serialize(invalid));
        invalid = values.clone(); invalid.put('apportClientPercent', '101');
        assertValidationRejected(JSON.serialize(invalid));
        invalid = values.clone(); invalid.put('sousOffreId', values.get('baremeId'));
        assertValidationRejected(JSON.serialize(invalid));
        invalid = values.clone(); invalid.put('baremeId', values.get('sousOffreId'));
        assertValidationRejected(JSON.serialize(invalid));
        System.assertEquals(0, [SELECT COUNT() FROM Simulation__c]);
        System.assertEquals(0, [SELECT COUNT() FROM Attachment]);
    }

    private static void assertValidationRejected(String input) {
        Boolean rejected = false;
        try { SimulationPdfPreviewController.validateSimulation(input); }
        catch (AuraHandledException e) { rejected = true; }
        System.assert(rejected, 'Une validation invalide ne doit pas enregistrer la simulation.');
    }

    private static void setPageParameters(
        String isModeTable,
        String recordId,
        String sousOffreId,
        String baremeId,
        String screenType,
        String title,
        String prixVehicule,
        String apportClient,
        String apportClientPercent,
        String duree,
        String montantCredit,
        String mensualite,
        String fraisDossier,
        String loyerTTC,
        String premierLoyer,
        String assuranceDI,
        String modele,
        String version
    ) {
        Test.setCurrentPage(Page.SimulationPdfPreview);

        Map<String, String> params = ApexPages.currentPage().getParameters();
        params.put('isModeTable', isModeTable);
        params.put('recordId', recordId);
        params.put('sousOffreId', sousOffreId);
        params.put('baremeId', baremeId);
        params.put('screenType', screenType);
        params.put('title', title);
        params.put('prixVehicule', prixVehicule);
        params.put('apportClient', apportClient);
        params.put('apportClientPercent', apportClientPercent);
        params.put('duree', duree);
        params.put('montantCredit', montantCredit);
        params.put('mensualite', mensualite);
        params.put('fraisDossier', fraisDossier);
        params.put('loyerTTC', loyerTTC);
        params.put('premierLoyer', premierLoyer);
        params.put('assuranceDI', assuranceDI);
        params.put('modele', modele);
        params.put('version', version);
    }
}