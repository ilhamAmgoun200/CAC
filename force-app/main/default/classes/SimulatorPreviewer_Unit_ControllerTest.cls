@isTest
public class SimulatorPreviewer_Unit_ControllerTest {
    

    @testSetup
    static void setupData() {

        Simulateur__c simulateur = new Simulateur__c(
            Titre__c = 'Test Simulator'
        );

        insert simulateur;

        Offre__c offre = new Offre__c(
            Simulateur__c = simulateur.Id,
            Active__c = true
        );
        
        insert offre;

        Sous_offre__c sousOffre = new Sous_offre__c(
            Offre__c = offre.Id,
            Active__c = true
        );

        insert sousOffre;
    }

    @isTest
    static void testCoverage() {
        Id subOfferId = [
            SELECT Id
            FROM Sous_offre__c
            LIMIT 1
        ].Id;

         Test.setCurrentPage(Page.SimulatorPreviewer_Unit);

        Map<String, String> params = ApexPages.currentPage().getParameters();
        params.put('sousOffreId', String.valueOf(subOfferId));

        params.put('prixVehicule', '350000');
        params.put('apportClient', '50000');
        params.put('duree', '48');
        params.put('montantCredit', '300000');
        params.put('mensualite', '300000');
        params.put('fraisDossier', '300000');
        params.put('loyerTTC', '300000');
        params.put('premierLoyer', '300000');
        params.put('assuranceDI', '300000');
        params.put('validityDate', String.valueOf(Date.today()));



        Test.startTest();
        SimulatorPreviewer_Unit_Controller controller = new SimulatorPreviewer_Unit_Controller();
        Test.stopTest();

    }

}