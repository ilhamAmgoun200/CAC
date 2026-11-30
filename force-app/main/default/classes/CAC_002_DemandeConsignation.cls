public class CAC_002_DemandeConsignation {

    // Global variable for the connected user
    public static User utilisateurconnecte = [SELECT Id, CAC_001_Societe__c, CAC_008_Succursale__c, CAC_005_Type__c, CAC_006_Marque__c FROM User WHERE Id =: UserInfo.getUserId()];
    public static List<String> lstmarques = getMarques();
    public static Boolean showmessage;
    public static Boolean bRenderThePanel;
    public  static List<CAC_003_Stock__c> searchResults;
    public  static List<CAC_003_Stock__c> resultatfinal;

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
    public static List<SelectOptionWrapper> getModeles() {

        List<SelectOptionWrapper> options = new List<SelectOptionWrapper>();
        options.add(new SelectOptionWrapper(null, '- None -'));
        List<Product2> Lstproduits = [SELECT Name, CAC_019_Modele__c FROM Product2 WHERE CAC_030_marque__c IN :lstmarques ORDER BY CAC_019_Modele__c];
        
        Set<String> lstmodeles = new Set<String>();
        for (Product2 p : Lstproduits) {
            if (p.CAC_019_Modele__c != null) {
                lstmodeles.add(p.CAC_019_Modele__c);
            }
        }
        
        List<String> lstmodeles2 = new List<String>();
        lstmodeles2.addAll(lstmodeles);
        lstmodeles2.sort();
        for (String p : lstmodeles2) {
            options.add(new SelectOptionWrapper(p, p));
        }
        
        return options;
    }

    // get produits
    @AuraEnabled(cacheable=true)
    public static List<SelectOptionWrapper> getProduits( String FilterModele) 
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

    // get couleurs extérieures
    @AuraEnabled(cacheable=true)
    public static List<SelectOptionWrapper> getCouleurs( String FilterProduit ) 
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

    // get Garnitures
    @AuraEnabled(cacheable=true)
    public static List<SelectOptionWrapper> getGarniture(String FilterProduit) 
    {
        List<SelectOptionWrapper> optionList = new List<SelectOptionWrapper>();
        optionList.add(new SelectOptionWrapper(null, '- None -')); 
        Set<string>couleursinterieurs = new set<string>();
        if(FilterProduit!= NULL) 
        {
            for (CAC_006_Garniture__c f : [select Id, Name from CAC_006_Garniture__c f where f.CAC_001_Produit__c = :FilterProduit])
            {
                
                if(couleursinterieurs.contains(f.Id))
                {
                    System.debug('Do nothing');
                }
                else
                {
                    couleursinterieurs.add(f.Id);
                    optionList.add(new SelectOptionWrapper(f.Id,f.Name ));    
                }     
            }
        }
        
        return optionList;
    }
    
    // Recherche
    @AuraEnabled(cacheable=true)
    public static List<CAC_003_Stock__c> rechercher(String FilterModele, String FilterProduit, String FilterCouleur, String FilterGarniture) 
    { 

        showmessage=false;
        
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
        
        String qry = 'select Id, Name, CAC_025_Code_options__c ,CAC_097_Etat__c, CAC_107_Immobilise__c,CAC_157_Prix_public_cle_en_main_hors_DP__c, CAC_159_Produit__r.Name ,  CAC_191_Concession__c, CAC_176_Statut__c, CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c, CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c, CAC_155_Prix_options_Supplementaires__c, CAC_190_Couleur_exterieure__r.Name ,CAC_189_Garniture__r.Name, CAC_077_Distinct__c  from CAC_003_Stock__c  where name !=NULL';  
        qry +=' AND (CAC_111_Quota__c = null OR CAC_111_Quota__c = \''+utilisateurconnecte.CAC_008_Succursale__c+'\')';  

        if(FilterProduit!=null)
            qry +=' AND CAC_159_Produit__c=\''+FilterProduit+'\'';
        if(FilterCouleur!=null)
            qry +=' AND CAC_190_Couleur_exterieure__c=\''+FilterCouleur+'\'';
        if(FilterGarniture!=null)
            qry +=' AND CAC_189_Garniture__c=\''+FilterGarniture+'\'';
        
        if(FilterModele!=null)
            qry +=' AND CAC_159_Produit__r.CAC_019_Modele__c=\''+FilterModele+'\'';
        
        qry +=' AND CAC_097_Etat__c=\''+Label.CAC_006_Etat_Disponible+'\'';
        //facturé
        qry +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_007_Facture+'\'';
        qry +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_008_Aconsigner+'\'';
        qry +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_009_Afacturer+'\'';
        qry +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_013_facturerDMS+'\'';
        qry +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_010_Consigne+'\'';
        qry +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_011_Demande_de_consignation+'\'';
        qry +=' AND CAC_098_Etat_concessionnaire_Succursale__c!=\''+Label.CAC_012_Demande_de_facturation+'\'';
        String ensembledepots=Label.CAC_013_Depot_Centrale;
        list <string> lstdepots = ensembledepots.split(';');
        qry +=' AND CAC_110_Localisation__c IN:lstdepots';
        qry +=' AND CAC_107_Immobilise__c=false';
        qry +=' AND CAC_181_Toute_Les_Dates_Vides__c=0';
        qry +=' AND CAC_176_Statut__c!=\''+Label.CAC_014_En_arrivage+'\'';
        /**** Ajout de filtre privé et actif ***/ 
        qry +=' AND CAC_160_Produit_Actif__c= true';
        qry +=' AND CAC_148_Prive__c = false';
        /***************************************/
        qry +=' order by CAC_068_Date_d_entree_en_stock__c ASC ';
        searchResults=new List<CAC_003_Stock__c>();
        resultatfinal=new List<CAC_003_Stock__c>();
        searchResults = Database.query(qry);
        Set<String> SetDist = new Set<String>();
        for(CAC_003_Stock__c stock: searchResults )
        {
            
            if(!SetDist.contains(stock.CAC_077_Distinct__c	))
            {
                resultatfinal.add(stock);
                SetDist.add(stock.CAC_077_Distinct__c	);
            }    
        }

        return resultatfinal;      
    }

    // Demande de consignation
    @AuraEnabled(cacheable=false)
    public static Boolean demandeconsignation( Id stockId) 
    {
        Boolean returnValue;
        if(stockId!=null)
        {
            Decimal nombreactuel=0;
            Decimal nombreplafond=0;
            List<CAC_003_Stock__c>lststock=[Select Id,CAC_077_Distinct__c, CAC_153_Prix_conseil_TTC_technique__c, CAC_0192_Tech_Marque__c, CAC_021_Montant_de_support__c,
                                            CAC_098_Etat_concessionnaire_Succursale__c, CAC_150_Prix_concessionnaire_technique__c, CAC_190_Couleur_exterieure__r.CAC_002_Prix__c , CAC_072_Demandeur__c, 
                                             CAC_191_Concession__c, CAC_168_Remise_concessionnaire_technique__c, CAC_158_Prix_public_TTC_technique__c, CAC_149_PrixConcessionnaireSouhait_Tech__c, 
                                            CAC_159_Produit__c, CAC_159_Produit__r.Name, CAC_190_Couleur_exterieure__r.Name, CAC_189_Garniture__r.Name, CAC_144_Options_supplementaires__c,
                                            CAC_155_Prix_options_Supplementaires__c, CAC_110_Localisation__c, CAC_159_Produit__r.CAC_030_marque__c
                                            from CAC_003_Stock__c where Id =:stockId];
            
            // etat actuel des consigntation  
            List<CAC_003_Stock__c>lststockactuelle=new List<CAC_003_Stock__c>();
            lststockactuelle=[select Id from CAC_003_Stock__c where (CAC_098_Etat_concessionnaire_Succursale__c=:Label.CAC_010_Consigne OR CAC_098_Etat_concessionnaire_Succursale__c=:Label.CAC_008_Aconsigner OR  CAC_098_Etat_concessionnaire_Succursale__c=:Label.CAC_011_Demande_de_consignation OR CAC_098_Etat_concessionnaire_Succursale__c=:Label.CAC_011_Demande_de_consignation)  AND  CAC_191_Concession__c=:utilisateurconnecte.CAC_001_Societe__c];
            nombreactuel=lststockactuelle.size();
            System.debug('##### nombreactuel'+nombreactuel);
            
            // Plafon du concessionnaire
            List<CAC_016_Plafond_Consignation__c>lstplafondsconsigntation=new List<CAC_016_Plafond_Consignation__c>();
            lstplafondsconsigntation=[select Id,CAC_002_Nombre__c from CAC_016_Plafond_Consignation__c where CAC_003_Societe__c =:utilisateurconnecte.CAC_001_Societe__c ];
            System.debug('######lstplafondsconsigntation '+lstplafondsconsigntation);
            
            if(lstplafondsconsigntation.size()>0)
            {
                
                nombreplafond=lstplafondsconsigntation[0].CAC_002_Nombre__c;
                System.debug('##### nombreplafond'+nombreplafond);
                
            }
            if(nombreplafond<=nombreactuel)
            {
                System.debug('#### test1');
                returnValue = false;                
            }
            else
            {
                System.debug('#### test2');
                try
                {
                    
                    List<CAC_003_Stock__c> lstStockUpdate=new List<CAC_003_Stock__c>();
                    lstStockUpdate=[Select Id,CAC_153_Prix_conseil_TTC_technique__c ,CAC_0192_Tech_Marque__c,CAC_021_Montant_de_support__c,CAC_098_Etat_concessionnaire_Succursale__c,CAC_150_Prix_concessionnaire_technique__c,
                                CAC_190_Couleur_exterieure__r.CAC_002_Prix__c ,CAC_072_Demandeur__c, CAC_191_Concession__c,CAC_168_Remise_concessionnaire_technique__c,CAC_158_Prix_public_TTC_technique__c,CAC_149_PrixConcessionnaireSouhait_Tech__c,
                                CAC_159_Produit__c,CAC_159_Produit__r.Name, CAC_190_Couleur_exterieure__r.Name,CAC_189_Garniture__r.Name,CAC_144_Options_supplementaires__c,CAC_155_Prix_options_Supplementaires__c, CAC_110_Localisation__c,
                                CAC_159_Produit__r.CAC_030_marque__c from CAC_003_Stock__c where Id=:stockId];
                    
                    
                    
                    System.debug('#### lstStockUpdate'+lstStockUpdate);
                    if(lstStockUpdate.size()>0)
                    {
                        System.debug('#### Inside if');
                        lstStockUpdate[0].CAC_098_Etat_concessionnaire_Succursale__c=Label.CAC_011_Demande_de_consignation;
                        lstStockUpdate[0]. CAC_191_Concession__c=utilisateurconnecte.CAC_001_Societe__c;
                        lstStockUpdate[0].CAC_072_Demandeur__c=utilisateurconnecte.Id;
                        System.debug('#### before update'+lstStockUpdate[0]);
                        update lstStockUpdate[0];
                        System.debug('#### after update');
                        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                        req.setObjectId(lstStockUpdate[0].Id);
                        Approval.ProcessResult result = Approval.process(req);
                        //showmessage=true;
                        //resultatfinal=null;
                        System.debug('#### after Approval');
                    }
                    
                returnValue = true;  
                }
        
                catch(DmlException ex)
                {
                System.debug('#### Exception '+ex);
                returnValue = false;
                }
            }
        }   
        return returnValue;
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
}