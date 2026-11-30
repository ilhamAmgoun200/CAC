@isTest
public class SimulatorPreviewer_Table_ControllerTest {


    @testSetup
    static void setupData() {
        User currentUser = [SELECT CAC_010_By_Pass_VR__c FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        
        currentUser.CAC_010_By_Pass_VR__c = true;

        update currentUser;
        
        
        Simulateur__c simulatorWithMetadata = new Simulateur__c(
            Titre__c = 'Table Simulator'
        );
        insert simulatorWithMetadata;

        Offre__c offerWithMetadata = new Offre__c(
            Simulateur__c = simulatorWithMetadata.Id,
            Active__c = true,
            Ordre_affichage__c = 1
        );
        insert offerWithMetadata;

        Sous_offre__c subOfferWithMetadata = new Sous_offre__c(
            Offre__c = offerWithMetadata.Id,
            Active__c = true,
            Conditions__c = 'Conditions table',
            Prix_vehicule_TTC__c = 20000,
            Date_fin_de_validite__c = Date.today().addDays(30)
        );
        insert subOfferWithMetadata;

        Simulateur__c simulatorWithNullMetadata = new Simulateur__c(
            Titre__c = 'Table Simulator Null Metadata'
        );
        insert simulatorWithNullMetadata;

        Offre__c offerWithNullMetadata = new Offre__c(
            Simulateur__c = simulatorWithNullMetadata.Id,
            Active__c = true,
            Ordre_affichage__c = 1
        );
        insert offerWithNullMetadata;

        Sous_offre__c subOfferWithNullMetadata = new Sous_offre__c(
            Offre__c = offerWithNullMetadata.Id,
            Active__c = true,
            Prix_vehicule_TTC__c = 18000,
            Date_fin_de_validite__c = Date.today().addDays(30)
        );
        insert subOfferWithNullMetadata;

        Product2 produit = new Product2(
            Name = 'Test Product',
            Prix_credit_gratuit__c = 25000
        );
        insert produit;

        insert new List<Bareme__c>{
            new Bareme__c(
                Sous_offre__c = subOfferWithMetadata.Id,
                Produit__c = produit.Id,
                Active__c = true,
                Taux__c = 2.5,
                Taux_DI_percent__c = 1.1,
                VR__c = 42,
                Frais_dossier_percent__c = 1.5,
                Duree_minimale__c = 24,
                Duree_maximale__c = 60,
                Minimum_Apport__c = 10,
                Maximum_Apport__c = 40,
                Duree__c = 36,
                Depot_de_garantie_DG__c = 20,
                Apport_PLM__c = 1,
                TVA__c = 20,
                Prix_vehicule_TTC__c = 20000
            ),
            new Bareme__c(
                Sous_offre__c = subOfferWithMetadata.Id,
                Produit__c = produit.Id,
                Active__c = true,
                Taux__c = 2.4,
                Taux_DI_percent__c = 1.0,
                VR__c = 40,
                Frais_dossier_percent__c = 1.2,
                Duree_minimale__c = 12,
                Duree_maximale__c = 48,
                Minimum_Apport__c = 10,
                Maximum_Apport__c = 30,
                Duree__c = 24,
                Depot_de_garantie_DG__c = 20,
                Apport_PLM__c = 1,
                TVA__c = 20,
                Prix_vehicule_TTC__c = 20000
            ),
            new Bareme__c(
                Sous_offre__c = subOfferWithMetadata.Id,
                Produit__c = produit.Id,
                Active__c = true,
                Taux__c = 2.4,
                Taux_DI_percent__c = 0.9,
                VR__c = 38,
                Frais_dossier_percent__c = 1.0,
                Duree_minimale__c = 12,
                Duree_maximale__c = 48,
                Minimum_Apport__c = 10,
                Maximum_Apport__c = 30,
                Duree__c = 24,
                Depot_de_garantie_DG__c = 20,
                Apport_PLM__c = 1,
                TVA__c = 20,
                Prix_vehicule_TTC__c = 20000
            ),
            new Bareme__c(
                Sous_offre__c = subOfferWithMetadata.Id,
                Produit__c = produit.Id,
                Active__c = true,
                Taux__c = 2.2,
                Taux_DI_percent__c = 0.8,
                VR__c = 35,
                Frais_dossier_percent__c = 0.8,
                Duree_minimale__c = 12,
                Duree_maximale__c = 36,
                Minimum_Apport__c = 5,
                Maximum_Apport__c = 20,
                Duree__c = 12,
                Depot_de_garantie_DG__c = 10,
                Apport_PLM__c = 1,
                TVA__c = 20,
                Prix_vehicule_TTC__c = 20000
            ),
            new Bareme__c(
                Sous_offre__c = subOfferWithNullMetadata.Id,
                Produit__c = produit.Id,
                Active__c = true,
                Taux__c = 2.1,
                Taux_DI_percent__c = 0.7,
                VR__c = 30,
                Frais_dossier_percent__c = 0.5,
                Duree_minimale__c = 12,
                Duree_maximale__c = 24,
                Minimum_Apport__c = 5,
                Maximum_Apport__c = 15,
                Duree__c = 18,
                Depot_de_garantie_DG__c = 15,
                Apport_PLM__c = 1,
                TVA__c = 20,
                Prix_vehicule_TTC__c = 18000
            )
        };
    }

    @isTest
    static void constructor_groups_and_sorts_pdf_rows() {
        Id subOfferId = [
            SELECT Id
            FROM Sous_offre__c
            WHERE Offre__r.Simulateur__r.Titre__c = 'Table Simulator'
            LIMIT 1
        ].Id;

        Test.setCurrentPage(Page.SimulatorPreviewer_Table);
        ApexPages.currentPage().getParameters().put('sousOffreId', String.valueOf(subOfferId));
        ApexPages.currentPage().getParameters().put('prixVehicule', '20000');
        ApexPages.currentPage().getParameters().put('validityDate', String.valueOf(Date.today()));

        Test.startTest();
        SimulatorPreviewer_Table_Controller controller = new SimulatorPreviewer_Table_Controller();
        Test.stopTest();

        System.assertEquals(20000, controller.prixVehicule);
        // System.assertEquals('https://example.test/table-logo.png', controller.logoUrl);
        System.assertEquals('Conditions table', controller.conditions);
        System.assertEquals(2, controller.loaTableDTO.size());

        SimulatorPreviewer_Table_Controller.LoaTableDTO firstGroup = controller.loaTableDTO[0];
        SimulatorPreviewer_Table_Controller.LoaTableDTO secondGroup = controller.loaTableDTO[1];

        System.assertEquals(21, firstGroup.apport);
        System.assertEquals(3, firstGroup.rowSpan);
        System.assertEquals(3, firstGroup.rows.size());
        System.assertEquals(true, firstGroup.rows[0].showApport);
        System.assertEquals(false, firstGroup.rows[1].showApport);
        System.assertEquals(false, firstGroup.rows[2].showApport);
        System.assertEquals(23, firstGroup.rows[0].durationMonths);
        System.assertEquals(23, firstGroup.rows[1].durationMonths);
        System.assertEquals(35, firstGroup.rows[2].durationMonths);

        System.assertEquals(11, secondGroup.apport);
        System.assertEquals(1, secondGroup.rowSpan);
        System.assertEquals(1, secondGroup.rows.size());
        System.assertEquals(true, secondGroup.rows[0].showApport);
        System.assertEquals(11, secondGroup.rows[0].durationMonths);
    }

    @isTest
    static void constructor_defaults_conditions_when_metadata_is_null() {
        Id subOfferId = [
            SELECT Id
            FROM Sous_offre__c
            WHERE Offre__r.Simulateur__r.Titre__c = 'Table Simulator Null Metadata'
            LIMIT 1
        ].Id;

        Test.setCurrentPage(Page.SimulatorPreviewer_Table);
        ApexPages.currentPage().getParameters().put('sousOffreId', String.valueOf(subOfferId));
        ApexPages.currentPage().getParameters().put('prixVehicule', '18000');
        ApexPages.currentPage().getParameters().put('validityDate', String.valueOf(Date.today()));

        Test.startTest();
        SimulatorPreviewer_Table_Controller controller = new SimulatorPreviewer_Table_Controller();
        Test.stopTest();

        System.assertEquals(18000, controller.prixVehicule);
        System.assertEquals(null, controller.logoUrl);
        System.assertEquals('', controller.conditions);
        System.assertEquals(1, controller.loaTableDTO.size());
    }
}