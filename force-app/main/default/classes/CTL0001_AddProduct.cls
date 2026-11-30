public with sharing class CTL0001_AddProduct {
    @AuraEnabled
    public static Void upsertProduit(List<OpportunityLineItem> items){
        try {
            User utilisateurconnecte = [SELECT id,CAC_007_TechMarque__c,CAC_005_Type__c,CAC_008_Succursale__c, Is_Concessionnaire__c
                                        FROM User
                                        WHERE id=: UserInfo.getUserId()];
            System.debug('###### succursale connected user' + utilisateurconnecte.CAC_008_Succursale__c);
            // Ramener l'ensemble des prix dérogation du produit choisi
            List<CAC_008_Derogation__c> lstderogation = [SELECT Id, 
                                                         CAC_008_Remise_N__c	, 
                                                         CAC_007_Remise_N_1__c, 
                                                         CAC_006_Remise_N_2__c, 
                                                         CAC_005_Remise_N_3__c, 
                                                         CAC_004_Remise_N_4__c, 
                                                         CAC_002_Remise_N_5__c, 
                                                         CAC_003_Remise_N_6__c, 
                                                         CAC_009_Produit__c, 
                                                         CAC_009_Produit__r.CAC_030_marque__c,
                                                         CAC_009_Produit__r.CAC_023_Prix_de_Vente_Plancher_TTC__c,
                                                         CAC_001_Succursale__c 
                                                         FROM CAC_008_Derogation__c	 
                                                         WHERE CAC_009_Produit__c = :items[0].product2Id AND CAC_001_Succursale__c = :utilisateurconnecte.CAC_008_Succursale__c];
            System.debug('###### list derogations' + lstderogation);
            
            
            for(OpportunityLineItem item : items){
                //remise par rapport qu prix publique
                Decimal remisecommercial = item.CAC_063_Remise_applique_prix_conseill_HT__c;
                System.debug('###### remisecommercial' + remisecommercial);
                item.CAC_052_Approbation_destockage__c = 0;
                item.CAC_049_Approbation_N_1__c = 0;
                item.CAC_045_Approbation_N_2__c = 0;
                item.CAC_046_Approbation_N_3__c = 0;
                item.CAC_048_Approbation_N_4__c = 0;
                item.CAC_047_Approbation_N_5__c = 0;
                
                // Recalculate Prix_de_vente_remise__c if empty
                if(item.Prix_de_vente_remise__c == null || item.Prix_de_vente_remise__c == 0) {
                    if(item.Prix_de_vente__c != null && item.CAC_054_Remise_appliqu_e_prix_public_HT__c != null) {
                        item.Prix_de_vente_remise__c = item.Prix_de_vente__c * (1 - item.CAC_054_Remise_appliqu_e_prix_public_HT__c / 100);
                    }
                }
                
                if (item.CAC_003_Destockage__c == true && utilisateurconnecte.CAC_005_Type__c == Label.Importateur) 
                {
                    if (item.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c < item.CAC_035_Prix_destockage__c)
                        item.CAC_052_Approbation_destockage__c = 1;
                }
                
                if (lstderogation[0].CAC_008_Remise_N__c != null) 
                    item.CAC_062_Remise_N__c = lstderogation[0].CAC_008_Remise_N__c;
                if (lstderogation[0].CAC_007_Remise_N_1__c != null)
                    item.CAC_056_Remise_N_1__c = lstderogation[0].CAC_007_Remise_N_1__c;
                if (lstderogation[0].CAC_006_Remise_N_2__c != null)
                    item.CAC_057_Remise_N_2__c = lstderogation[0].CAC_006_Remise_N_2__c;
                if (lstderogation[0].CAC_005_Remise_N_3__c != null)
                    item.CAC_058_Remise_N_3__c = lstderogation[0].CAC_005_Remise_N_3__c;
                if (lstderogation[0].CAC_004_Remise_N_4__c != null)
                    item.CAC_059_Remise_N_4__c = lstderogation[0].CAC_004_Remise_N_4__c;
                if (lstderogation[0].CAC_002_Remise_N_5__c != null)
                    item.CAC_060_Remise_N_5__c = lstderogation[0].CAC_002_Remise_N_5__c;
                if (lstderogation[0].CAC_003_Remise_N_6__c != null)
                    item.CAC_060_Remise_N_6__c = lstderogation[0].CAC_003_Remise_N_6__c;
                // Remise Plancher
                if (
                    item.Prix_de_vente_remise__c == null &&
                    item.Prix_de_vente__c != null &&
                    item.CAC_054_Remise_appliqu_e_prix_public_HT__c != null
                ) {
                    item.Prix_de_vente_remise__c =
                        item.Prix_de_vente__c *
                        (1 - item.CAC_054_Remise_appliqu_e_prix_public_HT__c / 100);
                }
                if(item.Prix_de_vente_remise__c != null && item.Prix_de_vente_remise__c <= lstderogation[0].CAC_009_Produit__r.CAC_023_Prix_de_Vente_Plancher_TTC__c ){                    
                    item.CAC_049_Approbation_N_1__c = 1;
                    item.CAC_045_Approbation_N_2__c = 1;
                    if(utilisateurconnecte.Is_Concessionnaire__c == false){
                        item.CAC_046_Approbation_N_3__c = 1;
                    }

                }
                else
                {
                    // Remplir les champs d'approbation
                
                    if (remisecommercial > lstderogation[0].CAC_008_Remise_N__c)
                        item.CAC_049_Approbation_N_1__c = 1;
                    
                    if (remisecommercial > lstderogation[0].CAC_007_Remise_N_1__c)
                        item.CAC_045_Approbation_N_2__c = 1;
                    
                    if (remisecommercial > lstderogation[0].CAC_006_Remise_N_2__c)
                        item.CAC_046_Approbation_N_3__c = 1;
                    
                    if (remisecommercial > lstderogation[0].CAC_005_Remise_N_3__c)
                        item.CAC_048_Approbation_N_4__c = 1;
                    
                    if (remisecommercial > lstderogation[0].CAC_004_Remise_N_4__c)
                        item.CAC_047_Approbation_N_5__c = 1;

                    }
                    
            }
            system.debug(items);
            Upsert items;
            Opportunity opportunity = [SELECT id,CAC_049_TVA_sur_DP_applicable__c FROM Opportunity WHERE Id=:items[0].opportunityId];
            opportunity.CAC_049_TVA_sur_DP_applicable__c = true;
            update new Opportunity(
                Id = opportunity.Id,
                Approbation_DM_Audi__c = utilisateurconnecte.Is_Concessionnaire__c == true
                    && lstderogation[0].CAC_009_Produit__r.CAC_030_marque__c == 'Audi' ? 1 : 0
            );
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    @AuraEnabled
    public static OpportunityLineItem getOpplineItem(String oppLineId){
        return [SELECT Id,CAC_022_Prix_public_cle_en_main_hors_DP__c,CAC_027_Droit_proportionnel__c,OpportunityId,CAC_042_Couleur_exterieure__c,CAC_042_Couleur_exterieure__r.CAC_002_Prix__c,
                Product2Id,Product2.Name,Product2.CAC_022_Prix_conseiller_TTC__c,Product2.CAC_026_Prix_public_TTC__c,Product2.CAC_014_Droit_proportionnel_appliquable__c,
                Prix_options__c,CAC_025_Prix_peinture__c,CAC_055_Derogation_inter_territoire__c,CAC_026_Prix_conseille_cle_main_hors_DP__c,CAC_021_Prix_de_vente_public_technique__c,
                CAC_035_Prix_destockage__c,CAC_003_Destockage__c,Prix_de_vente__c,
                Opportunity.Exo_DP__c,Opportunity.Exo_TVA__c,
                CAC_009_Frais_d_immatriculation__c ,
                CAC_011_Frais_de_mise_en_service_HT__c ,
                CAC_043_Garniture__c ,
                CAC_041_Options__c ,
                CAC_066_Code_options__c ,
                PricebookEntryId ,
                Discount ,
                Quantity ,
                UnitPrice ,
                CAC_023_Prix_de_vente_cle_en_main_hor_DP__c ,
                CAC_063_Remise_applique_prix_conseill_HT__c,
                CAC_054_Remise_appliqu_e_prix_public_HT__c,
                Prix_de_vente_remise__c,
                Description
                FROM OpportunityLineItem 
                WHERE id =:oppLineId];
    }
    @AuraEnabled
    public static OpportunityLineItem initOpplineItem(String stockId,String OppId){
        try {
            Decimal prixpeinture = 0;
            Decimal pricemetalisee = 0;
            Decimal prixvente = 0;
            Decimal fraisMES_HT = 0;
            Date dateaujou = Date.today();
            User utilisateurconnecte = [SELECT id,CAC_007_TechMarque__c,CAC_005_Type__c,CAC_008_Succursale__c
                                        FROM User
                                        WHERE id=: UserInfo.getUserId()];
            Opportunity opportunity = [SELECT id,Account.CAC_025_Convention__c FROM Opportunity WHERE Id=:OppId];
            CAC_003_Stock__c stock =  [SELECT id, CAC_154_PrixDestockageCleEnMain_hors_DP__c,CAC_155_Prix_options_Supplementaires__c, CAC_188_Total_promo_TTC_hors_DP_tech__c,CAC_179_Total_final_TTC_hors_DP_tech__c,CAC_152_Prix_conseill_cl_en_main_hors_DP__c,
                                       CAC_025_Code_options__c,CAC_159_Produit__r.CAC_011_Date_debut_promo__c,CAC_159_Produit__r.CAC_012_Date_fin_promo__c,
                                       CAC_159_Produit__c,CAC_159_Produit__r.CAC_014_Droit_proportionnel_appliquable__c,CAC_159_Produit__r.CAC_015_Derogation_inter_territoire__c,CAC_159_Produit__r.CAC_022_Prix_conseiller_TTC__c,
                                       CAC_159_Produit__r.CAC_018_Frais_d_immatriculation__c,CAC_159_Produit__r.CAC_026_Prix_public_TTC__c,CAC_190_Couleur_exterieure__c,CAC_189_Garniture__c,
                                       CAC_077_Distinct__c,CAC_144_Options_supplementaires__c,CAC_157_Prix_public_cle_en_main_hors_DP__c,CAC_073_Destockage__c
                                       FROM CAC_003_Stock__c WHERE id =: stockId ];
            product2 product = [SELECT Id,Name,CAC_022_Prix_conseiller_TTC__c,CAC_026_Prix_public_TTC__c,CAC_014_Droit_proportionnel_appliquable__c FROM Product2 WHERE Id =:stock.CAC_159_Produit__c];
            PricebookEntry pbe = [SELECT Id FROM PricebookEntry WHERE Product2Id =:product.Id LIMIT 1];
            
            OpportunityLineItem produitopp = new OpportunityLineItem();
            List<CAC_001_Frais_de_mise_en_service__mdt> fraisMES = [Select  Id,CAC_001_Montant_HT__c	 FROM CAC_001_Frais_de_mise_en_service__mdt WHERE CAC_002_Succursale__c = :utilisateurconnecte.CAC_008_Succursale__c LIMIT 1];
            
            if(fraisMES.size()==0)
                fraisMES = [Select Id, CAC_001_Montant_HT__c	 FROM CAC_001_Frais_de_mise_en_service__mdt WHERE CAC_002_Succursale__c = 'Default' LIMIT 1];
            
            if(fraisMES.size()>0)
                fraisMES_HT = (fraisMES.get(0).CAC_001_Montant_HT__c	).setScale(2);
            // Fin : Récupération des frais de Mise en service
            system.debug('frais de mis en service 1 '+fraisMES);
            
            produitopp.CAC_022_Prix_public_cle_en_main_hors_DP__c = stock.CAC_157_Prix_public_cle_en_main_hors_DP__c + /*Frais de MES TTC*/ (fraisMES_HT*1.2);   
            if (stock.CAC_159_Produit__r.CAC_012_Date_fin_promo__c != null && dateaujou <= stock.CAC_159_Produit__r.CAC_012_Date_fin_promo__c && stock.CAC_159_Produit__r.CAC_011_Date_debut_promo__c != null && dateaujou >= stock.CAC_159_Produit__r.CAC_011_Date_debut_promo__c && utilisateurconnecte.CAC_005_Type__c == Label.Importateur) 
            {    
                prixvente = stock.CAC_188_Total_promo_TTC_hors_DP_tech__c + /*Frais de MES TTC*/ (fraisMES_HT*1.2);   
            } 
            else 
            {
                if (opportunity.Account.CAC_025_Convention__c == false) 
                {
                    if (stock.CAC_179_Total_final_TTC_hors_DP_tech__c != null) 
                    {
                        prixvente = stock.CAC_179_Total_final_TTC_hors_DP_tech__c + /*Frais de MES TTC*/ (fraisMES_HT*1.2); 
                    }
                }
                else if (opportunity.Account.CAC_025_Convention__c == true) 
                {
                    //List<Convention__c> lstconventions = new List<Convention__c>();
                    //lstconventions = [select Id, Prixconvention__c from Convention__c where Produit__c = :stock.Vehicule__c AND Compte__c = :opportunity.AccountId AND actif__c = :true];
                    //if (lstconventions.size() > 0) 
                    //{    
                    //prixvente = lstconventions[0].Prixconvention__c; 
                    //prixvente_HelpText = 'Prix convention ('+lstconventions[0].Prixconvention__c+')';
                    //}
                }  
            }
            
            prixvente = prixvente.setScale(2);
            
            //Calcul droits proportions
            Decimal tva1 = (Decimal.ValueOf(Label.tva)) / 100;
            Decimal tvaappliquee = 1 + (tva1.setScale(2));
            Decimal montantdroitproportionnel;
            Integer cat1Min= Integer.valueOf(System.Label.DP_Categorie1Min);
            Integer cat1Max= Integer.valueOf(System.Label.DP_Categorie1Max);
            Integer cat2Max= Integer.valueOf(System.Label.DP_Categorie2Max);
            Integer cat3Max= Integer.valueOf(System.Label.DP_Categorie3Max);
            
            Integer cat1Percent= Integer.valueOf(System.Label.DP_Categorie1Percent);
            Integer cat2Percent= Integer.valueOf(System.Label.DP_Categorie2Percent);
            Integer cat3Percent= Integer.valueOf(System.Label.DP_Categorie3Percent);
            Integer cat4Percent= Integer.valueOf(System.Label.DP_Categorie4Percent);
            
            if(stock.CAC_159_Produit__r.CAC_014_Droit_proportionnel_appliquable__c)
            {
                montantdroitproportionnel = (prixvente - stock.CAC_159_Produit__r.CAC_018_Frais_d_immatriculation__c - (fraisMES_HT*1.2)) / tvaappliquee;
                
                Decimal taxedroitproportion = 0;
                if (montantdroitproportionnel >= cat3Max) 
                {
                    taxedroitproportion = cat4Percent;  
                }
                if (montantdroitproportionnel >= cat2Max && montantdroitproportionnel < cat3Max) 
                {
                    taxedroitproportion = cat3Percent;
                }
                if (montantdroitproportionnel >= cat1Max && montantdroitproportionnel < cat2Max) 
                {
                    taxedroitproportion = cat2Percent;
                }
                if (montantdroitproportionnel >= cat1Min && montantdroitproportionnel < cat1Max) 
                {
                    taxedroitproportion = cat1Percent;
                }
                if (montantdroitproportionnel < cat1Min) 
                {
                    taxedroitproportion = 0;
                }
                
                montantdroitproportionnel = (montantdroitproportionnel * taxedroitproportion) / 100;
                montantdroitproportionnel = montantdroitproportionnel.setScale(2);   
            }
            else
            {
                montantdroitproportionnel = 0;
            }
            produitopp.CAC_027_Droit_proportionnel__c = montantdroitproportionnel ;
            Decimal totalttcAvecDP = (prixvente - stock.CAC_159_Produit__r.CAC_018_Frais_d_immatriculation__c) / tvaappliquee + montantdroitproportionnel +stock.CAC_159_Produit__r.CAC_018_Frais_d_immatriculation__c+ ( (prixvente - stock.CAC_159_Produit__r.CAC_018_Frais_d_immatriculation__c) / tvaappliquee + montantdroitproportionnel) * (tvaappliquee-1);
            system.debug('totalttcAvecDP 1 '+totalttcAvecDP);
            
            //Cette var permet de ramener le prix de la couleur extérieur
            CAC_007_Couleur_exterieure__c couleur  = [SELECT Id, CAC_002_Prix__c FROM CAC_007_Couleur_exterieure__c WHERE Id = :stock.CAC_190_Couleur_exterieure__c];
            // L'ensemble de ces informations viennent du stock
            produitopp.Product2Id = stock.CAC_159_Produit__c ;
            produitopp.Product2 = product ;
            produitopp.OpportunityId = oppId;
            
            produitopp.CAC_042_Couleur_exterieure__c = stock.CAC_190_Couleur_exterieure__c;
            produitopp.CAC_042_Couleur_exterieure__r = couleur;
            produitopp.Prix_options__c = 0;
            produitopp.CAC_025_Prix_peinture__c = couleur.CAC_002_Prix__c;
            if (stock.CAC_159_Produit__r.CAC_015_Derogation_inter_territoire__c != null)
                produitopp.CAC_055_Derogation_inter_territoire__c = stock.CAC_159_Produit__r.CAC_015_Derogation_inter_territoire__c;
            if (stock.CAC_155_Prix_options_Supplementaires__c != null)
                produitopp.Prix_options__c = stock.CAC_155_Prix_options_Supplementaires__c;
            //Stocker prix conseiller
            if (stock.CAC_152_Prix_conseill_cl_en_main_hors_DP__c != null)
                produitopp.CAC_026_Prix_conseille_cle_main_hors_DP__c = stock.CAC_152_Prix_conseill_cl_en_main_hors_DP__c + /*Frais de MES TTC*/ (fraisMES_HT*1.2); 
            
            
            if (stock.CAC_073_Destockage__c == true) 
            {
                produitopp.CAC_035_Prix_destockage__c = stock.CAC_154_PrixDestockageCleEnMain_hors_DP__c + /*Frais de MES TTC*/ (fraisMES_HT*1.2);
                produitopp.CAC_003_Destockage__c = true;
                
            }
            produitopp.Prix_de_vente__c =  produitopp.Product2.CAC_026_Prix_public_TTC__c;
            produitopp.CAC_009_Frais_d_immatriculation__c = stock.CAC_159_Produit__r.CAC_018_Frais_d_immatriculation__c;
            produitopp.CAC_011_Frais_de_mise_en_service_HT__c = fraisMES_HT;
            produitopp.CAC_043_Garniture__c = stock.CAC_189_Garniture__c;
            produitopp.CAC_041_Options__c = stock.CAC_144_Options_supplementaires__c;
            produitopp.CAC_066_Code_options__c = stock.CAC_025_Code_options__c;
            produitopp.PricebookEntryId = pbe.Id;
            produitopp.Discount = 0;
            produitopp.CAC_063_Remise_applique_prix_conseill_HT__c = 0;
            produitopp.Quantity = 1;
            produitopp.UnitPrice = prixvente -  produitopp.CAC_009_Frais_d_immatriculation__c - (fraisMES_HT*1.2);
            produitopp.CAC_054_Remise_appliqu_e_prix_public_HT__c = (1-(produitopp.CAC_026_Prix_conseille_cle_main_hors_DP__c  - produitopp.CAC_009_Frais_d_immatriculation__c - (fraisMES_HT*1.2)) / (produitopp.CAC_022_Prix_public_cle_en_main_hors_DP__c  - produitopp.CAC_009_Frais_d_immatriculation__c - (fraisMES_HT*1.2))) * 100;
            produitopp.Prix_de_vente_remise__c = produitopp.Product2.CAC_026_Prix_public_TTC__c * (1- produitopp.CAC_054_Remise_appliqu_e_prix_public_HT__c/ 100);

            if(produitopp.CAC_003_Destockage__c)
            {
                produitopp.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c = produitopp.CAC_035_Prix_destockage__c;
                produitopp.CAC_054_Remise_appliqu_e_prix_public_HT__c = (1-(produitopp.CAC_035_Prix_destockage__c  - produitopp.CAC_009_Frais_d_immatriculation__c - (fraisMES_HT*1.2)) / (produitopp.CAC_022_Prix_public_cle_en_main_hors_DP__c  - produitopp.CAC_009_Frais_d_immatriculation__c - (fraisMES_HT*1.2))) * 100;
                produitopp.Prix_de_vente_remise__c = produitopp.Product2.CAC_026_Prix_public_TTC__c * (1- produitopp.CAC_054_Remise_appliqu_e_prix_public_HT__c/ 100);


            }
            else
            {
                produitopp.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c = produitopp.UnitPrice * (1- produitopp.CAC_054_Remise_appliqu_e_prix_public_HT__c/ 100) +  produitopp.CAC_009_Frais_d_immatriculation__c + (fraisMES_HT*1.2);
            }
            return produitopp;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    
}