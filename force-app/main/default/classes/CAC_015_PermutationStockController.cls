public class CAC_015_PermutationStockController {
    @AuraEnabled
    public static List<OpportunityLineItem> rechercher1(String ClientId1) {
        List<OpportunityLineItem> resultatclient1 = new List<OpportunityLineItem>();
        try {
            resultatclient1 = [select Id, Opportunity.AccountId, Product2Id, CAC_042_Couleur_exterieure__c, CAC_043_Garniture__c ,
            Product2.Name, CAC_042_Couleur_exterieure__r.Name, CAC_043_Garniture__r.Name,CAC_025_Prix_peinture__c,
            CAC_041_Options__c, Prix_options__c, Prix_de_vente_cle_en_main__c, CAC_009_Frais_d_immatriculation__c,CAC_044_Chassis__r.Name,
            CAC_044_Chassis__r.CAC_176_Statut__c, CAC_044_Chassis__r.CAC_110_Localisation__c
            from OpportunityLineItem 
            where Opportunity.AccountId =:ClientId1 and CAC_044_Chassis__c != null and CAC_044_Chassis__r.CAC_097_Etat__c = 'Réservé'];      
        } catch(Exception e){
            System.debug('>>>> Exception : ' + e);
        }
        
        return resultatclient1;
    }

    @AuraEnabled
    public static List<OpportunityLineItem> rechercher2(String ClientId2) {
        List<OpportunityLineItem> resultatclient2 = new List<OpportunityLineItem>();
        try {
            resultatclient2 = [select Id, Opportunity.AccountId, Product2Id, CAC_042_Couleur_exterieure__c, CAC_043_Garniture__c ,
            Product2.Name, CAC_042_Couleur_exterieure__r.Name, CAC_043_Garniture__r.Name,CAC_025_Prix_peinture__c,
            CAC_041_Options__c, Prix_options__c, Prix_de_vente_cle_en_main__c, CAC_009_Frais_d_immatriculation__c,CAC_044_Chassis__r.Name,
            CAC_044_Chassis__r.CAC_176_Statut__c, CAC_044_Chassis__r.CAC_110_Localisation__c
            from OpportunityLineItem 
            where Opportunity.AccountId =:ClientId2 and CAC_044_Chassis__c != null and CAC_044_Chassis__r.CAC_097_Etat__c = 'Réservé'];      
        } catch(Exception e){
            System.debug('>>>> Exception : ' + e);
        }
        
        return resultatclient2;
    }

    @AuraEnabled
    public static Integer permuter(Id idproduit1, Id idproduit2) {
         try {
            if(idproduit1 == null || idproduit2 == null){
                //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Vous devez sélectionner deux clients pour effectuer la permutation '));
                return 300;
            } else {
                if(idproduit1 == idproduit2){
                        //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Vous ne pouvez pas permuter le même châssis avec lui même'));
                        return 100; 
                }

                OpportunityLineItem po1 = [Select  Id, Opportunity.AccountId, Product2Id, CAC_042_Couleur_exterieure__c, CAC_043_Garniture__c ,Opportunity.OwnerId,
                                                CAC_044_Chassis__c
                                                from OpportunityLineItem  
                                                where Id =: idproduit1 LIMIT 1];
                                            
                OpportunityLineItem po2 = [Select  Id, Opportunity.AccountId, Product2Id, CAC_042_Couleur_exterieure__c, CAC_043_Garniture__c , Opportunity.OwnerId,
                                                CAC_044_Chassis__c
                                                from OpportunityLineItem  
                                                where Id =: idproduit2 LIMIT 1];

                CAC_003_Stock__c stock1 = [Select Id, CAC_077_Distinct__c, CAC_032_Compte__c,CAC_031_Commercial__c, CAC_143_Opportunite__c, CAC_058_Date_de_reservation__c,
                                            CAC_043_Date_de_changement__c, CAC_123_Motif_de_changement__c  
                                            From CAC_003_Stock__c  
                                            where Id =: po1.CAC_044_Chassis__c];
                                    
                CAC_003_Stock__c stock2 = [Select Id, CAC_077_Distinct__c, CAC_032_Compte__c,CAC_031_Commercial__c, CAC_143_Opportunite__c, CAC_058_Date_de_reservation__c,
                                            CAC_043_Date_de_changement__c, CAC_123_Motif_de_changement__c  
                                            From CAC_003_Stock__c  
                                            where Id =: po2.CAC_044_Chassis__c];
                                 
                if(stock1.CAC_077_Distinct__c != stock2.CAC_077_Distinct__c){
                        //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Les châssis sélectionnés ne sont pas identiques, impossible de faire la permutation'));
                        return 400;
                }
                                    
                Set<ID> ownersIds = new Set<ID>();
                ownersIds.add(po1.Opportunity.OwnerId);
                ownersIds.add(po2.Opportunity.OwnerId);
                                
                List<User> owners = [Select u.Id, u.CAC_008_Succursale__c From User u where Id IN : ownersIds];
                
                
               if(owners.size() == 2){
                    if(owners.get(0).CAC_008_Succursale__c != owners.get(1).CAC_008_Succursale__c){
                        //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Les commerciaux de ces produits n\'appartiennent pas à la même succursale '));
                        return 450;
                    }
                }
                
                ID compte1 = stock1.CAC_032_Compte__c;
                ID compte2 = stock2.CAC_032_Compte__c;
                
                ID commercial1=stock1.CAC_031_Commercial__c;
                ID commercial2=stock2.CAC_031_Commercial__c;
                
                ID opportunity1 = stock1.CAC_143_Opportunite__c;
                ID opportunity2 = stock2.CAC_143_Opportunite__c;
                
                Datetime dateResa1 = stock1.CAC_058_Date_de_reservation__c;
                Datetime dateResa2 = stock2.CAC_058_Date_de_reservation__c;
                
                
                stock1.CAC_032_Compte__c = compte2;
                stock2.CAC_032_Compte__c = compte1;
                
                stock1.CAC_031_Commercial__c=commercial2;
                stock2.CAC_031_Commercial__c=commercial1;
                
                stock1.CAC_143_Opportunite__c = opportunity2;
                stock2.CAC_143_Opportunite__c = opportunity1;
                
                stock1.CAC_058_Date_de_reservation__c = dateResa2; 
                stock2.CAC_058_Date_de_reservation__c = dateResa1;


                // Motif et date de changement
                stock1.CAC_043_Date_de_changement__c = datetime.now();
                stock2.CAC_043_Date_de_changement__c = datetime.now();
                
                stock1.CAC_123_Motif_de_changement__c = Label.MotifPermutation;
                stock2.CAC_123_Motif_de_changement__c = Label.MotifPermutation;                

                po1.CAC_044_Chassis__c = stock2.Id;
                po2.CAC_044_Chassis__c = stock1.Id;

                //po1.atraversVFPermutation__c = true;
                //po2.atraversVFPermutation__c = true;
                
                List<CAC_003_Stock__c> stockToUpdate = new List<CAC_003_Stock__c>();
                stockToUpdate.add(stock1);
                stockToUpdate.add(stock2);
                
                List<OpportunityLineItem> opToUpdate = new List<OpportunityLineItem>();
                opToUpdate.add(po1);
                opToUpdate.add(po2);
                
                
                update stockToUpdate;
                update opToUpdate;
                
                
                // ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,'La permutation des châssis a été faite avec succès'));
                
                return 200;
                        
                        
                                
            }
            
            

                    
        } catch(Exception e){
            System.debug('>>>> Exception : ' + e);
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,e.getMessage()));
            return 500;
        }
        
    }
}