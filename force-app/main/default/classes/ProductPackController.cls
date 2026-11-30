public without sharing class ProductPackController {
    @AuraEnabled(cacheable=true)
    public static List<String> getAssuranceModeles(String marque) {
        if (String.isBlank(marque)) return new List<String>();
        Set<String> names = new Set<String>();
        for (Assurance_Modele__c item : [SELECT Modele__c FROM Assurance_Modele__c WHERE Marque__c = :marque AND Modele__c != null]) {
            names.add(item.Modele__c);
        }
        List<String> result = new List<String>(names);
        result.sort();
        return result;
    }

    @AuraEnabled
    public static Map<String, Decimal> calculatePrimeTotale(String marque, String modele, Decimal prixVehiculeTTC) {
        if (prixVehiculeTTC == null || prixVehiculeTTC < 0) {
            throw new AuraHandledException('Le prix du véhicule doit être positif ou nul.');
        }
        if (String.isBlank(marque)) {
            throw new AuraHandledException('La marque est obligatoire pour calculer l’assurance.');
        }
        List<Assurance_Modele__c> modeles = [
            SELECT Resposabilite_Civile__c FROM Assurance_Modele__c WHERE Marque__c = :marque AND Modele__c = :modele LIMIT 1
        ];
        if (modeles.isEmpty()) {
            throw new AuraHandledException('Aucune ligne Assurance Modèle trouvée pour ce modèle.');
        }
        Decimal rc = modeles[0].Resposabilite_Civile__c ?? 0;
        Map<String, Decimal> results = new Map<String, Decimal>();
        for (Pack__c pack : [
            SELECT Name, Taux_de_prime__c, Coefficient_RC__c, Taux_EVCAT_RC__c, Taux_Taxe_RC__c, Taux_Taxe_EVCAT_RC__c, Frais_Accessoires__c, Taux_EVCAT_Pack__c, Taux_Deduction_Vehicule__c, Taux_Taxe_Pack__c, Frais_Supplementaires__c, Taux_Taxe_Frais__c, Nombre_Periodes__c
            FROM Pack__c WHERE Active__c = true ORDER BY Name, Id
        ]) {
            requireValue(pack, 'Taux_de_prime__c', false);
            requireValue(pack, 'Coefficient_RC__c', false);
            requireValue(pack, 'Taux_EVCAT_RC__c', false);
            requireValue(pack, 'Taux_Taxe_RC__c', false);
            requireValue(pack, 'Taux_Taxe_EVCAT_RC__c', false);
            requireValue(pack, 'Frais_Accessoires__c', false);
            requireValue(pack, 'Taux_EVCAT_Pack__c', false);
            requireValue(pack, 'Taux_Deduction_Vehicule__c', false);
            requireValue(pack, 'Taux_Taxe_Pack__c', false);
            requireValue(pack, 'Frais_Supplementaires__c', false);
            requireValue(pack, 'Taux_Taxe_Frais__c', false);
            requireValue(pack, 'Nombre_Periodes__c', true);
            // Les champs pourcentage stockent 3,5 pour 3,5 % : conversion en ratio.
            Decimal primeRC = rc * pack.Coefficient_RC__c;
            Decimal evcatRC = primeRC * pack.Taux_EVCAT_RC__c / 100;
            Decimal taxesRC = primeRC * pack.Taux_Taxe_RC__c / 100
                + evcatRC * pack.Taux_Taxe_EVCAT_RC__c / 100;
            Decimal totalRC = primeRC + evcatRC + taxesRC
                + (primeRC > 0 ? pack.Frais_Accessoires__c : 0);
            Decimal primePack = prixVehiculeTTC * pack.Taux_de_prime__c / 100;
            Decimal evcatPack = (primePack - prixVehiculeTTC * pack.Taux_Deduction_Vehicule__c / 100)
                * pack.Taux_EVCAT_Pack__c / 100;
            Decimal taxesPack = (primePack + evcatPack) * pack.Taux_Taxe_Pack__c / 100;
            Decimal frais = pack.Frais_Supplementaires__c * (1 + pack.Taux_Taxe_Frais__c / 100);
            results.put(pack.Name, ((totalRC + primePack + evcatPack + taxesPack + frais)
                / pack.Nombre_Periodes__c).setScale(0, RoundingMode.HALF_UP));
        }
        return results;
    }

    private static void requireValue(Pack__c pack, String fieldName, Boolean strictlyPositive) {
        Decimal value = (Decimal) pack.get(fieldName);
        if (value == null || value < 0 || (strictlyPositive && value == 0)) {
            throw new AuraHandledException('Configuration du pack « ' + pack.Name
                + ' » : renseignez une valeur ' + (strictlyPositive ? 'strictement positive' : 'positive ou nulle')
                + ' pour ' + fieldName + '.');
        }
    }
}