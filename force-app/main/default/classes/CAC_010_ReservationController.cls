public with sharing  class CAC_010_ReservationController {


    @InvocableMethod
    public static List<ResultResevationWrapper> getChassisDisponibles(List<ReservationInfoWrapper> reservationInfo) {

        // get connected user
        User utilisateurconnecte = [SELECT id, CAC_008_Succursale__c, CAC_005_Type__c, CAC_011_Permissions__c FROM User WHERE id = :UserInfo.getUserId()];

        // get opportunity product
        OpportunityLineItem  oppProduct = [SELECT Id, CAC_083_Distinct__c, CAC_003_Destockage__c FROM OpportunityLineItem WHERE Id = :reservationInfo[0].oppProductId LIMIT 1 ];

        List<ResultResevationWrapper> finalResult = new List<ResultResevationWrapper>();

        //check reservation type
        //*** Normale ****//
        List<CAC_003_Stock__c> monStock = new List<CAC_003_Stock__c>();
        List<CAC_003_Stock__c> stockdepotcentrale = new List<CAC_003_Stock__c>();
        List<CAC_003_Stock__c> arrivagedepotcentrale = new List<CAC_003_Stock__c>();
        List<CAC_003_Stock__c> stockAutre = new List<CAC_003_Stock__c>();
        if(reservationInfo[0].reservationType == 'Vente Normale'){

            /*********************************************** Mon Stock ***********************************************/
            
            List<CAC_003_Stock__c> monStockSortdateEntree = new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> monStockSortdatearrivageconfirmee = new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> monStockSortdatearrivageestimee = new List<CAC_003_Stock__c>();
            

            //List triées par date entree en stock
            monStockSortdateEntree = [select Id , CAC_058_Date_de_reservation__c, CAC_031_Commercial__c, CAC_143_Opportunite__c, CAC_032_Compte__c,  CAC_097_Etat__c,  CAC_037_Date_commande_vehicule__c		, 
                                        CAC_135_Numero_commission__c, CAC_136_Numero_de_chassis__c, CAC_176_Statut__c,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                        CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c,
                                        CAC_159_Produit__r.Name, CAC_110_Localisation__c, CAC_111_Quota__c, CAC_Quota_Commercial__c from CAC_003_Stock__c  where CAC_110_Localisation__c = :utilisateurconnecte.CAC_008_Succursale__c
                                                AND CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c
                                                        AND  CAC_097_Etat__c = :Label.EtatDisponible AND  CAC_107_Immobilise__c = :false AND  CAC_068_Date_d_entree_en_stock__c != :null
                                                                AND  CAC_028_Commande_speciale__c = :false 
                                                                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                                                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                                                        order by  CAC_068_Date_d_entree_en_stock__c  ASC  ];
            //List triées par date d'arrivage confirmée
            monStockSortdatearrivageconfirmee = [select Id , CAC_058_Date_de_reservation__c, CAC_031_Commercial__c, CAC_143_Opportunite__c, CAC_032_Compte__c,  CAC_097_Etat__c,  CAC_037_Date_commande_vehicule__c	, CAC_135_Numero_commission__c, CAC_136_Numero_de_chassis__c, CAC_176_Statut__c,
                                                CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                                CAC_159_Produit__r.Name, CAC_110_Localisation__c, CAC_111_Quota__c, CAC_Quota_Commercial__c from CAC_003_Stock__c  where CAC_110_Localisation__c = :utilisateurconnecte.CAC_008_Succursale__c
                                                        AND CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c
                                                                AND  CAC_097_Etat__c = :Label.EtatDisponible AND  CAC_107_Immobilise__c = :false AND  CAC_066_Date_d_arrivage_confirmee__c	 != :null
                                                                        AND  CAC_028_Commande_speciale__c = :false 
                                                                                AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                                                                AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                                                                order by  CAC_066_Date_d_arrivage_confirmee__c	  ASC  ];
            //List triées par  Date d'arrivage estimée	
            monStockSortdatearrivageestimee = [select Id , CAC_058_Date_de_reservation__c, CAC_031_Commercial__c, CAC_143_Opportunite__c, CAC_032_Compte__c,  CAC_097_Etat__c,  CAC_037_Date_commande_vehicule__c, CAC_135_Numero_commission__c, CAC_136_Numero_de_chassis__c, CAC_176_Statut__c,
                                                CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                                CAC_159_Produit__r.Name, CAC_110_Localisation__c, CAC_111_Quota__c, CAC_Quota_Commercial__c from CAC_003_Stock__c  where CAC_110_Localisation__c = :utilisateurconnecte.CAC_008_Succursale__c
                                                        AND CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c  AND  CAC_097_Etat__c = :Label.EtatDisponible AND  CAC_107_Immobilise__c = :false AND  CAC_067_Date_d_arrivage_estimee__c	 != :null
                                                                AND  CAC_028_Commande_speciale__c = :false 
                                                                        AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                                                        AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                                                        order by  CAC_067_Date_d_arrivage_estimee__c	  ASC  ];
            
            if (monStockSortdateEntree.size() > 0) 
            {
                monStock.Add(customSortByQuotaCommercial(monStockSortdateEntree)[0]);
            } 
            else 
            {
                if (monStockSortdatearrivageconfirmee.size() > 0) 
                {
                    monStock.Add(customSortByQuotaCommercial(monStockSortdatearrivageconfirmee)[0]);
                } 
                else 
                {
                    if (monStockSortdatearrivageestimee.size() > 0)
                        monStock.Add(customSortByQuotaCommercial(monStockSortdatearrivageestimee)[0]);
                }
            }
            
            /*********************************************** Stock Depot 'Statut == Stock' ***********************************************/

            String ensembledepots = Label.DepotCentrale;
            list <string> lstdepots = ensembledepots.split(';');

             List<CAC_003_Stock__c>	lstdepotcentraleSortdateEntree = new  List<CAC_003_Stock__c>();
             List<CAC_003_Stock__c>	lstdepotcentraleSortdatearrivageconfirmee = new  List<CAC_003_Stock__c>();
             List<CAC_003_Stock__c>		 lstdepotcentraleSortdatearrivageestimee = new  List<CAC_003_Stock__c>();
            //List triées par date entree en stock
            lstdepotcentraleSortdateEntree = [select Id , CAC_068_Date_d_entree_en_stock__c , CAC_066_Date_d_arrivage_confirmee__c , CAC_067_Date_d_arrivage_estimee__c, Name, CAC_058_Date_de_reservation__c, CAC_031_Commercial__c, CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                                CAC_097_Etat__c, CAC_143_Opportunite__c, CAC_032_Compte__c, CAC_037_Date_commande_vehicule__c, CAC_135_Numero_commission__c, CAC_136_Numero_de_chassis__c, CAC_176_Statut__c, CAC_110_Localisation__c ,
                                                CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c
                                                where  CAC_077_Distinct__c = :oppProduct.CAC_083_Distinct__c  AND CAC_097_Etat__c = :Label.EtatDisponible AND  CAC_107_Immobilise__c = :false AND CAC_110_Localisation__c IN:lstdepots AND
                                                        CAC_098_Etat_concessionnaire_Succursale__c != :Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Aconsigner 
                                                        AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Facture AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Consigne AND CAC_068_Date_d_entree_en_stock__c != :null
                                                        AND CAC_028_Commande_speciale__c = :false AND CAC_176_Statut__c = 'Stock'
                                                            AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                                            AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                                                order by CAC_068_Date_d_entree_en_stock__c ASC  ];
            //List triées par date d'arrivage confirmée
            lstdepotcentraleSortdatearrivageconfirmee = [select Id , CAC_068_Date_d_entree_en_stock__c , CAC_066_Date_d_arrivage_confirmee__c , CAC_067_Date_d_arrivage_estimee__c, Name, CAC_058_Date_de_reservation__c, CAC_031_Commercial__c, 
                                    CAC_097_Etat__c, CAC_143_Opportunite__c, CAC_032_Compte__c, CAC_037_Date_commande_vehicule__c, CAC_135_Numero_commission__c, CAC_136_Numero_de_chassis__c, CAC_176_Statut__c, CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                    CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c
                                    where  CAC_077_Distinct__c = :oppProduct.CAC_083_Distinct__c  AND CAC_097_Etat__c = :Label.EtatDisponible AND  CAC_107_Immobilise__c = :false AND CAC_110_Localisation__c IN:lstdepots AND
                                    CAC_098_Etat_concessionnaire_Succursale__c != :Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Aconsigner 
                                    AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Facture AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Consigne AND CAC_066_Date_d_arrivage_confirmee__c != :null
                                    AND CAC_028_Commande_speciale__c = :false AND CAC_176_Statut__c = 'Stock'
                                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                    order by CAC_066_Date_d_arrivage_confirmee__c  ASC  ];
            //List triées par CAC_067_Date_d_arrivage_estimee__c
            lstdepotcentraleSortdatearrivageestimee = [select Id , CAC_068_Date_d_entree_en_stock__c , CAC_066_Date_d_arrivage_confirmee__c , CAC_067_Date_d_arrivage_estimee__c, Name, CAC_058_Date_de_reservation__c, CAC_031_Commercial__c, 
            CAC_097_Etat__c, CAC_143_Opportunite__c, CAC_032_Compte__c, CAC_037_Date_commande_vehicule__c, CAC_135_Numero_commission__c, CAC_136_Numero_de_chassis__c, CAC_176_Statut__c, CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                    CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c
                    where  CAC_077_Distinct__c = :oppProduct.CAC_083_Distinct__c  AND CAC_097_Etat__c = :Label.EtatDisponible AND  CAC_107_Immobilise__c = :false AND CAC_110_Localisation__c IN:lstdepots AND
                                        CAC_098_Etat_concessionnaire_Succursale__c != :Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Aconsigner AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Facture AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Consigne AND CAC_067_Date_d_arrivage_estimee__c != :null
                                        AND CAC_028_Commande_speciale__c = :false AND CAC_176_Statut__c = 'Stock'
                                        AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                        AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                        order by CAC_067_Date_d_arrivage_estimee__c ASC  ];
            

            if (lstdepotcentraleSortdateEntree.size() > 0) 
            {
                stockdepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleSortdateEntree)[0]);

            } 
            else 
            {
                if (lstdepotcentraleSortdatearrivageconfirmee.size() > 0) 
                {
                    stockdepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleSortdatearrivageconfirmee)[0]);
                } 
                else 
                {
                    if (lstdepotcentraleSortdatearrivageestimee.size() > 0)
                        stockdepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleSortdatearrivageestimee)[0]);
                }

            }
            /*********************************************** Stock Depot 'Statut == Arrivage' ***********************************************/

             List<CAC_003_Stock__c>	lstdepotcentraleArrivageSortdateEntree = new  List<CAC_003_Stock__c>();
             List<CAC_003_Stock__c>	lstdepotcentraleArrivageSortdatearrivageconfirmee = new  List<CAC_003_Stock__c>();
             List<CAC_003_Stock__c>		 lstdepotcentraleArrivageSortdatearrivageestimee = new  List<CAC_003_Stock__c>();
            //List triées par date entree en stock
            lstdepotcentraleArrivageSortdateEntree = [select Id , CAC_068_Date_d_entree_en_stock__c , CAC_066_Date_d_arrivage_confirmee__c , CAC_067_Date_d_arrivage_estimee__c, Name, CAC_058_Date_de_reservation__c, CAC_031_Commercial__c, CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                                CAC_097_Etat__c, CAC_143_Opportunite__c, CAC_032_Compte__c, CAC_037_Date_commande_vehicule__c, CAC_135_Numero_commission__c, CAC_136_Numero_de_chassis__c, CAC_176_Statut__c, CAC_110_Localisation__c ,
                                                CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c
                                                where  CAC_077_Distinct__c = :oppProduct.CAC_083_Distinct__c  AND CAC_097_Etat__c = :Label.EtatDisponible AND  CAC_107_Immobilise__c = :false AND CAC_110_Localisation__c IN:lstdepots AND
                                                        CAC_098_Etat_concessionnaire_Succursale__c != :Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Aconsigner 
                                                        AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Facture AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Consigne AND CAC_068_Date_d_entree_en_stock__c != :null
                                                        AND CAC_028_Commande_speciale__c = :false AND CAC_176_Statut__c = 'En arrivage'
                                                            AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                                            AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                                                order by CAC_068_Date_d_entree_en_stock__c ASC  ];
            //List triées par date d'arrivage confirmée
            lstdepotcentraleArrivageSortdatearrivageconfirmee = [select Id , CAC_068_Date_d_entree_en_stock__c , CAC_066_Date_d_arrivage_confirmee__c , CAC_067_Date_d_arrivage_estimee__c, Name, CAC_058_Date_de_reservation__c, CAC_031_Commercial__c, 
                                    CAC_097_Etat__c, CAC_143_Opportunite__c, CAC_032_Compte__c, CAC_037_Date_commande_vehicule__c, CAC_135_Numero_commission__c, CAC_136_Numero_de_chassis__c, CAC_176_Statut__c, CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                    CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c
                                    where  CAC_077_Distinct__c = :oppProduct.CAC_083_Distinct__c  AND CAC_097_Etat__c = :Label.EtatDisponible AND  CAC_107_Immobilise__c = :false AND CAC_110_Localisation__c IN:lstdepots AND
                                    CAC_098_Etat_concessionnaire_Succursale__c != :Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Aconsigner 
                                    AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Facture AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Consigne AND CAC_066_Date_d_arrivage_confirmee__c != :null
                                    AND CAC_028_Commande_speciale__c = :false AND CAC_176_Statut__c = 'En arrivage'
                                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                    order by CAC_066_Date_d_arrivage_confirmee__c  ASC  ];
            //List triées par CAC_067_Date_d_arrivage_estimee__c
            lstdepotcentraleArrivageSortdatearrivageestimee = [select Id , CAC_068_Date_d_entree_en_stock__c , CAC_066_Date_d_arrivage_confirmee__c , CAC_067_Date_d_arrivage_estimee__c, Name, CAC_058_Date_de_reservation__c, CAC_031_Commercial__c, 
            CAC_097_Etat__c, CAC_143_Opportunite__c, CAC_032_Compte__c, CAC_037_Date_commande_vehicule__c, CAC_135_Numero_commission__c, CAC_136_Numero_de_chassis__c, CAC_176_Statut__c, CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                    CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c
                    where  CAC_077_Distinct__c = :oppProduct.CAC_083_Distinct__c  AND CAC_097_Etat__c = :Label.EtatDisponible AND  CAC_107_Immobilise__c = :false AND CAC_110_Localisation__c IN:lstdepots AND
                                        CAC_098_Etat_concessionnaire_Succursale__c != :Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Aconsigner AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Facture AND CAC_098_Etat_concessionnaire_Succursale__c != :Label.Consigne AND CAC_067_Date_d_arrivage_estimee__c != :null
                                        AND CAC_028_Commande_speciale__c = :false AND CAC_176_Statut__c = 'En arrivage'
                                        AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                        AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                        order by CAC_067_Date_d_arrivage_estimee__c ASC  ];
            

            if (lstdepotcentraleArrivageSortdateEntree.size() > 0) 
            {
                arrivagedepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleArrivageSortdateEntree)[0]);

            } 
            else 
            {
                if (lstdepotcentraleArrivageSortdatearrivageconfirmee.size() > 0) 
                {
                    arrivagedepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleArrivageSortdatearrivageconfirmee)[0]);
                } 
                else 
                {
                    if (lstdepotcentraleArrivageSortdatearrivageestimee.size() > 0)
                        arrivagedepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleArrivageSortdatearrivageestimee)[0]);
                }

            }
            /*********************************************** Stock Autre Succursale ***********************************************/

            stockAutre = [select Id , CAC_097_Etat__c, CAC_031_Commercial__c, CAC_037_Date_commande_vehicule__c, CAC_135_Numero_commission__c, CAC_136_Numero_de_chassis__c, CAC_176_Statut__c, CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                            CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c
                            where CAC_110_Localisation__c != :utilisateurconnecte.CAC_008_Succursale__c AND CAC_110_Localisation__c NOT IN:lstdepots
                            AND CAC_077_Distinct__c = :oppProduct.CAC_083_Distinct__c
                                            AND CAC_097_Etat__c = :Label.EtatDisponible 
                                                AND  CAC_107_Immobilise__c = :false 
                                                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                                        order by CAC_068_Date_d_entree_en_stock__c  ASC];


            finalResult.add(new ResultResevationWrapper(monStock, stockdepotcentrale, arrivagedepotcentrale, stockAutre));
           
        }
        else if (reservationInfo[0].reservationType == 'Commande Spéciale'){

            /*********************************************** Mon Stock ***********************************************/
            List<CAC_003_Stock__c> monStockSortdateEntree=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> monStockSortdatearrivageconfirmee=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> monStockSortdatearrivageestimee=new List<CAC_003_Stock__c>();
                
            //List triées par date entree en stock
            monStockSortdateEntree=[select Id ,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_097_Etat__c,CAC_037_Date_commande_vehicule__c,
                                CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,
                                CAC_159_Produit__r.Name,CAC_110_Localisation__c, CAC_Quota_Commercial__c from CAC_003_Stock__c  where CAC_110_Localisation__c=:utilisateurconnecte.CAC_008_Succursale__c  
                                AND CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c
                                AND CAC_097_Etat__c=:Label.EtatDisponible AND CAC_107_Immobilise__c=:false AND CAC_068_Date_d_entree_en_stock__c!= :null 
                                AND CAC_028_Commande_speciale__c=:true
                                AND CAC_031_Commercial__c=:utilisateurconnecte.Id
                                AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                order by CAC_068_Date_d_entree_en_stock__c  ASC  ];
            //List triées par date d'arrivage confirmée
            monStockSortdatearrivageconfirmee=[select Id ,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_097_Etat__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,
                                CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                CAC_159_Produit__r.Name,CAC_110_Localisation__c, CAC_Quota_Commercial__c from CAC_003_Stock__c  where CAC_110_Localisation__c=:utilisateurconnecte.CAC_008_Succursale__c  
                                AND CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c
                                AND CAC_097_Etat__c=:Label.EtatDisponible AND CAC_107_Immobilise__c=:false AND CAC_066_Date_d_arrivage_confirmee__c!= :null
                                AND CAC_028_Commande_speciale__c=:true
                                AND CAC_031_Commercial__c=:utilisateurconnecte.Id
                                AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                order by CAC_066_Date_d_arrivage_confirmee__c  ASC  ];
                                
            //List triées par CAC_067_Date_d_arrivage_estimee__c 
            monStockSortdatearrivageestimee=[select Id ,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_097_Etat__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,
                                CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                CAC_159_Produit__r.Name,CAC_110_Localisation__c, CAC_Quota_Commercial__c from CAC_003_Stock__c  where CAC_110_Localisation__c=:utilisateurconnecte.CAC_008_Succursale__c  
                                AND CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND CAC_107_Immobilise__c=:false AND CAC_067_Date_d_arrivage_estimee__c!= :null
                                AND CAC_028_Commande_speciale__c=:true
                                AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                AND CAC_031_Commercial__c=:utilisateurconnecte.Id
                                order by CAC_067_Date_d_arrivage_estimee__c  ASC  ];

            if(monStockSortdateEntree.size()>0)
            {
                monStock.Add(customSortByQuotaCommercial(monStockSortdateEntree)[0]);

            }
            else 
            {
            if(monStockSortdatearrivageconfirmee.size()>0)
                {
                    monStock.Add(customSortByQuotaCommercial(monStockSortdatearrivageconfirmee)[0]);
                }
                else 
                {
                if(monStockSortdatearrivageestimee.size()>0)
                    monStock.Add(customSortByQuotaCommercial(monStockSortdatearrivageestimee)[0]);
                
                }
            
            }

            /*********************************************** Stock Depot 'Statut = Stock ' ***********************************************/
            String ensembledepots=Label.DepotCentrale;
            list <string> lstdepots = ensembledepots.split(';');
            
            List<CAC_003_Stock__c> lstdepotcentraleSortdateEntree=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> lstdepotcentraleSortdatearrivageconfirmee=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> lstdepotcentraleSortdatearrivageestimee=new List<CAC_003_Stock__c>();
            //List triées par date entree en stock
            lstdepotcentraleSortdateEntree=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,CAC_143_Opportunite__c,
                                        CAC_032_Compte__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                        CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                                        where  CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                                        CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_068_Date_d_entree_en_stock__c != :null 
                                        AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture
                                        AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne
                                        AND CAC_028_Commande_speciale__c=:true AND CAC_176_Statut__c = 'Stock'
                                        AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                        AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                        AND CAC_031_Commercial__c=:utilisateurconnecte.Id
                                        order by CAC_068_Date_d_entree_en_stock__c ASC  ];
            //List triées par date d'arrivage confirmée
            lstdepotcentraleSortdatearrivageconfirmee=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,CAC_143_Opportunite__c,CAC_032_Compte__c,
                    CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                    CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                    where  CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                    CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_066_Date_d_arrivage_confirmee__c != :null 
                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture
                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne AND CAC_176_Statut__c = 'Stock'
                    AND CAC_028_Commande_speciale__c=:true
                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                    AND CAC_031_Commercial__c=:utilisateurconnecte.Id
                    order by CAC_066_Date_d_arrivage_confirmee__c  ASC  ];
            //List triées par CAC_067_Date_d_arrivage_estimee__c 
            lstdepotcentraleSortdatearrivageestimee=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,CAC_143_Opportunite__c,CAC_032_Compte__c,
                CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c , CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                    CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                    where  CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c AND CAC_098_Etat_concessionnaire_Succursale__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                    CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_097_Etat__c!=:Label.Aconsigner AND CAC_067_Date_d_arrivage_estimee__c != :null 
                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture
                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne AND CAC_176_Statut__c = 'Stock'
                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                    AND CAC_028_Commande_speciale__c=:true
                    AND CAC_031_Commercial__c=:utilisateurconnecte.Id
                    order by CAC_067_Date_d_arrivage_estimee__c ASC  ];
            if(lstdepotcentraleSortdateEntree.size()>0)
            {
                stockdepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleSortdateEntree)[0]);
            }
            else 
            {
            if(lstdepotcentraleSortdatearrivageconfirmee.size()>0)
                {
                    stockdepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleSortdatearrivageconfirmee)[0]);
                }
                else 
                {
                if(lstdepotcentraleSortdatearrivageestimee.size()>0)
                    stockdepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleSortdatearrivageestimee)[0]);
                
                }
            
            }
            
            
            /*********************************************** Stock Depot 'Statut == Arrivage' ***********************************************/
           
            List<CAC_003_Stock__c> lstdepotcentraleArrivageSortdateEntree=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> lstdepotcentraleArrivageSortdatearrivageconfirmee=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> lstdepotcentraleArrivageSortdatearrivageestimee=new List<CAC_003_Stock__c>();
            //List triées par date entree en stock
            lstdepotcentraleArrivageSortdateEntree=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,CAC_143_Opportunite__c,
                                        CAC_032_Compte__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                        CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                                        where  CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                                        CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_068_Date_d_entree_en_stock__c != :null 
                                        AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture
                                        AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne
                                        AND CAC_028_Commande_speciale__c=:true AND CAC_176_Statut__c = 'En arrivage'
                                        AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                        AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                        AND CAC_031_Commercial__c=:utilisateurconnecte.Id
                                        order by CAC_068_Date_d_entree_en_stock__c ASC  ];
            //List triées par date d'arrivage confirmée
            lstdepotcentraleArrivageSortdatearrivageconfirmee=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,CAC_143_Opportunite__c,CAC_032_Compte__c,
                    CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                    CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                    where  CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                    CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_066_Date_d_arrivage_confirmee__c != :null 
                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture
                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne AND CAC_176_Statut__c = 'En arrivage'
                    AND CAC_028_Commande_speciale__c=:true
                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                    AND CAC_031_Commercial__c=:utilisateurconnecte.Id
                    order by CAC_066_Date_d_arrivage_confirmee__c  ASC  ];
            //List triées par CAC_067_Date_d_arrivage_estimee__c 
            lstdepotcentraleArrivageSortdatearrivageestimee=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,CAC_143_Opportunite__c,CAC_032_Compte__c,
                CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c , CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                    CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                    where  CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                    CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_067_Date_d_arrivage_estimee__c != :null 
                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture
                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne AND CAC_176_Statut__c = 'En arrivage'
                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                    AND CAC_028_Commande_speciale__c=:true
                    AND CAC_031_Commercial__c=:utilisateurconnecte.Id
                    order by CAC_067_Date_d_arrivage_estimee__c ASC  ];
            if(lstdepotcentraleArrivageSortdateEntree.size()>0)
            {
                arrivagedepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleArrivageSortdateEntree)[0]);
            }
            else 
            {
            if(lstdepotcentraleArrivageSortdatearrivageconfirmee.size()>0)
                {
                    
                    arrivagedepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleArrivageSortdatearrivageconfirmee)[0]);
                }
                else 
                {
                if(lstdepotcentraleArrivageSortdatearrivageestimee.size()>0)
                    arrivagedepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleArrivageSortdatearrivageestimee)[0]);
                
                }
            
            }

            /*********************************************** Autre Stock ***********************************************/

            stockAutre =[select Id ,CAC_097_Etat__c,CAC_031_Commercial__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                    CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                                    where CAC_110_Localisation__c!=:utilisateurconnecte.CAC_008_Succursale__c AND CAC_110_Localisation__c NOT IN:lstdepots 
                                    AND CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c
                                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                    AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false order by CAC_068_Date_d_entree_en_stock__c  ASC];

            finalResult.add(new ResultResevationWrapper(monStock, stockdepotcentrale,arrivagedepotcentrale, stockAutre));
        }
        else if (reservationInfo[0].reservationType == 'Destockage'){

            /*********************************************** Mon Stock ***********************************************/
            List<CAC_003_Stock__c> monStockSortdateEntree=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> monStockSortdatearrivageconfirmee=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> monStockSortdatearrivageestimee=new List<CAC_003_Stock__c>();
            
            //List triées par date entree en stock
            monStockSortdateEntree=[select Id ,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_097_Etat__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,
                                    CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                    CAC_159_Produit__r.Name,CAC_110_Localisation__c, CAC_Quota_Commercial__c from CAC_003_Stock__c  where CAC_110_Localisation__c=:utilisateurconnecte.CAC_008_Succursale__c  
                                    AND CAC_077_Distinct__c =:oppProduct.CAC_083_Distinct__c
                                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                    AND CAC_097_Etat__c=:Label.EtatDisponible AND CAC_107_Immobilise__c=:false AND CAC_068_Date_d_entree_en_stock__c!= :null 
                                    AND CAC_073_Destockage__c=:oppProduct.CAC_003_Destockage__c
                                    order by CAC_068_Date_d_entree_en_stock__c  ASC  ];
            //List triées par date d'arrivage confirmée
            monStockSortdatearrivageconfirmee=[select Id ,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_097_Etat__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,
                                            CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c, CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                            CAC_159_Produit__r.Name,CAC_110_Localisation__c, CAC_Quota_Commercial__c from CAC_003_Stock__c  where CAC_110_Localisation__c=:utilisateurconnecte.CAC_008_Succursale__c  
                                            AND CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c
                                            AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                            AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                            AND CAC_097_Etat__c=:Label.EtatDisponible AND CAC_107_Immobilise__c=:false AND CAC_066_Date_d_arrivage_confirmee__c!= :null
                                            AND CAC_073_Destockage__c=:oppProduct.CAC_003_Destockage__c
                                            order by CAC_066_Date_d_arrivage_confirmee__c  ASC  ];
            //List triées par CAC_067_Date_d_arrivage_estimee__c 
            monStockSortdatearrivageestimee=[select Id ,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_097_Etat__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,
                                            CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                            CAC_159_Produit__r.Name,CAC_110_Localisation__c, CAC_Quota_Commercial__c from CAC_003_Stock__c  where CAC_110_Localisation__c=:utilisateurconnecte.CAC_008_Succursale__c  
                                            AND CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND CAC_107_Immobilise__c=:false AND CAC_067_Date_d_arrivage_estimee__c!= :null
                                            AND CAC_073_Destockage__c=:oppProduct.CAC_003_Destockage__c
                                            AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                            AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                            order by CAC_067_Date_d_arrivage_estimee__c  ASC  ];
            if(monStockSortdateEntree.size()>0)
            {
                monStock.Add(customSortByQuotaCommercial(monStockSortdateEntree)[0]);
            }
            else 
            {
                if(monStockSortdatearrivageconfirmee.size()>0)
                {
                    monStock.Add(customSortByQuotaCommercial(monStockSortdatearrivageconfirmee)[0]);
                }
                else 
                {
                    if(monStockSortdatearrivageestimee.size()>0)
                        monStock.Add(customSortByQuotaCommercial(monStockSortdatearrivageestimee)[0]);
                    
                }
                
            }

            /*********************************************** Stock Depot 'Statut = Stock'  ***********************************************/

            String ensembledepots=Label.DepotCentrale;
            list <string> lstdepots = ensembledepots.split(';');
            
            List<CAC_003_Stock__c> lstdepotcentraleSortdateEntree=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> lstdepotcentraleSortdatearrivageconfirmee=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> lstdepotcentraleSortdatearrivageestimee=new List<CAC_003_Stock__c>();
            //List triées par date entree en stock
            lstdepotcentraleSortdateEntree=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,
                                            CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                            CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                                            where  CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                                            CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_068_Date_d_entree_en_stock__c != :null 
                                            AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture
                                            AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne AND CAC_176_Statut__c = 'Stock'
                                            AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                            AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                            AND CAC_073_Destockage__c=:oppProduct.CAC_003_Destockage__c
                                            order by CAC_068_Date_d_entree_en_stock__c ASC  ];
            
        
            
            //List triées par date d'arrivage confirmée
            lstdepotcentraleSortdatearrivageconfirmee=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                                    CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                                                    where  CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                                                    CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_066_Date_d_arrivage_confirmee__c != :null 
                                                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture
                                                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne AND CAC_176_Statut__c = 'Stock'
                                                    AND CAC_073_Destockage__c=:oppProduct.CAC_003_Destockage__c
                                                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                                    order by CAC_066_Date_d_arrivage_confirmee__c  ASC  ];
            //List triées par CAC_067_Date_d_arrivage_estimee__c 
            lstdepotcentraleSortdatearrivageestimee=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                                    CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                                                    where  CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                                                    CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_067_Date_d_arrivage_estimee__c != :null 
                                                    AND CAC_073_Destockage__c=:oppProduct.CAC_003_Destockage__c
                                                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture AND CAC_176_Statut__c = 'Stock'
                                                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne
                                                    order by CAC_067_Date_d_arrivage_estimee__c ASC  ];
            if(lstdepotcentraleSortdateEntree.size()>0)
            {
                stockdepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleSortdateEntree)[0]);
            }
            else 
            {
                if(lstdepotcentraleSortdatearrivageconfirmee.size()>0)
                {
                    stockdepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleSortdatearrivageconfirmee)[0]);
                }
                else 
                {
                    if(lstdepotcentraleSortdatearrivageestimee.size()>0)
                        stockdepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleSortdatearrivageestimee)[0]);
                    
                }
                
            }
            /*********************************************** Stock Depot 'Statut == Arrivage' ***********************************************/
            
            List<CAC_003_Stock__c> lstdepotcentraleArrivageSortdateEntree=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> lstdepotcentraleArrivageSortdatearrivageconfirmee=new List<CAC_003_Stock__c>();
            List<CAC_003_Stock__c> lstdepotcentraleArrivageSortdatearrivageestimee=new List<CAC_003_Stock__c>();
            //List triées par date entree en stock
            lstdepotcentraleArrivageSortdateEntree=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,
                                            CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                            CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                                            where  CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                                            CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_068_Date_d_entree_en_stock__c != :null 
                                            AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture
                                            AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne AND CAC_176_Statut__c = 'En arrivage'
                                            AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                            AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                            AND CAC_073_Destockage__c=:oppProduct.CAC_003_Destockage__c
                                            order by CAC_068_Date_d_entree_en_stock__c ASC  ];
            
        
            
            //List triées par date d'arrivage confirmée
            lstdepotcentraleArrivageSortdatearrivageconfirmee=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                                    CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                                                    where  CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                                                    CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_066_Date_d_arrivage_confirmee__c != :null 
                                                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture
                                                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne AND CAC_176_Statut__c = 'En arrivage'
                                                    AND CAC_073_Destockage__c=:oppProduct.CAC_003_Destockage__c
                                                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                                    order by CAC_066_Date_d_arrivage_confirmee__c  ASC  ];
            //List triées par CAC_067_Date_d_arrivage_estimee__c 
            lstdepotcentraleArrivageSortdatearrivageestimee=[select Id ,CAC_068_Date_d_entree_en_stock__c ,CAC_066_Date_d_arrivage_confirmee__c ,CAC_067_Date_d_arrivage_estimee__c,Name,CAC_058_Date_de_reservation__c,CAC_031_Commercial__c,CAC_097_Etat__c,CAC_143_Opportunite__c,CAC_032_Compte__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                                                    CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                                                    where  CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false AND CAC_110_Localisation__c IN:lstdepots AND
                                                    CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Demandefacturation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Afacturer AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.DemandeConsignation AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Aconsigner AND CAC_067_Date_d_arrivage_estimee__c != :null 
                                                    AND CAC_073_Destockage__c=:oppProduct.CAC_003_Destockage__c
                                                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Facture AND CAC_176_Statut__c = 'En arrivage'
                                                    AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                                                    AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                                                    AND CAC_098_Etat_concessionnaire_Succursale__c!=:Label.Consigne
                                                    order by CAC_067_Date_d_arrivage_estimee__c ASC  ];
            if(lstdepotcentraleArrivageSortdateEntree.size()>0)
            {
                arrivagedepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleArrivageSortdateEntree)[0]);
            }
            else 
            {
                if(lstdepotcentraleArrivageSortdatearrivageconfirmee.size()>0)
                {
                    arrivagedepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleArrivageSortdatearrivageconfirmee)[0]);
                }
                else 
                {
                    if(lstdepotcentraleArrivageSortdatearrivageestimee.size()>0)
                        arrivagedepotcentrale.Add(customSortByQuotaCommercial(lstdepotcentraleArrivageSortdatearrivageestimee)[0]);
                    
                }
                
            }

            /*********************************************** Autre Stock ***********************************************/
            stockAutre =[select Id ,CAC_097_Etat__c,CAC_031_Commercial__c,CAC_037_Date_commande_vehicule__c,CAC_135_Numero_commission__c,CAC_136_Numero_de_chassis__c,CAC_176_Statut__c,CAC_110_Localisation__c ,CAC_008_Produit_label__c,Couleur_exterieur_Label__c, GarnitureLabel__c,
                        CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c,CAC_159_Produit__r.Name, CAC_Quota_Commercial__c  from CAC_003_Stock__c 
                        where CAC_110_Localisation__c!=:utilisateurconnecte.CAC_008_Succursale__c AND CAC_110_Localisation__c NOT IN:lstdepots 
                        AND CAC_077_Distinct__c = : oppProduct.CAC_083_Distinct__c
                        AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =:utilisateurconnecte.CAC_008_Succursale__c)
                        AND (CAC_Quota_Commercial__c = null OR CAC_Quota_Commercial__c =:utilisateurconnecte.Id)
                        AND CAC_097_Etat__c=:Label.EtatDisponible AND  CAC_107_Immobilise__c=:false order by CAC_068_Date_d_entree_en_stock__c  ASC];

            finalResult.add(new ResultResevationWrapper(monStock, stockdepotcentrale, arrivagedepotcentrale, stockAutre));

        }

        return finalresult;


    }

    public class ReservationInfoWrapper {
        @InvocableVariable(label='Produit d opportunite' required=true)
        public Id oppProductId;
        
        @InvocableVariable(label='Type' required=true)
        public String reservationType;
    }

    public class ResultResevationWrapper {
        @InvocableVariable(label='Mon stock' )
        public List<CAC_003_Stock__c> monstock;

        @InvocableVariable(label='Stock dépot' )
        public List<CAC_003_Stock__c> stockDepot;

        @InvocableVariable(label='En Arrivage dépot' )
        public List<CAC_003_Stock__c> arrivageDepot;
        
        @InvocableVariable(label='stock réseau' )
        public List<CAC_003_Stock__c> stockReseau;

        public ResultResevationWrapper(List<CAC_003_Stock__c> monstock, List<CAC_003_Stock__c> stockDepot, List<CAC_003_Stock__c> arrivageDepot, List<CAC_003_Stock__c> stockReseau ){

            this.monstock = monStock;
            this.stockDepot = stockDepot;
            this.arrivageDepot = arrivageDepot;
            this.stockReseau = stockReseau;
        }

    }


   public static List<CAC_003_Stock__c> customSortByQuotaCommercial(List<CAC_003_Stock__c> stockList) {
    List<CAC_003_Stock__c> stockListWithQuotaCommercial = new List<CAC_003_Stock__c>();
    
    for(CAC_003_Stock__c stock : stockList){
        if(stock.CAC_Quota_Commercial__c != null){
            stockListWithQuotaCommercial.add(stock);
        }
    }
    
    // ✅ Si on a au moins un stock avec quota, on retourne cette liste
    if(!stockListWithQuotaCommercial.isEmpty()) {
        return stockListWithQuotaCommercial;
    }
    
    // ✅ Sinon on retourne la liste originale (même si vide)
    return stockList;
}
   


}