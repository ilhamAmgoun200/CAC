public with sharing class CTL001_SearchProduct {
    
    //USED
    @AuraEnabled
    public static String getOnjectAPIName(String recordId){
        // replace this id with your one
        String retunedValue                = '';
        String keyCode                     = recordId.subString(0,3);
        Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();
        for(Schema.SObjectType objectInstance : gd.values())
        {
            if(objectInstance.getDescribe().getKeyPrefix() == keyCode)
            {
                System.debug('Id is related to object: '+ objectInstance.getDescribe().getName());
                retunedValue = objectInstance.getDescribe().getName();
            }
        }
        return retunedValue;
    }
    
    
    //USED
    @AuraEnabled
    public static String getLocalisation(){
        return [SELECT id, CAC_008_Succursale__c FROM User WHERE id=: UserInfo.getUserId()]?.CAC_008_Succursale__c;
    }
    @AuraEnabled
    public static Opportunity getOpportunity(String id){
        return [SELECT id, recordType.DeveloperName,Exo_TVA__c,Exo_DP__c FROM Opportunity WHERE id=:id ];
    }
    @AuraEnabled
    public static list<OpportunityLineItem> getOppLIneItem(string recordId){
        try {
            return [SELECT id,Name,productCode,Discount,UnitPrice FROM OpportunityLineItem WHERE opportunityId =: recordId];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //GET REQUEST FIELDS FOR FILTER FROM FIELD SET 
    //USED
    @AuraEnabled
    public static List<CTL001_SearchProductHelper.FieldWrapper> getRequestFields(String selectedObj){
        try{
            
            
            
            return getFieldSetWrapper(selectedObj , 'Stock_SearchFields_VN');
            
            
        }
        catch(Exception ex){
            throw new AuraHandledException(ex.getMessage());
        }
    }  
    
    //USED TO GET RESULT OF FILTER VIA PRODUCT CODE/NAME OR FILTERlOGIC
    @AuraEnabled
    public static CTL001_SearchProductHelper.ResultWrapper getFilterResults(String filters , String filterLogic , String selectedObject , Integer pageSize , Integer pageNumber, String quickSearchKey,String typeDeRecherche){
        try{
            Type                                   idArrType  = Type.forName('List<CL001_QueryBuilder.FilterWrapper>');
            List<CL001_QueryBuilder.FilterWrapper> filterList = (List<CL001_QueryBuilder.FilterWrapper>) JSON.deserialize(filters, idArrType);
            Integer                                offset     = (pageNumber - 1) * pageSize;
            Integer                                totalSize  = 0;
            
            List<CTL001_SearchProductHelper.FieldWrapper> tableFields = CTL001_SearchProduct.getDatableFields(selectedObject);
            String                                        query       = CL001_QueryBuilder.getSelectClause(selectedObject , filterList , tableFields);
            
            User currentUser = [SELECT id,CAC_007_TechMarque__c,CAC_005_Type__c,CAC_008_Succursale__c
                                FROM User
                                WHERE id=: UserInfo.getUserId()];
            
            List<String> marques = currentUser.CAC_007_TechMarque__c?.split(';');
            String marqueString = '';
            for(String marque : marques){
                marqueString += '\''+marque+'\',';
            }
            marqueString = marqueString.substring(0,marqueString.length() - 1);
            
            String marquePickListValues = getPickListValuesMarque();
            String modelePickListValues = getPickListValuesModele();
            String segementPickListValues = getPickListValuesSegement();
            String etatPickListValues = getPickListValuesEtatVehicule();
            String etatCommandePickListValues = getPickListValuesEtatCommande();
            String marqueQuery, modeleQuery, finitionQuery, etatVehicule, etatCommande, colors,price;
            
            query += 'Id , Name,CAC_077_Distinct__c,CAC_025_Code_options__c,CAC_159_Produit__r.CAC_014_Droit_proportionnel_appliquable__c FROM ' + selectedObject;
            
           
            quickSearchKey = quickSearchKey.toUpperCase();
            List<String> keys = quickSearchKey.split(' +');
            query += ' WHERE ( ' ;

            for(String key :keys){
                
                if(marquePickListValues.toUpperCase().contains(key))
                    marqueQuery = ' CAC_159_Produit__r.CAC_030_marque__c LIKE \'%'+key+'%\' AND ';
                else if(modelePickListValues.toUpperCase().contains(key) )
                    modeleQuery = ' (ToLabel(CAC_159_Produit__r.CAC_019_Modele__c) LIKE \'%'+key+'%\' OR CAC_159_Produit__r.CAC_019_Modele__c LIKE \'%'+key+'%\') AND';
                else if(segementPickListValues.toUpperCase().contains(key) )
                    finitionQuery = ' (ToLabel(CAC_159_Produit__r.CAC_029_Segment__c) LIKE \'%'+key+
                    '%\' OR CAC_159_Produit__r.CAC_029_Segment__c LIKE \'%'+key+'%\') AND ';
                else if(etatPickListValues.toUpperCase().contains(key) )
                    etatVehicule = ' CAC_097_Etat__c LIKE \'%'+key+'%\' AND ';
                else if(etatCommandePickListValues.toUpperCase().contains(key) )
                    etatCommande = ' CAC_176_Statut__c LIKE \'%'+key+'%\' AND ';
                else if(key.startsWith('>') || key.startsWith('>=') || key.startsWith('<') || key.startsWith('<=') || key.startsWith('='))
                    price = ' CAC_152_Prix_conseill_cl_en_main_hors_DP__c   '+key+' AND ';
                
                else 
                    colors = ' (Couleur_exterieur_Label__c LIKE \'%'+key+'%\' OR GarnitureLabel__c LIKE \'%'+key+'%\' OR CAC_136_Numero_de_chassis__c LIKE \'%'+key+'%\' OR Name LIKE \'%'+key+'%\' OR CAC_135_Numero_commission__c LIKE \'%'+key+'%\' OR CAC_159_Produit__r.CAC_017_Finition__c LIKE \'%'+key+'%\''+') AND ';
            }
            
            query += marqueQuery != null ? marqueQuery : '' ;
            query += modeleQuery != null ? modeleQuery : '' ;
            query += finitionQuery != null ? finitionQuery : '' ;
            query += etatVehicule != null ? etatVehicule : '' ;
            query += etatCommande != null ? etatCommande : '' ;
            query += price != null ? price : '' ;
            query += colors != null ? colors : '' ;
            
            query += '  CAC_159_Produit__r.CAC_030_marque__c IN ('+marqueString+') ' ;
            query += ' AND CAC_148_Prive__c = false And CAC_159_Produit__r.IsActive = true  ';
            if( currentUser.CAC_005_Type__c == Label.Importateur){ // In case the user is of type Importateur => Works in Succursale => Show all Stock without Date Incadea
                query += ' AND CAC_046_Date_de_facturation_Incadea__c = null ';
                query += ' AND CAC_097_Etat__c<>\''+Label.EtatLivre+'\' ';
            } else { // In case of 'Concessionaire' show only available Stock even with Incadea Date 
                query += ' AND (CAC_097_Etat__c=\''+Label.EtatDisponible+'\' OR CAC_097_Etat__c=\''+Label.EtatReserve+'\') ';
            }  
            
            query     += ' ) OR (CAC_159_Produit__r.name  LIKE \'%'+quickSearchKey+'%\') ORDER BY Name ';
            system.debug('query +++ '+ query);
            List<CAC_003_Stock__c> data = Database.query(query);
            totalSize          = data.size();

            List<CAC_003_Stock__c> resultatfinal = new List<CAC_003_Stock__c>();
            
            if(typeDeRecherche == 'Consultation'){
                resultatfinal=data;
            }else{
                
                
                List<CAC_003_Stock__c> resultatfinal3 = new List<CAC_003_Stock__c>();
                String ensembledepots = Label.DepotCentrale;
                for (CAC_003_Stock__c stock : data) 
                {
                   
                        
                        resultatfinal3.add(stock);
                }
                
                System.debug('###resultatfinal3 : ' + resultatfinal3);
                
                Set<Id>idstocksfinal = new set<Id>();
                for (CAC_003_Stock__c stock : resultatfinal3) 
                {
                    idstocksfinal.add(stock.Id);
                }
                
                
                List<CAC_003_Stock__c> resultatfinal4 = new List<CAC_003_Stock__c>();
                List<CAC_003_Stock__c> lstchassisByDateEntreeEnstock = new List<CAC_003_Stock__c>();
                lstchassisByDateEntreeEnstock = [select Id, CAC_073_Destockage__c,CAC_066_Date_d_arrivage_confirmee__c, CAC_067_Date_d_arrivage_estimee__c, CAC_068_Date_d_entree_en_stock__c, Name, CAC_078_Distinct_tri__c, CAC_097_Etat__c, CAC_025_Code_options__c , CAC_157_Prix_public_cle_en_main_hors_DP__c, CAC_152_Prix_conseill_cl_en_main_hors_DP__c,CAC_159_Produit__r.Name , CAC_191_Concession__c, CAC_176_Statut__c,
                                                 CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c , CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c , CAC_155_Prix_options_Supplementaires__c,
                                                 CAC_190_Couleur_exterieure__r.Name , CAC_107_Immobilise__c, CAC_189_Garniture__r.Name , CAC_077_Distinct__c  from CAC_003_Stock__c where Id IN:idstocksfinal AND CAC_068_Date_d_entree_en_stock__c != :null AND CAC_159_Produit__r.IsActive = true  order by CAC_073_Destockage__c DESC, CAC_068_Date_d_entree_en_stock__c ASC];
                Set<Id>IdchassisEntreeEnStock = new Set<Id>();
                for (CAC_003_Stock__c stock : lstchassisByDateEntreeEnstock) {
                    IdchassisEntreeEnStock.add(stock.Id);
                }
                resultatfinal4.AddAll(lstchassisByDateEntreeEnstock);
                
                List<CAC_003_Stock__c> lstchassisByDateArrivageConfirme = new List<CAC_003_Stock__c>();
                lstchassisByDateArrivageConfirme = [select Id,CAC_073_Destockage__c, CAC_066_Date_d_arrivage_confirmee__c, CAC_067_Date_d_arrivage_estimee__c, CAC_068_Date_d_entree_en_stock__c, Name, CAC_078_Distinct_tri__c, CAC_097_Etat__c, CAC_025_Code_options__c , CAC_157_Prix_public_cle_en_main_hors_DP__c,CAC_152_Prix_conseill_cl_en_main_hors_DP__c, CAC_159_Produit__r.Name , CAC_191_Concession__c, CAC_176_Statut__c,
                                                    CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c , CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c , CAC_155_Prix_options_Supplementaires__c,
                                                    CAC_190_Couleur_exterieure__r.Name , CAC_107_Immobilise__c, CAC_189_Garniture__r.Name , CAC_077_Distinct__c  from CAC_003_Stock__c where Id IN:idstocksfinal AND Id NOT IN:IdchassisEntreeEnStock AND CAC_066_Date_d_arrivage_confirmee__c != :null AND CAC_159_Produit__r.IsActive = true  order by CAC_073_Destockage__c DESC, CAC_066_Date_d_arrivage_confirmee__c ASC ];
                resultatfinal4.AddAll(lstchassisByDateArrivageConfirme);
                
                Set<Id>IdchassisarrivageConfirme = new Set<Id>();
                for (CAC_003_Stock__c stock : lstchassisByDateArrivageConfirme) {
                    IdchassisarrivageConfirme.add(stock.Id);
                }
                List<CAC_003_Stock__c> lstchassisByDateArrivageEstimee = new List<CAC_003_Stock__c>();
                lstchassisByDateArrivageEstimee = [select Id,CAC_073_Destockage__c, CAC_066_Date_d_arrivage_confirmee__c, CAC_067_Date_d_arrivage_estimee__c, CAC_068_Date_d_entree_en_stock__c, Name, CAC_078_Distinct_tri__c, CAC_097_Etat__c, CAC_025_Code_options__c , CAC_157_Prix_public_cle_en_main_hors_DP__c,CAC_152_Prix_conseill_cl_en_main_hors_DP__c, CAC_159_Produit__r.Name , CAC_191_Concession__c, CAC_176_Statut__c,
                                                   CAC_098_Etat_concessionnaire_Succursale__c, CAC_110_Localisation__c , CAC_0192_Tech_Marque__c, CAC_190_Couleur_exterieure__c, CAC_144_Options_supplementaires__c , CAC_155_Prix_options_Supplementaires__c,
                                                   CAC_190_Couleur_exterieure__r.Name , CAC_107_Immobilise__c, CAC_189_Garniture__r.Name , CAC_077_Distinct__c  from CAC_003_Stock__c where Id IN:idstocksfinal AND Id NOT IN:IdchassisEntreeEnStock AND Id NOT IN:IdchassisarrivageConfirme AND CAC_067_Date_d_arrivage_estimee__c != :null AND CAC_159_Produit__r.IsActive = true  order by  CAC_073_Destockage__c DESC, CAC_067_Date_d_arrivage_estimee__c ASC];
                resultatfinal4.AddAll(lstchassisByDateArrivageEstimee);
                Set<String> SetDist = new Set<String>();
                for (CAC_003_Stock__c stock : resultatfinal4 )
                {
                    if (!SetDist.contains(stock.CAC_077_Distinct__c)) 
                    {
                        resultatfinal.add(stock);
                        SetDist.add(stock.CAC_077_Distinct__c);
                    }
                }
                System.debug('size '+data.size());
            }
            return new CTL001_SearchProductHelper.ResultWrapper(resultatfinal , totalSize);
        }
        catch(Exception ex){
            system.debug('Exception '+ex);
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    //USED TO GET RESULT OF FILTER VIA PRODUCT CODE/NAME OR FILTERlOGIC PEER EACH PAGE OF DATA TABLE
    @AuraEnabled
    public static List<SObject> getFilterResultsPage(String filters , String filterLogic , String selectedObject , Integer pageSize , Integer pageNumber, String quickSearchKey){
        try{
            Type                                   idArrType  = Type.forName('List<CL001_QueryBuilder.FilterWrapper>');
            List<CL001_QueryBuilder.FilterWrapper> filterList = (List<CL001_QueryBuilder.FilterWrapper>) JSON.deserialize(filters, idArrType);
            Integer                                offset     = (pageNumber - 1) * pageSize;
            Integer                                totalSize  = 0;
            
            List<CTL001_SearchProductHelper.FieldWrapper> tableFields = CTL001_SearchProduct.getDatableFields(selectedObject);
            String                                        query       = CL001_QueryBuilder.getSelectClause(selectedObject , filterList , tableFields);
            
            User currentUser = [SELECT id,CAC_007_TechMarque__c
                                FROM User
                                WHERE id=: UserInfo.getUserId()];
            
            List<String> marques = currentUser.CAC_007_TechMarque__c?.split(';');
            String marqueString = '';
            for(String marque : marques){
                marqueString += '\''+marque+'\',';
            }
            marqueString = marqueString.substring(0,marqueString.length() - 1);
            
            String marquePickListValues = getPickListValuesMarque();
            String modelePickListValues = getPickListValuesModele();
            String segementPickListValues = getPickListValuesSegement();
            String etatPickListValues = getPickListValuesEtatVehicule();
            String etatCommandePickListValues = getPickListValuesEtatCommande();
            String marqueQuery, modeleQuery, finitionQuery, etatVehicule, etatCommande, colors,price;
            
            query += 'Id , Name, CAC_025_Code_options__c,CAC_159_Produit__r.CAC_014_Droit_proportionnel_appliquable__c FROM ' + selectedObject;
            query += ' WHERE  ( ' ;
            
            quickSearchKey = quickSearchKey.toUpperCase();
            List<String> keys = quickSearchKey.split(' +'); 
            for(String key :keys){
                if(keys.size() >1 )
                query += '  CAC_159_Produit__r.name  LIKE \'%'+key+'%\' OR ' ;
                else
                query += '  CAC_159_Produit__r.name  LIKE \'%'+key+'%\'' ;

            }
            query += ' )  AND ' ;
            for(String key :keys){
                if(marquePickListValues.toUpperCase().contains(key))
                    marqueQuery = ' CAC_159_Produit__r.CAC_030_marque__c LIKE \'%'+key+'%\' AND ';
                else if(modelePickListValues.toUpperCase().contains(key) )
                    modeleQuery = ' (ToLabel(CAC_159_Produit__r.CAC_019_Modele__c) LIKE \'%'+key+'%\' OR CAC_159_Produit__r.CAC_019_Modele__c LIKE \'%'+key+'%\') AND';
                else if(segementPickListValues.toUpperCase().contains(key) )
                    finitionQuery = ' (ToLabel(CAC_159_Produit__r.CAC_029_Segment__c) LIKE \'%'+key+
                    '%\' OR CAC_159_Produit__r.CAC_029_Segment__c LIKE \'%'+key+'%\') AND ';
                else if(etatPickListValues.toUpperCase().contains(key) )
                    etatVehicule = ' CAC_097_Etat__c LIKE \'%'+key+'%\' AND ';
                else if(etatCommandePickListValues.toUpperCase().contains(key) )
                    etatCommande = ' CAC_176_Statut__c LIKE \'%'+key+'%\' AND ';
                else if(key.startsWith('>') || key.startsWith('>=') || key.startsWith('<') || key.startsWith('<=') || key.startsWith('='))
                    price = ' CAC_152_Prix_conseill_cl_en_main_hors_DP__c   '+key+' AND ';
                
                else 
                    colors = ' (Couleur_exterieur_Label__c LIKE \'%'+key+'%\' OR GarnitureLabel__c LIKE \'%'+key+'%\' OR CAC_136_Numero_de_chassis__c LIKE \'%'+key+'%\' OR Name LIKE \'%'+key+'%\' OR CAC_135_Numero_commission__c LIKE \'%'+key+'%\' ) AND ';
            }
            
            query += marqueQuery != null ? marqueQuery : '' ;
            query += modeleQuery != null ? modeleQuery : '' ;
            query += finitionQuery != null ? finitionQuery : '' ;
            query += etatVehicule != null ? etatVehicule : '' ;
            query += etatCommande != null ? etatCommande : '' ;
            query += price != null ? price : '' ;
            query += colors != null ? colors : '' ;
            
            query += '  CAC_159_Produit__r.CAC_030_marque__c IN ('+marqueString+') ' ;
            query += ' AND CAC_148_Prive__c = false And CAC_159_Produit__r.IsActive = true  And CAC_097_Etat__c = \'Disponible\'  ';
            system.debug(query);
            
            List<SObject> data = Database.query(query);
            totalSize          = data.size();
            query     += ' ORDER BY Name LIMIT '+pageSize+' OFFSET '+offset;
            data       = Database.query(query);
            System.debug('size '+data.size());
            return data;
        }
        catch(Exception ex){
            system.debug('Exception '+ex);
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    //USED GET DATA TABLE CULOMN FROM FIELD SET 
    @AuraEnabled
    public static List<CTL001_SearchProductHelper.FieldWrapper> getDatableFields(String selectedObj){
        try{
            
            return getFieldSetWrapper(selectedObj , 'Stock_DateTableFields_VN');
            
        }catch(Exception ex){
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<CTL001_SearchProductHelper.FieldWrapper> getFieldSetWrapper(String objName , String fieldSetName){
        try{
            List<CTL001_SearchProductHelper.FieldWrapper> fields = new List<CTL001_SearchProductHelper.FieldWrapper>();
            
            for(Schema.FieldSetMember fieldSetMbr : CTL001_SearchProductHelper.getFieldSetMembers(objName , fieldSetName)){
                CTL001_SearchProductHelper.FieldWrapper field = CTL001_SearchProductHelper.setWrapper(fieldSetMbr , objName);
                fields.add(field);
            }
            return fields;
        }catch(Exception ex){
            throw new AuraHandledException(ex.getMessage());
        }
    }
    public static String getPickListValuesMarque(){
        String pickListValues = '';
        Schema.DescribeFieldResult fieldResult = Product2.CAC_030_marque__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValues += pickListVal.getLabel();
            pickListValues += ';';
            
        }     
        return pickListValues;
    }
    
    public static String getPickListValuesModele(){
        String pickListValues = '';
        Schema.DescribeFieldResult fieldResult = Product2.CAC_019_Modele__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValues += pickListVal.getLabel();
            pickListValues += ';' + pickListVal.getValue()+';';
            
        }     
        return pickListValues;
    }
    public static String getPickListValuesSegement(){
        String pickListValues = '';
        Schema.DescribeFieldResult fieldResult = Product2.CAC_029_Segment__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValues += pickListVal.getLabel();
            pickListValues += ';' + pickListVal.getValue()+';';
            
        }     
        return pickListValues;
    }
    public static String getPickListValuesEtatVehicule(){
        String pickListValues = '';
        Schema.DescribeFieldResult fieldResult = CAC_003_Stock__c.CAC_097_Etat__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValues += pickListVal.getLabel();
            pickListValues += ';' + pickListVal.getValue()+';';
            
        }     
        return pickListValues;
    }
    public static String getPickListValuesEtatCommande(){
        String pickListValues = '';
        Schema.DescribeFieldResult fieldResult = CAC_003_Stock__c.CAC_176_Statut__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValues += pickListVal.getLabel();
            pickListValues += ';' + pickListVal.getValue()+';';
            
        }     
        return pickListValues;
    }
    
    public class WrraperMetadata {
        @InvocableVariable
        public string localisation;
        @InvocableVariable
        public string opperateur;
        public WrraperMetadata(){
            this.opperateur ='-';
        }
        public WrraperMetadata(string localisation,string opperateur){
            this.localisation = localisation;
            this.opperateur =opperateur;
        }
        
    }
}