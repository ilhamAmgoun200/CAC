/**
* @File Name : CAC_020_ConsulerStockController.cls
* @Description :
* @Author : Soukaina el abbasy
* @Last Modified By : Soukaina el abbasy
* @Last Modified On : November 6, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
**/

public class CAC_020_ConsulerStockController {

 // Global variable for the connected user

    public static User utilisateurconnecte = [SELECT Id, CAC_001_Societe__c, Profile.Name, CAC_012_Categorie_concessionnaire__c	, CAC_008_Succursale__c, CAC_013_Appliquer_regle_de_facturation__c, CAC_005_Type__c, CAC_006_Marque__c FROM User WHERE Id =: UserInfo.getUserId()];
    public static List<String> lstmarques = getMarques();
    public static List<CAC_003_Stock__c> searchResults;
    public static List<CAC_003_Stock__c> searchResultsAconsigne ;
    public static List<CAC_003_Stock__c> searchResultsDepotCentrale ;
	public static List<CAC_003_Stock__c> resultatfinal2;
	public static List<CAC_003_Stock__c> resultatfinal3;
	public static List<CAC_003_Stock__c> resultatfinal4;
	public static String marques{get; set;}

    // Method to get marques as list
    private static List<String> getMarques() {
        List<String> lstmarques = new List<String>();
        if (utilisateurconnecte.CAC_006_Marque__c != null) {
        	marques = utilisateurconnecte.CAC_006_Marque__c;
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
        searchResults =new List<CAC_003_Stock__c>();
        searchResultsAconsigne =new List<CAC_003_Stock__c>();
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
        String qry = 'select Id, Name, CAC_025_Code_options__c ,CAC_097_Etat__c, CAC_107_Immobilise__c,CAC_157_Prix_public_cle_en_main_hors_DP__c, CAC_159_Produit__r.Name ,  CAC_191_Concession__c, CAC_176_Statut__c, CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c, CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_190_Couleur_exterieure__r.Name ,CAC_189_Garniture__r.Name, CAC_077_Distinct__c,CAC_138_N_1er_cheque__c, CAC_139_N_2eme_cheque__c  from CAC_003_Stock__c  where name !=NULL and CAC_160_Produit_Actif__c = true';  
        //qry +=' AND (CAC_111_Quota__c = null OR CAC_111_Quota__c =\''+utilisateurconnecte.CAC_008_Succursale__c+'\')';  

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
        qry +=' AND CAC_028_Commande_speciale__c= false';

        searchResults = Database.query(qry);
		        
		//List pour avoir que les chassis des marques attribuées à l'utilisateur
		resultatfinal2 = new List<CAC_003_Stock__c>();
        
        for(CAC_003_Stock__c stock:searchResults)
        {
          if(stock.CAC_0192_Tech_Marque__c!=null)
          {
                if(marques != null && marques.contains(stock.CAC_0192_Tech_Marque__c))
                resultatfinal2.add(stock);
          }
        
        }

		//Uniquement les chassis qui sont dans la localité du commercial ou ceux qui sont en depot central (et qui ne sont pas en cours de facturation/consigntation) sont visibles
        
        resultatfinal3 = new List<CAC_003_Stock__c>();
        String ensembledepots=Label.DepotCentrale;
       
        for(CAC_003_Stock__c stock:resultatfinal2)
        {    
			if((stock.CAC_110_Localisation__c == utilisateurconnecte.CAC_008_Succursale__c)||
				
				((ensembledepots.contains(stock.CAC_110_Localisation__c) && stock.CAC_098_Etat_concessionnaire_Succursale__c != Label.Demandefacturation && stock.CAC_098_Etat_concessionnaire_Succursale__c != Label.DemandeConsignation && stock.CAC_098_Etat_concessionnaire_Succursale__c != Label.Aconsigner && stock.CAC_098_Etat_concessionnaire_Succursale__c != Label.Afacturer))
				
			)       
          resultatfinal3.add(stock);
         
       }

	   Set<Id> idstocksfinal = new set<Id>();
       for(CAC_003_Stock__c stock:resultatfinal3) 
       {
        	idstocksfinal.add(stock.Id);
       }
       
        //liste des chassis order By Date Entree En stock
		resultatfinal4 = new List<CAC_003_Stock__c>();

        List<CAC_003_Stock__c> lstchassisByDateEntreeEnstock = new List<CAC_003_Stock__c>();
		lstchassisByDateEntreeEnstock = [select Id, Name, CAC_025_Code_options__c ,CAC_097_Etat__c, CAC_107_Immobilise__c,CAC_157_Prix_public_cle_en_main_hors_DP__c, 
											CAC_159_Produit__r.Name ,  CAC_191_Concession__c, CAC_176_Statut__c, CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c, 
											CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, 
											CAC_190_Couleur_exterieure__r.Name ,CAC_189_Garniture__r.Name, CAC_077_Distinct__c,CAC_138_N_1er_cheque__c, CAC_139_N_2eme_cheque__c  
											from CAC_003_Stock__c  
											where Id IN:idstocksfinal AND CAC_068_Date_d_entree_en_stock__c != :null order by CAC_068_Date_d_entree_en_stock__c ASC];  
        
        
		Set<Id> IdchassisEntreeEnStock = new Set<Id>();
        for(CAC_003_Stock__c stock : lstchassisByDateEntreeEnstock)
        {
                IdchassisEntreeEnStock.add(stock.Id);
        }
        resultatfinal4.AddAll(lstchassisByDateEntreeEnstock);

		// liste des chassis order By Date Arrivage Confirme
		List<CAC_003_Stock__c> lstchassisByDateArrivageConfirme = new List<CAC_003_Stock__c>();
		lstchassisByDateArrivageConfirme = [select Id, Name, CAC_025_Code_options__c ,CAC_097_Etat__c, CAC_107_Immobilise__c,CAC_157_Prix_public_cle_en_main_hors_DP__c, 
													CAC_159_Produit__r.Name ,  CAC_191_Concession__c, CAC_176_Statut__c, CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c, 
													CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, 
													CAC_190_Couleur_exterieure__r.Name ,CAC_189_Garniture__r.Name, CAC_077_Distinct__c,CAC_138_N_1er_cheque__c, CAC_139_N_2eme_cheque__c  
													from CAC_003_Stock__c  
													where Id IN:idstocksfinal AND Id NOT IN:IdchassisEntreeEnStock AND CAC_066_Date_d_arrivage_confirmee__c != :null order by CAC_066_Date_d_arrivage_confirmee__c ASC];  
		resultatfinal4.AddAll(lstchassisByDateArrivageConfirme);
        
        Set<Id> IdchassisarrivageConfirme = new Set<Id>();
        for(CAC_003_Stock__c stock:lstchassisByDateArrivageConfirme)
        {
                IdchassisarrivageConfirme.add(stock.Id);
        }

		// liste des chassis order By Date Arrivage Estimee
        List<CAC_003_Stock__c>lstchassisByDateArrivageEstimee = new List<CAC_003_Stock__c>();	
		lstchassisByDateArrivageEstimee = [select Id, Name, CAC_025_Code_options__c ,CAC_097_Etat__c, CAC_107_Immobilise__c,CAC_157_Prix_public_cle_en_main_hors_DP__c, 
													CAC_159_Produit__r.Name ,  CAC_191_Concession__c, CAC_176_Statut__c, CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c, 
													CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, 
													CAC_190_Couleur_exterieure__r.Name ,CAC_189_Garniture__r.Name, CAC_077_Distinct__c,CAC_138_N_1er_cheque__c, CAC_139_N_2eme_cheque__c  
													from CAC_003_Stock__c  
													where Id IN:idstocksfinal AND Id NOT IN:IdchassisEntreeEnStock AND Id NOT IN:IdchassisarrivageConfirme AND CAC_067_Date_d_arrivage_estimee__c != :null order by CAC_067_Date_d_arrivage_estimee__c ASC];  
		resultatfinal4.AddAll(lstchassisByDateArrivageEstimee);	
				
     return resultatfinal4;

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

}