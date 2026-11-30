/**
* @File Name : CAC_024_CreateQuoteLinesFlotte.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : December 11, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 11, 2025 | Soukaina EL ABBASY  | Initial Version
**/

public class CAC_024_CreateQuoteLinesFlotte {
	
    @InvocableMethod
    public static void createQuoteLinesFlotte(List<QuoteLinesInfo> quoteInfo) {

        // ===============================
        // 1. Récupération des Opp Ids
        // ===============================
        Set<Id> oppIds = new Set<Id>();
        for (Id oppId : quoteInfo[0].oppId) {
            oppIds.add(oppId);
        }

        if (oppIds.isEmpty()) {
            return;
        }

        // ===============================
        // 2. Récupération des Quotes
        // ===============================
        List<Quote> listOfQuotes = [
            SELECT Id, QuoteNumber, Id_opportunity_product__c, Name
            FROM Quote
            WHERE OpportunityId IN :oppIds
                  AND Status = 'Validé'
                  AND RecordType.DeveloperName = 'Bon_de_commande'
        ];

        // ===============================
        // 3. Mise à jour des noms des Quotes
        // ===============================
        List<Quote> quotesToUpdate = new List<Quote>();

        for (Quote q : listOfQuotes) {
            String newName = 'Bon de commande - ' + q.QuoteNumber;

            // Update uniquement si le nom change
            if (q.Name != newName) {
                Quote qUpdate = new Quote();
                qUpdate.Id = q.Id;
                qUpdate.Name = newName;
                quotesToUpdate.add(qUpdate);
            }
        }

        if (!quotesToUpdate.isEmpty()) {
            update quotesToUpdate;
        }

        // ===============================
        // 4. Récupération des OLI
        // ===============================
        List<OpportunityLineItem> listProducts = [
            SELECT Id, Product2Id, Product2.Name,
                   CAC_042_Couleur_exterieure__r.Name,
                   CAC_043_Garniture__r.Name,
                   Quantity, CAC_041_Options__c, CAC_042_Couleur_exterieure__c,
                   CAC_043_Garniture__c, CAC_066_Code_options__c,
                   CAC_011_Frais_de_mise_en_service_HT__c,
                   CAC_027_Droit_proportionnel__c,
                   CAC_009_Frais_d_immatriculation__c,
                   CAC_054_Remise_appliqu_e_prix_public_HT__c,
                   CAC_063_Remise_applique_prix_conseill_HT__c,
                   CAC_003_Destockage__c, CAC_035_Prix_destockage__c,
                   Prix_options__c, CAC_025_Prix_peinture__c,
                   Prix_de_vente__c, UnitPrice, Prix_peinture_remis_e__c,
                   Prix_de_vente_remise__c, CAC_024_Prix_option_remise__c,
                   CAC_053_Approbation_promo__c,
                   CAC_052_Approbation_destockage__c,
                   CAC_051_Approbation_convention__c,
                   CAC_049_Approbation_N_1__c, CAC_045_Approbation_N_2__c,
                   CAC_046_Approbation_N_3__c, CAC_048_Approbation_N_4__c,
                   CAC_047_Approbation_N_5__c, PricebookEntryId,
                   CAC_026_Prix_conseille_cle_main_hors_DP__c,
                   CAC_023_Prix_de_vente_cle_en_main_hor_DP__c,
                   CAC_022_Prix_public_cle_en_main_hors_DP__c,
                   Prix_de_vente_cle_en_main__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        // Map des OLI par ID
        Map<Id, OpportunityLineItem> mapOliById = new Map<Id, OpportunityLineItem>();
        for (OpportunityLineItem oli : listProducts) {
            mapOliById.put(oli.Id, oli);
        }

        // ===============================
        // 5. Génération des QuoteLineItem
        // ===============================
        List<QuoteLineItem> qliListToInsert = new List<QuoteLineItem>();

        for (Quote q : listOfQuotes) {

            OpportunityLineItem product = mapOliById.get(q.Id_opportunity_product__c);

            if (product == null) {
                continue;
            }

            QuoteLineItem qli = new QuoteLineItem();
            qli.QuoteId = q.Id;
            qli.Product2Id = product.Product2Id;
            qli.PricebookEntryId = product.PricebookEntryId;
            qli.OpportunityLineItemId = product.Id;

            qli.CAC_001_Type__c = 'Produit';
            qli.CAC_002_Designation__c =
                product.Product2.Name + ' ' +
                (product.CAC_042_Couleur_exterieure__r != null ? product.CAC_042_Couleur_exterieure__r.Name : '') +
                ' ' +
                (product.CAC_043_Garniture__r != null ? product.CAC_043_Garniture__r.Name : '');

            qli.Quantity = product.Quantity;
            qli.CAC_041_Options__c = product.CAC_041_Options__c;
            qli.CAC_042_Couleur_exterieure__c = product.CAC_042_Couleur_exterieure__c;
            qli.CAC_043_Garniture__c = product.CAC_043_Garniture__c;
            qli.CAC_066_Code_options__c = product.CAC_066_Code_options__c;
            qli.CAC_011_Frais_de_mise_en_service_HT__c = product.CAC_011_Frais_de_mise_en_service_HT__c;
            qli.CAC_027_Droit_proportionnel__c = product.CAC_027_Droit_proportionnel__c;
            qli.CAC_009_Frais_d_immatriculation__c = product.CAC_009_Frais_d_immatriculation__c;
            qli.CAC_054_Remise_appliqu_e_prix_public_HT__c = product.CAC_054_Remise_appliqu_e_prix_public_HT__c;
            qli.CAC_063_Remise_applique_prix_conseill_HT__c = product.CAC_063_Remise_applique_prix_conseill_HT__c;
            qli.CAC_003_Destockage__c = product.CAC_003_Destockage__c;
            qli.CAC_035_Prix_destockage__c = product.CAC_035_Prix_destockage__c;
            qli.Prix_options__c = product.Prix_options__c;
            qli.CAC_025_Prix_peinture__c = product.CAC_025_Prix_peinture__c;
            qli.Prix_de_vente__c = product.Prix_de_vente__c;
            qli.UnitPrice = product.UnitPrice;
            qli.Prix_peinture_remis_e__c = product.Prix_peinture_remis_e__c;
            qli.Prix_de_vente_remise__c = product.Prix_de_vente_remise__c;
            qli.CAC_024_Prix_option_remise__c = product.CAC_024_Prix_option_remise__c;
            qli.CAC_053_Approbation_promo__c = product.CAC_053_Approbation_promo__c;
            qli.CAC_052_Approbation_destockage__c = product.CAC_052_Approbation_destockage__c;
            qli.CAC_051_Approbation_convention__c = product.CAC_051_Approbation_convention__c;
            qli.CAC_049_Approbation_N_1__c = product.CAC_049_Approbation_N_1__c;
            qli.CAC_045_Approbation_N_2__c = product.CAC_045_Approbation_N_2__c;
            qli.CAC_046_Approbation_N_3__c = product.CAC_046_Approbation_N_3__c;
            qli.CAC_048_Approbation_N_4__c = product.CAC_048_Approbation_N_4__c;
            qli.CAC_047_Approbation_N_5__c = product.CAC_047_Approbation_N_5__c;

            qli.CAC_026_Prix_conseille_cle_main_hors_DP__c = product.CAC_026_Prix_conseille_cle_main_hors_DP__c;
            qli.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c = product.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c;
            qli.CAC_022_Prix_public_cle_en_main_hors_DP__c = product.CAC_022_Prix_public_cle_en_main_hors_DP__c;
            qli.CAC_Prix_de_vente_cl_en_main__c = product.Prix_de_vente_cle_en_main__c;

            qliListToInsert.add(qli);
        }

        if (!qliListToInsert.isEmpty()) {
            insert qliListToInsert;
        }
    }


    // ===============================
    //      WRAPPER CLASS
    // ===============================
    public class QuoteLinesInfo {
        @InvocableVariable(label='Current Opportunity Id' required=true)
        public List<Id> oppId;
    }
}