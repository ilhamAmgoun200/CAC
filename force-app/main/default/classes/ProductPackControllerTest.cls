@IsTest
private class ProductPackControllerTest {
    @testSetup
    static void setupData() {
        insert new Assurance_Modele__c(Modele__c = 'Ibiza', Resposabilite_Civile__c = 1840);
        insert buildPack('Standard');
        Pack__c inactive = buildPack('Inactif');
        inactive.Active__c = false;
        insert inactive;
    }
    private static Pack__c buildPack(String name) {
        return new Pack__c(Name = name, Active__c = true, Taux_de_prime__c = 1.12,
            Coefficient_RC__c = 1,
            Taux_EVCAT_RC__c = 3.5,
            Taux_Taxe_RC__c = 17,
            Taux_Taxe_EVCAT_RC__c = 15.5,
            Frais_Accessoires__c = 57,
            Taux_EVCAT_Pack__c = 1.5,
            Taux_Deduction_Vehicule__c = 0.04,
            Taux_Taxe_Pack__c = 15.5,
            Frais_Supplementaires__c = 260,
            Taux_Taxe_Frais__c = 15.5,
            Nombre_Periodes__c = 12);
    }
    @IsTest
    static void calculatesAmountAndExcludesInactivePacks() {
        Test.startTest();
        Map<String, Decimal> result = ProductPackController.calculatePrimeTotale('Ibiza', 200000);
        Test.stopTest();
        System.assertEquals(1, result.size());
        System.assertEquals(434, result.get('Standard'));
    }
    @IsTest
    static void eachCoefficientIsSpecificToItsPack() {
        List<Pack__c> packs = new List<Pack__c>();
        Pack__c pCoefficient_RC = buildPack('Coefficient_RC');
        pCoefficient_RC.Coefficient_RC__c = 2;
        packs.add(pCoefficient_RC);
        Pack__c pTaux_EVCAT_RC = buildPack('Taux_EVCAT_RC');
        pTaux_EVCAT_RC.Taux_EVCAT_RC__c = 7.0;
        packs.add(pTaux_EVCAT_RC);
        Pack__c pTaux_Taxe_RC = buildPack('Taux_Taxe_RC');
        pTaux_Taxe_RC.Taux_Taxe_RC__c = 34;
        packs.add(pTaux_Taxe_RC);
        Pack__c pTaux_Taxe_EVCAT_RC = buildPack('Taux_Taxe_EVCAT_RC');
        pTaux_Taxe_EVCAT_RC.Taux_Taxe_EVCAT_RC__c = 31.0;
        packs.add(pTaux_Taxe_EVCAT_RC);
        Pack__c pFrais_Accessoires = buildPack('Frais_Accessoires');
        pFrais_Accessoires.Frais_Accessoires__c = 114;
        packs.add(pFrais_Accessoires);
        Pack__c pTaux_EVCAT_Pack = buildPack('Taux_EVCAT_Pack');
        pTaux_EVCAT_Pack.Taux_EVCAT_Pack__c = 3.0;
        packs.add(pTaux_EVCAT_Pack);
        Pack__c pTaux_Deduction_Vehicule = buildPack('Taux_Deduction_Vehicule');
        pTaux_Deduction_Vehicule.Taux_Deduction_Vehicule__c = 0.08;
        packs.add(pTaux_Deduction_Vehicule);
        Pack__c pTaux_Taxe_Pack = buildPack('Taux_Taxe_Pack');
        pTaux_Taxe_Pack.Taux_Taxe_Pack__c = 31.0;
        packs.add(pTaux_Taxe_Pack);
        Pack__c pFrais_Supplementaires = buildPack('Frais_Supplementaires');
        pFrais_Supplementaires.Frais_Supplementaires__c = 520;
        packs.add(pFrais_Supplementaires);
        Pack__c pTaux_Taxe_Frais = buildPack('Taux_Taxe_Frais');
        pTaux_Taxe_Frais.Taux_Taxe_Frais__c = 31.0;
        packs.add(pTaux_Taxe_Frais);
        Pack__c pNombre_Periodes = buildPack('Nombre_Periodes');
        pNombre_Periodes.Nombre_Periodes__c = 24;
        packs.add(pNombre_Periodes);
        insert packs;
        Test.startTest();
        Map<String, Decimal> result = ProductPackController.calculatePrimeTotale('Ibiza', 200000);
        Test.stopTest();
        System.assertEquals(620, result.get('Coefficient_RC'), 'Coefficient_RC doit être pris en compte');
        System.assertEquals(440, result.get('Taux_EVCAT_RC'), 'Taux_EVCAT_RC doit être pris en compte');
        System.assertEquals(460, result.get('Taux_Taxe_RC'), 'Taux_Taxe_RC doit être pris en compte');
        System.assertEquals(435, result.get('Taux_Taxe_EVCAT_RC'), 'Taux_Taxe_EVCAT_RC doit être pris en compte');
        System.assertEquals(439, result.get('Frais_Accessoires'), 'Frais_Accessoires doit être pris en compte');
        System.assertEquals(437, result.get('Taux_EVCAT_Pack'), 'Taux_EVCAT_Pack doit être pris en compte');
        System.assertEquals(434, result.get('Taux_Deduction_Vehicule'), 'Taux_Deduction_Vehicule doit être pris en compte');
        System.assertEquals(463, result.get('Taux_Taxe_Pack'), 'Taux_Taxe_Pack doit être pris en compte');
        System.assertEquals(459, result.get('Frais_Supplementaires'), 'Frais_Supplementaires doit être pris en compte');
        System.assertEquals(437, result.get('Taux_Taxe_Frais'), 'Taux_Taxe_Frais doit être pris en compte');
        System.assertEquals(217, result.get('Nombre_Periodes'), 'Nombre_Periodes doit être pris en compte');
    }
    @IsTest
    static void rejectsMissingCoefficientAndZeroPeriods() {
        Pack__c pack = [SELECT Id, Coefficient_RC__c FROM Pack__c WHERE Name = 'Standard'];
        Decimal original = pack.Coefficient_RC__c;
        pack.Coefficient_RC__c = null;
        update pack;
        assertCalculationFails('Ibiza', 200000);
        pack.Coefficient_RC__c = original;
        pack.Nombre_Periodes__c = 0;
        update pack;
        assertCalculationFails('Ibiza', 200000);
    }
    @IsTest
    static void defaultPercentValuesMatchOriginalCoefficients() {
        Pack__c pack = (Pack__c) Pack__c.SObjectType.newSObject(null, true);
        System.assertEquals(3.500, pack.Taux_EVCAT_RC__c, 'Valeur par défaut de Taux_EVCAT_RC');
        System.assertEquals(17.00, pack.Taux_Taxe_RC__c, 'Valeur par défaut de Taux_Taxe_RC');
        System.assertEquals(15.500, pack.Taux_Taxe_EVCAT_RC__c, 'Valeur par défaut de Taux_Taxe_EVCAT_RC');
        System.assertEquals(1.500, pack.Taux_EVCAT_Pack__c, 'Valeur par défaut de Taux_EVCAT_Pack');
        System.assertEquals(0.0400, pack.Taux_Deduction_Vehicule__c, 'Valeur par défaut de Taux_Deduction_Vehicule');
        System.assertEquals(15.500, pack.Taux_Taxe_Pack__c, 'Valeur par défaut de Taux_Taxe_Pack');
        System.assertEquals(15.500, pack.Taux_Taxe_Frais__c, 'Valeur par défaut de Taux_Taxe_Frais');
    }
    @IsTest
    static void rejectsUnknownModelAndInvalidPrice() {
        assertCalculationFails('Modèle absent', 200000);
        assertCalculationFails('Ibiza', null);
        assertCalculationFails('Ibiza', -1);
    }
    @IsTest
    static void returnsEmptyMapWithoutActivePacks() {
        List<Pack__c> packs = [SELECT Id, Active__c FROM Pack__c];
        for (Pack__c pack : packs) pack.Active__c = false;
        update packs;
        System.assertEquals(0, ProductPackController.calculatePrimeTotale('Ibiza', 200000).size());
    }
    private static void assertCalculationFails(String modele, Decimal price) {
        Boolean failed = false;
        try {
            ProductPackController.calculatePrimeTotale(modele, price);
        } catch (AuraHandledException e) {
            failed = true;
        }
        System.assert(failed, 'Une configuration ou une entrée invalide doit être signalée.');
    }
}