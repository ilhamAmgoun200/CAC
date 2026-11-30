public class ContentDocuments_Handler {
    
    public static void BeforeDelete_Check(List<ContentDocument> ContentDocuments){
        
        Set <Id> ContentDocumentIds = new Set <Id>();
        Set <Id> DossierAssocieId = new Set <Id>();
        Set <Id> DevisAssocieId = new Set <Id>();
        Map<Id, String> contentTytleByEntityIds = new Map<Id, String> (); // Pour verifier que le nom du document = devis.name
        Map <Id, ContentDocument> contentLinkErrors = new Map <Id, ContentDocument>();
        Boolean AvantRep , ApresRep;
        
        /*for(ContentDocument contentlink : ContentDocuments){

ContentDocumentIds.add(contentlink.id);

}*/
        system.debug('deleeeeeeeeeeeeeeeeeeeeeete');  
        Map<Id, Dossier_Sinistre__c> DSs = new Map<Id, Dossier_Sinistre__c>([Select id, name from Dossier_Sinistre__c]);
        Map<Id, Devis_sinistre__c> Devs = new Map<Id, Devis_sinistre__c>([Select id, name from Devis_sinistre__c]);
        
        Map<Id,ContentDocumentLink> CDL_ToTreat = new Map<Id,ContentDocumentLink>([SELECT id,ContentDocument.Title,ContentDocumentId,LinkedEntity.type,LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId in :ContentDocuments AND (LinkedEntityId in :Dss.Keyset() OR LinkedEntityId in :Devs.Keyset()) ]); 
        system.debug('CDL_ToTreat : ' + CDL_ToTreat.values() + ' - ' + ContentDocumentIds);
        
        
        for(ContentDocumentLink contentlink : CDL_ToTreat.values()){            
            if((contentlink.ContentDocument.title).contains('Avant_reparation') && contentlink.LinkedEntity.type == 'Dossier_Sinistre__c'){
                
                system.debug('delete IF Avant_reparation ! ');
                AvantRep = true;
                DossierAssocieId.add(contentlink.LinkedEntityId);                    
                contentLinkErrors.put(contentlink.LinkedEntityId, contentlink.ContentDocument);
                
            }else if ((contentlink.ContentDocument.title).contains('Apres_reparation') && contentlink.LinkedEntity.type == 'Dossier_Sinistre__c'){
                
                system.debug('delete IF Apres_reparation ! ');
                ApresRep = true;
                DossierAssocieId.add(contentlink.LinkedEntityId);
                contentLinkErrors.put(contentlink.LinkedEntityId, contentlink.ContentDocument);
                
            }else if ((contentlink.ContentDocument.title).contains('Devis-') && contentlink.LinkedEntity.type == 'Devis_Sinistre__c'){
                system.debug('delete IF devis ! ');
                DevisAssocieId.add(contentlink.LinkedEntityId);
                contentTytleByEntityIds.put(contentlink.LinkedEntityId, contentlink.ContentDocument.title);
            }
            
        }
        
        //Modification des devis 
        if(!DevisAssocieId.isEmpty()){
            List<Devis_sinistre__c> devisList = [SELECT Id, devis_genere__c, name from Devis_sinistre__c WHERE id in :DevisAssocieId ];
            for(Devis_sinistre__c devis : devisList){
                if(devis.name == contentTytleByEntityIds.get(devis.id)) devis.devis_genere__c = false;
                
            }
            update devisList;
        }
        
        List <Dossier_Sinistre__c> Dossiers = [SELECT id , name,statut__c,TECH_Last_AutoNumber_DevisEnCours__c,TECH_LastVersionNum_FinTravaux__c from Dossier_Sinistre__c where id in :DossierAssocieId];
        for(Dossier_Sinistre__c ds : Dossiers){
            
            if(!Label.StatutDossier_Nouveau.contains(ds.statut__c) && AvantRep == true){
                
                system.debug('Error en cours ');
                contentLinkErrors.get(ds.id).addError('');
                
            }else if(!Label.StatutDossier_Fintravaux.contains(ds.statut__c) && ApresRep == true){
                
                system.debug('Error fin travaux ');
                contentLinkErrors.get(ds.id).addError('');
                
            }
            
        }
        
        
    }
    
    public static void ChangeDocumentLink_Title(List<ContentDocumentLink> ContentDocumentLinks , Set<Id> new_CDL){
        
        
        Map<Id,ContentDocumentLink> CDL_ByEntityId = new Map<Id,ContentDocumentLink>();
        Map<Id,ContentDocumentLink> ContentDocument_ByCDL = new Map<Id,ContentDocumentLink>();
        
        for(ContentDocumentLink CD : ContentDocumentLinks)
        {
            ContentDocument_ByCDL.put(CD.ContentDocumentId , CD);
        }  
        
         // Only get Dossier_Sinistre__c linked to the contentDocumentLinks we're working with
            Set<Id> linkedDossierIds = new Set<Id>();
            for (ContentDocumentLink cd : contentDocumentLinks) {
                if (cd.LinkedEntityId != null) {
                    linkedDossierIds.add(cd.LinkedEntityId);
                }
            }
        
            Map<Id, Dossier_Sinistre__c> DSs = new Map<Id, Dossier_Sinistre__c>(
                [SELECT Id, Name
                 FROM Dossier_Sinistre__c
                 WHERE Id IN :linkedDossierIds]
            );
        
        Set<Id> Dossiers_Ids = DSs.keySet();
        
        List<ContentDocumentLink> CDL_Existing;
        Map<Id,ContentDocumentLink> CDL_ToTreat = new Map<Id,ContentDocumentLink>([SELECT id,ContentDocument.Title,ContentDocumentId,LinkedEntity.type,LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId in :ContentDocument_ByCDL.keySet() and Id in :new_CDL]); 
        
        system.debug('ContentDocument_ByCDL.keySet() : ' + ContentDocument_ByCDL.keySet());
        
        if(ContentDocument_ByCDL.keySet() != null){
            
            CDL_Existing = [SELECT id,ContentDocumentId FROM ContentDocumentLink WHERE linkedEntityId in :Dossiers_Ids AND ContentDocumentId in :ContentDocument_ByCDL.keySet() AND ( Id NOt in :CDL_ToTreat.keySet())];
            
        }
        
        SET<Id> CD_Ids_Of_existingCDL = new SET<Id>();
        
        for(ContentDocumentLink cdl : CDL_Existing)
            CD_Ids_Of_existingCDL.add(cdl.ContentDocumentId);
        
        
        for(ContentDocumentLink CD : CDL_ToTreat.values()){
            
            if(CD.LinkedEntity.Type == 'Dossier_Sinistre__c')
            {
                if(CD_Ids_Of_existingCDL.contains(CD.ContentDocumentId)){
                    CD.addError('');
                }
                else{
                    CDL_ByEntityId.put(CD.LinkedEntityId , CD); 
                }            
            }        
        }
        
        
        List <Dossier_Sinistre__c> DSList = [SELECT id , name,statut__c,TECH_Last_AutoNumber_DevisEnCours__c,TECH_LastVersionNum_FinTravaux__c from Dossier_Sinistre__c where id in :CDL_ByEntityId.keySet()];
        
        Map<ID , ContentDocument> CD_toupdate = new Map<id,ContentDocument>();
        
        for(Dossier_Sinistre__c DS : DSList){
            
            if(Label.StatutDossier_Nouveau.contains(DS.statut__c) && DS.TECH_Last_AutoNumber_DevisEnCours__c != null){
                
                DS.TECH_Last_AutoNumber_DevisEnCours__c++;
                String n = String.valueOf(DS.TECH_Last_AutoNumber_DevisEnCours__c);
                CDL_ByEntityId.get(DS.ID).ContentDocument.Title = n.length()== 1 ? 'Avant_reparation_00'+ n : n.length()==2 ? 'Avant_reparation_0'+ n : 'Avant_reparation_'+ n; 
                system.debug('title : ' + CDL_ByEntityId.get(DS.ID).ContentDocument.Title);                    
                CD_toupdate.put(CDL_ByEntityId.get(DS.ID).ContentDocumentid,CDL_ByEntityId.get(DS.ID).ContentDocument);
            }
            else if(Label.StatutDossier_Fintravaux.contains(DS.statut__c) && DS.TECH_LastVersionNum_FinTravaux__c != null){
                
                DS.TECH_LastVersionNum_FinTravaux__c++;
                String n = String.valueOf(DS.TECH_LastVersionNum_FinTravaux__c);
                CDL_ByEntityId.get(DS.ID).ContentDocument.Title = n.length()== 1 ? 'Apres_reparation_00'+n : n.length()==2 ? 'Apres_reparation_0'+n : 'Apres_reparation_'+ n; 
                CD_toupdate.put(CDL_ByEntityId.get(DS.ID).ContentDocumentid,CDL_ByEntityId.get(DS.ID).ContentDocument);                    
                
            }else{                                                            
                
                (CDL_ByEntityId.get(DS.ID)).addError('Vous ne pouvez pas ajouter des photos a ce stade !');
                system.debug('Vous ne pouvez pas ajouter des photos a ce stade !');
                //DS.addError('Vous ne pouvez pas ajouter des photos a ce stade !');
                
            }
            
            
        }
        
        if(DSList.size()>0)update DSList;
        //update CD_toupdate.values();
        if(CD_toupdate.size()>0)updateDocumentLink_Title(JSON.serialize(CD_toupdate.values()));
        
    }
    
    @Future
    public static void updateDocumentLink_Title(String DocumentsString)
    {
        if(!Test.isRunningTest()){
            
            List<ContentDocument> documents = (List<ContentDocument>)JSON.deserialize(DocumentsString, List<ContentDocument>.class);
            System.debug('Documents : ' + documents);
            update documents;
            
        }
    }
    
    
    
}