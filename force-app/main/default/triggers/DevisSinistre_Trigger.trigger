trigger DevisSinistre_Trigger on Devis_sinistre__c (after insert , before insert,after update, before update) {

    if(Trigger.isAfter){
        
        if(Trigger.isInsert){
            
            List<Devis_sinistre__c> SelectedDevisList = new List<Devis_sinistre__c>();
            
            for(Devis_sinistre__c devisSinistre : Trigger.new){
                
                if(devisSinistre.Dossier__c != null){
                
                	SelectedDevisList.add(devisSinistre);
                                    
            	}
                
            }
            
            DevisSinistre_Handler.GenererLigneDevis(SelectedDevisList);
            
        }
        if(Trigger.isUpdate){
            
            //Mettre à jour le statut du dossier + Modifier le record type si la case visite expert est cochcée 
            
            List<Devis_sinistre__c> DevisList = new List<Devis_sinistre__c>();
            List<Devis_Sinistre__c> devis_tochangerRT = new List<Devis_sinistre__c>();
            
            for(Devis_sinistre__c devis : trigger.new){
                
                if(devis.dossier__c != null && devis.Actif__c == true && devis.Statut__c != null && (trigger.oldMap.get(devis.id).statut__c != devis.Statut__c)){
                    
                    DevisList.add(devis);
                    
                }
                
               
   
            }
            if(!DevisList.isEmpty()) DevisSinistre_Handler.MajStatutDossier(DevisList);
            
        }
        
    }
    
    else{
        
        if(Trigger.isInsert){
            
            List<Devis_sinistre__c> ListDevis = new List<Devis_sinistre__c>();
            
            for(Devis_sinistre__c devisSinistre : Trigger.new){
                
                
                if(devisSinistre.Dossier__c != null){
                
                	ListDevis.add(devisSinistre);
            	}               
                
            }
            //Ativer le devis crée et desactiver les autres du meme dossier
            DevisSinistre_Handler.ActiverDevis(ListDevis);
            //Mettre a jour le statut du dossier en se basant sur celui du devis
            DevisSinistre_Handler.MajStatutDossier(ListDevis);
            //Renseigner les remises du devis depuis celles du dossier associé
            DevisSinistre_Handler.RenseignerRemise(ListDevis);
            //MAJ l'ancien statut 
            DevisSinistre_Handler.MAJAncienStatut(ListDevis);
        }
        /*else if(Trigger.isUpdate){
            
            
        }*/
        
        
        
   }
    
}