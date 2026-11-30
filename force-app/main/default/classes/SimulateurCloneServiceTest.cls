@isTest
private class SimulateurCloneServiceTest {

    private static final String TEST_MARQUE = 'Seat';

    
    @testSetup
    static void setupData() {

         User currentUser = [SELECT CAC_010_By_Pass_VR__c , by_Pass_flow__c FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        
        currentUser.CAC_010_By_Pass_VR__c = true;

        update currentUser;

        Simulateur__c simulateur = new Simulateur__c(
            Marque__c = TEST_MARQUE,
            Titre__c = 'Seat'
        );
        insert simulateur;

        Offre__c offer = new Offre__c(
            Simulateur__c = simulateur.Id,
            Active__c = true,
            Ordre_affichage__c = 1,
            Couleur__c = '123456'
        );


        insert offer;

        Sous_offre__c subOffer = new Sous_offre__c(
            Offre__c = offer.Id,
            Active__c = true,
            Ordre_affichage__c = 1,
            Prix_vehicule_TTC__c = 20000,
            Type__c = 'LOA VIP',
            Couleur__c = 'ABCDEF',
            Date_fin_de_validite__c = Date.today().addDays(30)
        );


        insert subOffer;


        insert new List<Bareme__c>{
            new Bareme__c(
                Sous_offre__c = subOffer.Id,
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
                Sous_offre__c = subOffer.Id,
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

    @isTest
    static void testCloneSousOffresWithBaremes() {
        Sous_offre__c sousOffre = [SELECT Id , Offre__c FROM Sous_offre__c LIMIT 1];

        List<SimulateurCloneService.CloneSubOfferRequest> requests = new List<SimulateurCloneService.CloneSubOfferRequest>();
        SimulateurCloneService.CloneSubOfferRequest request = new SimulateurCloneService.CloneSubOfferRequest();

        request.sousOffreId = sousOffre.Id;
        request.offreId = sousOffre.Offre__c;

        requests.add(request);

        Test.startTest();
        SimulateurCloneService.cloneSousOffresWithBaremes(requests);
        Test.stopTest();

        System.assertEquals(2, [SELECT COUNT() FROM Sous_offre__c WHERE Offre__c = :sousOffre.Offre__c]);
    }

    @isTest
    static void coverCloneSousOffresWithBaremes_noRequests() {
        List<SimulateurCloneService.CloneSubOfferRequest> requests = new List<SimulateurCloneService.CloneSubOfferRequest>();

        Test.startTest();
        List<SimulateurCloneService.CloneSubOfferResult> results = SimulateurCloneService.cloneSousOffresWithBaremes(requests);
        Test.stopTest();
        
    }
}