public class CAC_003_DemandeFacturation {

    // Global variable for the connected user

    public static User utilisateurconnecte = [SELECT Id, CAC_001_Societe__c, Profile.Name, CAC_012_Categorie_concessionnaire__c	, CAC_008_Succursale__c, CAC_013_Appliquer_regle_de_facturation__c, CAC_005_Type__c, CAC_006_Marque__c, CAC_025_Utilisateur_Circuit_vert__c, CAC_024_Code_Concession__c FROM User WHERE Id =: UserInfo.getUserId()];
    public static List<String> lstmarques = getMarques();
    public static List<CAC_003_Stock__c> searchResults;
    public static List<CAC_003_Stock__c> resultatfinal;
    public static List<CAC_003_Stock__c> searchResultsconsigne ;
    public static List<CAC_003_Stock__c> searchResultsAconsigne ;
    public static List<CAC_003_Stock__c> searchResultsDepotCentrale ;

    // Method to get marques as list
    private static List<String> getMarques() {
        List<String> lstmarques = new List<String>();
        if (utilisateurconnecte.CAC_006_Marque__c != null) {
            String marques = utilisateurconnecte.CAC_006_Marque__c;
            lstmarques = marques.split(';');
        }
        return lstmarques;
    }

    // get Modèles
    @AuraEnabled(cacheable=true)
    public static List<SelectOptionWrapper> getModeles() 
       {
        List<SelectOptionWrapper> options = new List<SelectOptionWrapper>();
        options.add(new SelectOptionWrapper(null,'- None -'));
        List<Product2> Lstproduits =new List<Product2> ();
        Lstproduits= [select Name,CAC_019_Modele__c from Product2 where CAC_030_marque__c IN:lstmarques order by CAC_019_Modele__c  ];
 
        Set<String>lstmodeles=new Set<String>();
        for(Product2 p:Lstproduits)
        {
            if(p.CAC_019_Modele__c!=null)
            lstmodeles.add(p.CAC_019_Modele__c );
        }
       
        List<String>lstmodeles2=new List<String>();
       lstmodeles2.addALL(lstmodeles);
       lstmodeles2.sort();
        for(String p : lstmodeles2)
        {
                   
                   
            options.add(new SelectOptionWrapper(p, p));  
                    
        }
               
        return options;
               
        
    }

    // get Produits
    @AuraEnabled(cacheable=true)
    public static List<SelectOptionWrapper> getProduits(String FilterModele) 
    {
        List<SelectOptionWrapper> options = new List<SelectOptionWrapper>();
        options.add(new SelectOptionWrapper(null,'- None -'));
        List<Product2> Lstproduits =new List<Product2> ();
       
        Lstproduits= [select Name, CAC_019_Modele__c from Product2 where CAC_030_marque__c IN:lstmarques  AND CAC_019_Modele__c =:FilterModele AND isActive=true];

        for(Product2 p :Lstproduits)
        {
            options.add(new SelectOptionWrapper(p.Id, p.Name));  
        }
               
        return options;
    }

    //get Couleurs extérieures
    @AuraEnabled(cacheable=true)
    public static List<SelectOptionWrapper> getCouleurs(String FilterProduit) 
    {
        List<SelectOptionWrapper> optionList = new List<SelectOptionWrapper>();
        optionList.add(new SelectOptionWrapper(null, '- None -')); 
        Set<string>couleursexterieurs= new set<string>();
        if(FilterProduit!= NULL) 
        {
            for (CAC_007_Couleur_exterieure__c f : [select Id,Name from CAC_007_Couleur_exterieure__c f where f.CAC_001_Produit__c = :FilterProduit order by Name])
            {
             if(couleursexterieurs.contains(f.Id))
                {
                    //DO NOTHING
                    System.debug('test'); 
                }
                else
                {
                    couleursexterieurs.add(f.Id);
                    optionList.add(new SelectOptionWrapper(f.Id,f.Name ));
                }
            }
         }
        return optionList;
    }

    //get Garnitures
    @AuraEnabled(cacheable=true)
    public static List<SelectOptionWrapper> getGarnitures(String FilterProduit) 
    {
        List<SelectOptionWrapper> optionList = new List<SelectOptionWrapper>();
        optionList.add(new SelectOptionWrapper(null, '- None -')); 
        Set<string> garnitures = new set<string>();
        if(FilterProduit!= NULL) 
        {
            for (CAC_006_Garniture__c f : [select Id, name from CAC_006_Garniture__c f where f.CAC_001_Produit__c= :FilterProduit])
            {
      
                if( garnitures.contains(f.Id))
                {
                    System.debug('Do nothing');
                }
                else
                {
                    garnitures.add(f.Id);
                    optionList.add(new SelectOptionWrapper(f.Id,f.Name ));  
                }
            }
        }
        return optionList;
    }

    // Recherche Stock
    @AuraEnabled(cacheable=true)
    public static List<CAC_003_Stock__c> rechercher(String FilterModele, String FilterProduit, String FilterCouleur, String FilterGarniture) 
    { 
        searchResultsconsigne =new List<CAC_003_Stock__c>();
        searchResultsAconsigne =new List<CAC_003_Stock__c>();
        resultatfinal=new List<CAC_003_Stock__c>();
        if(FilterModele==null)
               {
               
                   FilterProduit=null;
                   FilterCouleur=null;
                  FilterGarniture=null;
               }
               
                 if(FilterProduit==null)
               {
               
                   
                   FilterCouleur=null;
                    FilterGarniture=null;
               }
         //stockconsignechezconcessionnaire
        String qry = 'select Id,Destockage_Reseau__c, Prix_Destockage_Reseau__c, CAC_190_Couleur_exterieure__r.CAC_002_Prix__c ,CAC_159_Produit__r.CAC_024_Prix_de_Vente_Reseau_TTC__c, CAC_159_Produit__r.CAC_019_Modele__c, Name, CAC_025_Code_options__c ,CAC_097_Etat__c, CAC_107_Immobilise__c,CAC_157_Prix_public_cle_en_main_hors_DP__c,Prix_total_concession_HT__c, CAC_Prix_global_concession_TTC_avec_FA__c, CAC_159_Produit__r.Name ,  CAC_191_Concession__c, CAC_176_Statut__c, CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c, CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_190_Couleur_exterieure__r.Name ,CAC_189_Garniture__r.Name, CAC_077_Distinct__c,CAC_138_N_1er_cheque__c, CAC_139_N_2eme_cheque__c  from CAC_003_Stock__c  where name !=NULL';  
        qry +=' AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =\''+utilisateurconnecte.CAC_008_Succursale__c+'\')';  

        if(FilterProduit!=null)
          qry +=' AND CAC_159_Produit__c=\''+FilterProduit+'\'';
        if(FilterCouleur!=null)
          qry +=' AND CAC_190_Couleur_exterieure__c=\''+FilterCouleur+'\'';
        if( FilterGarniture!=null)
          qry +=' AND CAC_189_Garniture__c=\''+ FilterGarniture+'\'';
        if(FilterModele!=null)
        qry +=' AND CAC_159_Produit__r.CAC_019_Modele__c=\''+FilterModele+'\'';
        qry +=' AND CAC_097_Etat__c=\''+Label.CAC_006_Etat_Disponible+'\'';
        qry +=' AND CAC_107_Immobilise__c=false';
        qry +=' AND CAC_181_Toute_Les_Dates_Vides__c=0';
        qry +=' AND CAC_098_Etat_concessionnaire_Succursale__c=\''+Label.CAC_010_Consigne+'\'';
        qry +=' AND CAC_110_Localisation__c=\''+utilisateurconnecte.CAC_008_Succursale__c+'\'';
        qry +=' AND CAC_176_Statut__c!=\''+Label.CAC_014_En_arrivage+'\'';
       /**** Ajout de filtre privé et actif ***/ 
        qry +=' AND CAC_160_Produit_Actif__c= true';
        qry +=' AND CAC_148_Prive__c = false';
        qry +=' AND CAC_199_Facturation_soumise__c = false';
        /***************************************/
        qry +=' order by CAC_068_Date_d_entree_en_stock__c ASC ';
        searchResultsconsigne = Database.query(qry);
        Set<String> SetDist = new Set<String>();
        for(CAC_003_Stock__c stock: searchResultsconsigne )
        {
           if(!SetDist.contains(stock.CAC_077_Distinct__c))
           {
                resultatfinal.add(stock);
                SetDist.add(stock.CAC_077_Distinct__c);
           }  
        }
        System.debug('### SetDist : ' + SetDist ) ; 
        
        //stock A Consigner Tjrs en Depot Modif AEH
        String qrydep = 'select Id,Destockage_Reseau__c, Prix_Destockage_Reseau__c, CAC_190_Couleur_exterieure__r.CAC_002_Prix__c , CAC_159_Produit__r.CAC_024_Prix_de_Vente_Reseau_TTC__c, CAC_159_Produit__r.CAC_019_Modele__c, Name, CAC_025_Code_options__c ,CAC_097_Etat__c, CAC_107_Immobilise__c,CAC_157_Prix_public_cle_en_main_hors_DP__c,Prix_total_concession_HT__c, CAC_Prix_global_concession_TTC_avec_FA__c, CAC_159_Produit__r.Name ,  CAC_191_Concession__c, CAC_176_Statut__c, CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c, CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_190_Couleur_exterieure__r.Name ,CAC_189_Garniture__r.Name, CAC_077_Distinct__c,CAC_138_N_1er_cheque__c, CAC_139_N_2eme_cheque__c  from CAC_003_Stock__c  where name !=NULL';  
        qrydep +=' AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =\''+utilisateurconnecte.CAC_008_Succursale__c+'\')';  

        if(FilterProduit!=null)
          qrydep +=' AND CAC_159_Produit__c=\''+FilterProduit+'\'';
        if(FilterCouleur!=null)
          qrydep +=' AND CAC_190_Couleur_exterieure__c=\''+FilterCouleur+'\'';
        if( FilterGarniture!=null)
          qrydep +=' AND CAC_189_Garniture__c=\''+ FilterGarniture+'\'';
        if(FilterModele!=null)
        qrydep +=' AND CAC_159_Produit__r.CAC_019_Modele__c=\''+FilterModele+'\'';
        qrydep +=' AND CAC_097_Etat__c=\''+Label.CAC_006_Etat_Disponible+'\'';
        qrydep +=' AND CAC_107_Immobilise__c=false';
        qrydep +=' AND CAC_181_Toute_Les_Dates_Vides__c=0';
        qrydep +=' AND CAC_098_Etat_concessionnaire_Succursale__c=\''+Label.CAC_008_Aconsigner+'\'';
        qrydep +=' AND CAC_110_Localisation__c!=\''+utilisateurconnecte.CAC_008_Succursale__c+'\'';
        qrydep +=' AND CAC_172_Site_Destination__c=\''+utilisateurconnecte.CAC_008_Succursale__c+'\'';
        qrydep +=' AND CAC_176_Statut__c!=\''+Label.CAC_014_En_arrivage+'\'';
         /**** Ajout de filtre privé et actif ***/ 
        qrydep +=' AND CAC_160_Produit_Actif__c = true';
        qrydep +=' AND CAC_148_Prive__c = false';
        qrydep +=' AND CAC_199_Facturation_soumise__c = false';

        /***************************************/
        qrydep +=' order by CAC_068_Date_d_entree_en_stock__c ASC ';
        searchResultsAconsigne = Database.query(qrydep);
        
        System.Debug('### searchResultsAconsigne : ' + searchResultsAconsigne ) ; 
        
        for(CAC_003_Stock__c stock: searchResultsAconsigne )
        {
            if(!SetDist.contains(stock.CAC_077_Distinct__c))
              {  
                resultatfinal.add(stock);
                SetDist.add(stock.CAC_077_Distinct__c);
              }
        }  
        System.debug('### resultatfinal :'+ resultatfinal) ; 
        
        //Depot Centrale
        searchResultsDepotCentrale=new List<CAC_003_Stock__c>();
        String qrydepot = 'select Id, Destockage_Reseau__c, Prix_Destockage_Reseau__c, CAC_190_Couleur_exterieure__r.CAC_002_Prix__c , CAC_159_Produit__r.CAC_024_Prix_de_Vente_Reseau_TTC__c, CAC_159_Produit__r.CAC_019_Modele__c, Name, CAC_025_Code_options__c ,CAC_097_Etat__c, CAC_107_Immobilise__c,CAC_157_Prix_public_cle_en_main_hors_DP__c,Prix_total_concession_HT__c, CAC_Prix_global_concession_TTC_avec_FA__c, CAC_159_Produit__r.Name ,  CAC_191_Concession__c, CAC_176_Statut__c, CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c, CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_190_Couleur_exterieure__r.Name ,CAC_189_Garniture__r.Name, CAC_077_Distinct__c,CAC_138_N_1er_cheque__c, CAC_139_N_2eme_cheque__c  from CAC_003_Stock__c  where name !=NULL';  
        qrydepot +=' AND (CAC_111_Quota__c = null OR CAC_111_Quota__c  =\''+utilisateurconnecte.CAC_008_Succursale__c+'\')';  

        if(FilterProduit!=null)
          qrydepot +=' AND CAC_159_Produit__c=\''+FilterProduit+'\'';
        if(FilterCouleur!=null)
          qrydepot +=' AND CAC_190_Couleur_exterieure__c=\''+FilterCouleur+'\'';
        if( FilterGarniture!=null)
          qrydepot +=' AND CAC_189_Garniture__c=\''+ FilterGarniture+'\'';
        if(FilterModele!=null)
        qrydepot +=' AND CAC_159_Produit__r.CAC_019_Modele__c=\''+FilterModele+'\'';
        qrydepot +=' AND CAC_097_Etat__c=\''+Label.CAC_006_Etat_Disponible+'\'';
        qrydepot +=' AND CAC_107_Immobilise__c=false';
        qrydepot +=' AND CAC_181_Toute_Les_Dates_Vides__c=0';
        qrydepot +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_007_Facture+'\'';
        qrydepot +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_008_Aconsigner+'\'';
        qrydepot +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_009_Afacturer+'\'';
        qrydepot +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_013_facturerDMS+'\'';
        qrydepot +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_010_Consigne+'\'';
        qrydepot +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_011_Demande_de_consignation+'\'';
        qrydepot +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_012_Demande_de_facturation+'\'';
        String ensembledepots=Label.CAC_013_Depot_Centrale;
        list <string> lstdepots = ensembledepots.split(';');
        qrydepot +=' AND CAC_110_Localisation__c IN:lstdepots';
        qrydepot +=' AND CAC_176_Statut__c!=\''+Label.CAC_014_En_arrivage+'\'';
         /**** Ajout de filtre privé et actif ***/ 
        qrydepot +=' AND CAC_160_Produit_Actif__c= true';
        qrydepot +=' AND CAC_148_Prive__c = false';
        qrydepot +=' AND CAC_199_Facturation_soumise__c = false';
        /***************************************/
        qrydepot +=' order by CAC_068_Date_d_entree_en_stock__c ASC ';
        searchResultsDepotCentrale = Database.query(qrydepot);

        for(CAC_003_Stock__c stock: searchResultsDepotCentrale)
        {
           if(!SetDist.contains(stock.CAC_077_Distinct__c))
           {
                resultatfinal.add(stock);
                SetDist.add(stock.CAC_077_Distinct__c);
           }
        }
     return resultatfinal;

    }

    @AuraEnabled(cacheable=true)
    public static Boolean selectproduit()
    {
        //Ne pas faire apparaitre le prix concession pour la livraison finale 
        Boolean showprixconcessionnaire=false;
        
        String profileUser=utilisateurconnecte.Profile.Name;
        System.debug('########profileUser'+profileUser);
        if(profileUser.contains(Label.CAC_015_Livraison_finale))
        showprixconcessionnaire = true;

        return showprixconcessionnaire;
        
        
    }
    @AuraEnabled(cacheable=true)
    public static Decimal getPrixReseau(Id productId)
    {
        String connectedUserConcession = utilisateurconnecte.CAC_001_Societe__c;
        Prix_Reseau__c prixReseau = [SELECT Id,Prix_Reseaux__c From Prix_Reseau__c 
                                      WHERE Actif__c = true AND Concession__c =:connectedUserConcession AND Produit__c =:productId 
                                      LIMIT 1 ];

        return prixReseau.Prix_Reseaux__c;
        
    }

    // Calculate prix concessionnaire
    @AuraEnabled(cacheable=true)
    public static UtilityWrapper getPrixConcessionnaire( Id stockId){
      Decimal prixconcessionnaire=0;
      Decimal prixconcessionnaireinitial=0;
      if( stockId!=null)
      { 
        List<CAC_003_Stock__c> lstStockUpdate=new List<CAC_003_Stock__c>();
        lstStockUpdate=[Select Id,CAC_077_Distinct__c, CAC_153_Prix_conseil_TTC_technique__c, CAC_0192_Tech_Marque__c, CAC_021_Montant_de_support__c,
                                    CAC_098_Etat_concessionnaire_Succursale__c, CAC_150_Prix_concessionnaire_technique__c, CAC_190_Couleur_exterieure__r.CAC_002_Prix__c , CAC_072_Demandeur__c, 
                                    CAC_191_Concession__c, CAC_168_Remise_concessionnaire_technique__c, CAC_158_Prix_public_TTC_technique__c, CAC_149_PrixConcessionnaireSouhait_Tech__c, 
                                    CAC_159_Produit__c, CAC_159_Produit__r.Name, CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c,
                                    CAC_155_Prix_options_Supplementaires__c, CAC_110_Localisation__c, CAC_159_Produit__r.CAC_030_marque__c,
                                    CAC_138_N_1er_cheque__c, CAC_139_N_2eme_cheque__c, Destockage_Reseau__c, Prix_Destockage_Reseau__c
                                    from CAC_003_Stock__c where Id =:stockId];

        
        List<CAC_017_Prix_concessionnaires__c> lstprixconcessionnaires=new List<CAC_017_Prix_concessionnaires__c>();
        lstprixconcessionnaires=[select CAC_002_Prix__c	 from CAC_017_Prix_concessionnaires__c where CAC_003_Produit__c=:lstStockUpdate[0].CAC_159_Produit__c AND CAC_001_Categorie_de_concession__c=:utilisateurconnecte.CAC_012_Categorie_concessionnaire__c];
        
        if(lstprixconcessionnaires.size()>0)
        {
        prixconcessionnaire=lstprixconcessionnaires[0].CAC_002_Prix__c+lstStockUpdate[0].CAC_155_Prix_options_Supplementaires__c +lstStockUpdate[0].CAC_190_Couleur_exterieure__r.CAC_002_Prix__c ;
        prixconcessionnaireinitial=lstprixconcessionnaires[0].CAC_002_Prix__c+lstStockUpdate[0].CAC_155_Prix_options_Supplementaires__c +lstStockUpdate[0].CAC_190_Couleur_exterieure__r.CAC_002_Prix__c ;
        
        }
       
      }
      return new UtilityWrapper(prixconcessionnaire, utilisateurconnecte.CAC_013_Appliquer_regle_de_facturation__c); 
    }
    


    // Demande de facturation
    @AuraEnabled(cacheable=false)
    public static Boolean demandefacturation(Id stockId, String cheque1, String cheque2, Boolean comptant, String modePaiement, String typeFacturation, String nbrCheque, Double montantCheque1, Double montantCheque2, Double prixVente) 
    {
      Boolean returnValue;
      if( stockId!=null)
        { 
            List<CAC_003_Stock__c> lstStockUpdate=new List<CAC_003_Stock__c>();
            lstStockUpdate=[Select Id,CAC_077_Distinct__c, CAC_153_Prix_conseil_TTC_technique__c, CAC_0192_Tech_Marque__c, CAC_021_Montant_de_support__c,
                                        CAC_098_Etat_concessionnaire_Succursale__c, CAC_150_Prix_concessionnaire_technique__c, CAC_190_Couleur_exterieure__r.CAC_002_Prix__c , CAC_072_Demandeur__c, 
                                        CAC_191_Concession__c, CAC_168_Remise_concessionnaire_technique__c, CAC_158_Prix_public_TTC_technique__c, CAC_149_PrixConcessionnaireSouhait_Tech__c, 
                                        CAC_159_Produit__c, CAC_159_Produit__r.Name, CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c,
                                        CAC_155_Prix_options_Supplementaires__c, CAC_110_Localisation__c, CAC_159_Produit__r.CAC_030_marque__c,
                                        CAC_138_N_1er_cheque__c, CAC_139_N_2eme_cheque__c, CAC_Comptant__c 
                                        from CAC_003_Stock__c where Id =:stockId];
                                       

            
            List<CAC_017_Prix_concessionnaires__c> lstprixconcessionnaires=new List<CAC_017_Prix_concessionnaires__c>();
            lstprixconcessionnaires=[select CAC_002_Prix__c	 from CAC_017_Prix_concessionnaires__c where CAC_003_Produit__c=:lstStockUpdate[0].CAC_159_Produit__c AND CAC_001_Categorie_de_concession__c=:utilisateurconnecte.CAC_012_Categorie_concessionnaire__c];
            Decimal prixconcessionnaire=0;
            Decimal prixconcessionnaireinitial=0;
            if(lstprixconcessionnaires.size()>0)
            {
            prixconcessionnaire=lstprixconcessionnaires[0].CAC_002_Prix__c+lstStockUpdate[0].CAC_155_Prix_options_Supplementaires__c +lstStockUpdate[0].CAC_190_Couleur_exterieure__r.CAC_002_Prix__c ;
            prixconcessionnaireinitial=lstprixconcessionnaires[0].CAC_002_Prix__c+lstStockUpdate[0].CAC_155_Prix_options_Supplementaires__c +lstStockUpdate[0].CAC_190_Couleur_exterieure__r.CAC_002_Prix__c ;
            
            }
       
           
               if(lstStockUpdate.size()>0)
               {
                      System.debug('#####lstStockUpdate[0]'+lstStockUpdate[0].Id);
                      // s'il ya aucune remise , il faut passer directement par l'ADV
                      if(prixconcessionnaireinitial-prixconcessionnaire==0)
                      lstStockUpdate[0].CAC_098_Etat_concessionnaire_Succursale__c=Label.CAC_009_Afacturer;
                      if(cheque1 != null && cheque1 !=''){
                        lstStockUpdate[0].CAC_138_N_1er_cheque__c = cheque1;
                      }
                      if(cheque2 != null && cheque1 !=''){
                        lstStockUpdate[0].CAC_139_N_2eme_cheque__c = cheque2;
                      }
                      // avec une remise il faut d'abord passer par le responsable reseau et les directeurs
                      if(prixconcessionnaireinitial-prixconcessionnaire>0)
                      lstStockUpdate[0].CAC_098_Etat_concessionnaire_Succursale__c=Label.CAC_012_Demande_de_facturation;
                      if(cheque1 != null && cheque1 !=''){
                        lstStockUpdate[0].CAC_138_N_1er_cheque__c = cheque1;
                        lstStockUpdate[0].CAC_204_N_1er_cheque__c = cheque1;
                      }
                      if(comptant){
                        lstStockUpdate[0].CAC_Comptant__c = true;
                      }
                      if(cheque2 != null && cheque2 !=''){
                        lstStockUpdate[0].CAC_139_N_2eme_cheque__c = cheque2;
                        lstStockUpdate[0].CAC_205_N_2_eme_cheque__c = cheque2;
                      }
                      lstStockUpdate[0].CAC_149_PrixConcessionnaireSouhait_Tech__c=prixconcessionnaire;
                      lstStockUpdate[0].CAC_150_Prix_concessionnaire_technique__c=prixconcessionnaireinitial;
                      lstStockUpdate[0].CAC_021_Montant_de_support__c=prixconcessionnaireinitial-prixconcessionnaire;
                      lstStockUpdate[0].CAC_191_Concession__c=utilisateurconnecte.CAC_001_Societe__c;
                      lstStockUpdate[0].CAC_072_Demandeur__c=utilisateurconnecte.Id;

                      // Automatisation FacturationRZO : ciruit vert
                      //if(utilisateurconnecte.CAC_025_Utilisateur_Circuit_vert__c){
                       // lstStockUpdate[0].Ch_que_re_u__c = true;
                      //}
                      lstStockUpdate[0].CAC_195_Mode_de_paiement__c = modePaiement;
                      lstStockUpdate[0].CAC_202_Mode_de_paiement__c = modePaiement;
                      lstStockUpdate[0].CAC_194_Type_de_Facturation__c = typeFacturation;
                      lstStockUpdate[0].CAC_201_Type_de_Facturation__c = typeFacturation;
                      lstStockUpdate[0].CAC_196_Nombre_de_Cheques__c = nbrCheque;
                      lstStockUpdate[0].CAC_203_Nombre_de_Cheques__c = nbrCheque;
                      lstStockUpdate[0].CAC_197_Montant_1er_cheque_TTC__c = montantCheque1;
                      lstStockUpdate[0].CAC_206_Montant_1er_cheque_TTC__c = montantCheque1;
                      lstStockUpdate[0].CAC_198_Montant_2me_cheque_TTC__c = montantCheque2;
                      lstStockUpdate[0].CAC_207_Montant_2_eme_cheque_TTC__c = montantCheque2;
                      lstStockUpdate[0].Prix_total_concession_avec_FA_TTC__c = prixVente;
                     
                     
                      try
                      {
                        update lstStockUpdate[0];
                        returnValue = true ;
                        //créer une demande de support 
                        /*CAC_010_Demande_de_support__c demandesupport=new CAC_010_Demande_de_support__c();
                        demandesupport.OwnerId=utilisateurconnecte.Id;
                        demandesupport.CAC_006_Stock__c=lstStockUpdate[0].Id;
                        demandesupport.CAC_046_Prix_concessionnaire__c=prixconcessionnaireinitial;
                        demandesupport.CAC_045_Prix_concessionnaire_souhait__c=prixconcessionnaire;
                        //si aucune demande de support , la demande de support est approuvé
                        if(prixconcessionnaireinitial-prixconcessionnaire==0)
                        demandesupport.CAC_036_Statut__c=Label.CAC_016_Approuve;
                        //si une remise est demandée une approbation est nécessaire par le directeur de marques
                        if(prixconcessionnaireinitial-prixconcessionnaire>0)
                        demandesupport.CAC_036_Statut__c=Label.CAC_017_Soumis;
                        
                        demandesupport.CAC_023_Montant_de_support__c	=prixconcessionnaireinitial-prixconcessionnaire;
                        demandesupport.CAC_030_Prix_conseiller_actuel__c=lstStockUpdate[0].CAC_153_Prix_conseil_TTC_technique__c;
                        demandesupport.CAC_032_Prix_public_actuel__c=lstStockUpdate[0].CAC_158_Prix_public_TTC_technique__c; 
                        insert demandesupport;*/
                        //fin insertion demande support
                        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                        req.setObjectId(lstStockUpdate[0].Id);
                        Approval.ProcessResult result = Approval.process(req);
                        
                      }
                      catch(DmlException ex)
                      {
                        returnValue = false ;
                        System.debug(ex);
                      }              
               
               }
        }
        return returnValue;
    }
    // Facturation Réseau " Applique la remise de 0,5%)
     @AuraEnabled(cacheable=true)
    public static Boolean canSeeComptantCheckbox() {

        User u = [
            SELECT CAC_voir_comptant_facturation__c
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];

        return u.CAC_voir_comptant_facturation__c;
    }

    // SelectOption wrapper class
    public class SelectOptionWrapper {
      @AuraEnabled
      public String value { get; set; }
      @AuraEnabled
      public String label { get; set; }

      public SelectOptionWrapper(String value, String label) {
          this.value = value;
          this.label = label;
      }
    }
    // utility wrapper class
    public class UtilityWrapper {
        @AuraEnabled
        public Decimal prixconcessionnaire { get; set; }
        @AuraEnabled
        public Boolean facturer { get; set; }

        public UtilityWrapper(Decimal prixconcessionnaire, Boolean facturer) {
            this.prixconcessionnaire = prixconcessionnaire;
            this.facturer = facturer;
        }
    }

    @AuraEnabled(cacheable=true)
    public static Decimal getFraisTransportHT() {
        Frais_accessoires_a_la_vente__mdt fraisTransportHT = [
            SELECT Id, Frais_de_transport_a_la_concession_HT__c
            FROM Frais_accessoires_a_la_vente__mdt
            WHERE QualifiedApiName = 'Default'
            LIMIT 1
        ];

        return fraisTransportHT.Frais_de_transport_a_la_concession_HT__c;
    }

    @AuraEnabled(cacheable=true)
    public static Decimal getRemiseReseau() {
        Remise_BC_Reseau__mdt remiseReseau = [
            SELECT Id, Remise__c
            FROM Remise_BC_Reseau__mdt
            WHERE QualifiedApiName = 'Default'
            LIMIT 1
        ];

        return remiseReseau.Remise__c;
    }

    @AuraEnabled(cacheable=true)
    public static String getModePaiementParRegle(String typeFacturation) {
        if (String.isBlank(typeFacturation)) {
            return null;
        }


        List<Regle_de_Paiement__mdt> regles = [
            SELECT Mode_de_paiement__c
            FROM Regle_de_Paiement__mdt
            WHERE Type_de_Facturation__c = :typeFacturation
            AND Code_Concessionnaire__c = :utilisateurconnecte.CAC_024_Code_Concession__c
            AND Actif__c = true
            LIMIT 1
        ];

        return regles.isEmpty() ? null : regles[0].Mode_de_paiement__c;
    }





}