public without sharing class DevisSinistre_Handler {
    
    
    public static void GenererLigneDevis(List<Devis_sinistre__c> DevisSinistreList){
        
        Set<Id > DossiersIds = new Set<Id>();  
        Map<Id , List<Ligne_du_dossier_sinistre__c>> LignesDossierByDossier = new Map<Id , List<Ligne_du_dossier_sinistre__c>>();
        
        List<Element_de_devis_sinistre__c> ElementDevisToInsert = new List<Element_de_devis_sinistre__c>();
        Id PieceRechangeRT = Schema.SObjectType.Ligne_du_dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Piece_de_rechange').getRecordTypeId();
        Id PieceRechangeMO = Schema.SObjectType.Ligne_du_dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Main_d_oeuvre').getRecordTypeId();
        
        for(Devis_sinistre__c devis : DevisSinistreList){
            
            DossiersIds.add(devis.dossier__c);            
        }
        
        List<Ligne_du_dossier_sinistre__c> LignedossierList = [SELECT id,Name,Dossier_Sinistre__c,Dossier_Sinistre__r.Remise_MO__c,Dossier_Sinistre__r.Remise_PR__c,Prix_PR_final__c ,D_signation_MO_PI__c,Designation_MO_PI__c,Prix_MO_PI__c,Prix_MO_PI_rechange__c,Quantite__c,RecordTypeId,RecordType.Name,Reference_MO_PI__c,Reference_piece_de_rechange__c,Reserve_au_cours_des_travaux__c,Reference_piece_de_rechange__r.Name, Reference_piece_de_rechange__r.Ref_ETKA__c from Ligne_du_dossier_sinistre__c where Dossier_Sinistre__c in : DossiersIds AND retirer_des_elements_de_devis__c = false];
        
        for(Ligne_du_dossier_sinistre__c ld : LignedossierList){
            
            
            if(!LignesDossierByDossier.containskey(ld.Dossier_Sinistre__c)){
                
                LignesDossierByDossier.put(ld.Dossier_Sinistre__c , new List<Ligne_du_dossier_sinistre__c>{ld});
                
            }else{
                
                LignesDossierByDossier.get(ld.Dossier_Sinistre__c).add(ld);
            }
        
        }     
        
        
        for(Devis_sinistre__c ds : DevisSinistreList){
  
            if(LignesDossierByDossier.get(ds.dossier__c) != null && LignesDossierByDossier.get(ds.dossier__c).size() > 0)
            {
                if(LignesDossierByDossier.get(ds.dossier__c).get(0).Dossier_Sinistre__r.Remise_PR__c == null || LignesDossierByDossier.get(ds.dossier__c).get(0).Dossier_Sinistre__r.Remise_MO__c == null) 
                    ds.addError('Merci de saisir les remises (PDR & MO) avant de créer le devis.');
                else
                	for(Ligne_du_dossier_sinistre__c lignedossier : LignesDossierByDossier.get(ds.dossier__c)){
                    
                    	Element_de_devis_sinistre__c elementDevis = new Element_de_devis_sinistre__c(Reference__c = lignedossier.RecordTypeId == PieceRechangeRT ? lignedossier.Reference_piece_de_rechange__r.Name : lignedossier.Reference_MO_PI__c,
                                                                                                 Ref_ETKA__c = lignedossier.RecordTypeId == PieceRechangeRT ? lignedossier.Reference_piece_de_rechange__r.Ref_ETKA__c : lignedossier.Reference_MO_PI__c,
                                                                                                 Devis_sinistre__c = ds.id,
                                                                                                 //Remise__c = lignedossier.RecordTypeId == PieceRechangeRT ? lignedossier.Dossier_Sinistre__r.Remise_PR__c : lignedossier.RecordTypeId == PieceRechangeMO ? lignedossier.Dossier_Sinistre__r.Remise_MO__c : null,
                                                                                                 Designation__c = lignedossier.RecordTypeId == PieceRechangeRT ? lignedossier.D_signation_MO_PI__c : lignedossier.Designation_MO_PI__c,
                                                                                                 Prix__c = lignedossier.RecordTypeId == PieceRechangeRT ? lignedossier.Prix_PR_final__c  : lignedossier.Prix_MO_PI__c,
                                                                                                 Quantite__c = lignedossier.Quantite__c,
                                                                                                 Reserve_au_cours_des_travaux__c = lignedossier.Reserve_au_cours_des_travaux__c, 
                                                                                                 Type__c = lignedossier.recordtype.Name
                                                                                                 );
                     	ElementDevisToInsert.add(elementDevis);
    
                	}
            } 
            else 
            {
                ds.addError('Merci de saisir les pièces de rechanges, MO et peintures avant de créer le devis.');
            }
        }
        
        
       insert ElementDevisToInsert; 
        
    } 
    
    public static void ActiverDevis(List<Devis_sinistre__c> DevisSinistreList){
       Set<Id> DossierIds = new Set<Id>();
       List <Devis_sinistre__c> DevisToDesactivate = new List<Devis_sinistre__c>();
       Map<Id,Devis_sinistre__c> DevisBloquantMap = new Map<Id,Devis_sinistre__c>();
 
       for(Devis_sinistre__c devis : DevisSinistreList){

            DossierIds.add(devis.Dossier__c);
        }
        
        List<Devis_sinistre__c> DevisDossiers = [SELECT id, name, Actif__c, statut__c,dossier__c from Devis_sinistre__c where dossier__c in :DossierIds order by createddate desc];
        
        for(Devis_sinistre__c devis : DevisDossiers){
            
            if(!DevisBloquantMap.containsKey(devis.Dossier__c)){
                
                if(devis.Statut__c != 'Rejete en interne' && devis.Statut__c != 'Devis annulé' && 
                   devis.Statut__c != 'Accord expert avec reserve' &&  devis.Statut__c != 'Refus expert' && 
                   devis.Statut__c != 'Refus client' && devis.Statut__c != 'Reforme' && devis.Statut__c != 'Réserves au cours des travaux'&&
                   devis.Statut__c != 'Forfait' && devis.Statut__c != 'Garage agréé'){
                    
                    DevisBloquantMap.put(devis.Dossier__c , devis);
                    
                }
                 
            }          
            
        }
        
        
        for(Devis_sinistre__c devis : DevisSinistreList){
            
            if(DevisBloquantMap.get(devis.Dossier__c) != null){
                
                //works on classic!
                
				/*String link = '<a href="https://team-force-cac--preprod18.lightning.force.com/'+DevisBloquantMap.get(devis.Dossier__c).Id+'" target="_blank"><h4>' + DevisBloquantMap.get(devis.Dossier__c).Name + '</h4></a>';
 				devis.addError('Impossible de créer le devis, veuillez continuer sur le devis : '+link , false);*/
				devis.addError('Impossible de créer le devis, veuillez continuer sur le devis : '+ DevisBloquantMap.get(devis.Dossier__c).Name);
            }
        }
        
        List <Devis_sinistre__c> DevisInactifs = [SELECT id , name,Statut__c,Actif__c,Dossier__c from Devis_sinistre__c where (NOT id in : DevisSinistreList) and Dossier__c in :DossierIds];
        
        if(DevisInactifs.size() > 0 ){
            for(Devis_sinistre__c devisInactif : DevisInactifs){
                
                devisInactif.Actif__c = false;
                DevisToDesactivate.add(devisInactif);
                
            }
        }
        
        update DevisToDesactivate;
    }
    
    public static void MajStatutDossier(List<Devis_sinistre__c> DevisSinistreList){
        
        Set<Id> DossiersIds = new Set<Id>();
        List<Devis_sinistre__c> DevisSuiteRAT = new List<Devis_sinistre__c>();
        List<Statut_Dossier_Sinistre__mdt> DossierMapping = [Select id,MasterLabel,Statut_Dossier__c from Statut_Dossier_Sinistre__mdt];
        Map<String,String> picklistMap = new Map<String,String>();
        
        
        for(Integer i = 0 ; i<DossierMapping.size() ; i++){
        
            picklistMap.put(DossierMapping[i].MasterLabel,DossierMapping[i].Statut_Dossier__c);       
        
        }
        
        
        for(Devis_sinistre__c devis : DevisSinistreList){
  
			DossiersIds.add(devis.Dossier__c);  
            if(devis.DossierStatus__c == 'Réserves au cours des travaux'){
                DevisSuiteRAT.add(devis);              
            }
            
        }
        
        
        Map<Id , Dossier_Sinistre__c> DossiersMap = new Map<Id , Dossier_Sinistre__c>([SELECT id , name, statut__c from Dossier_Sinistre__c where id in: DossiersIds]);
		system.debug('HERE 2 : ' + DossiersMap.keyset() + ' _DevisSinistreList_ ' + DevisSinistreList);
        
        for(Devis_sinistre__c devis : DevisSinistreList){
             
            system.debug('HERE 3 : ' + devis.Statut__c + ' ,DossiersMap.get(devis.Dossier__c).Statut__c ' + DossiersMap.get(devis.Dossier__c).Statut__c + '_picklistMap.get(devis.Statut__c)_' + picklistMap.get(devis.Statut__c));
            DossiersMap.get(devis.Dossier__c).Statut__c = picklistMap.get(devis.Statut__c);
            
        }
        
        for(Devis_sinistre__c devis : DevisSuiteRAT){
            devis.Devis_sous_reserve__c = true;
        }
         
        update DossiersMap.values();
        
        
    }
    
    public static void RenseignerRemise(List<Devis_sinistre__c> DevisSinistreList)
    {
        Set<Id> DossiersIds = new Set<Id>();
        for(Devis_sinistre__c devis : DevisSinistreList){

            DossiersIds.add(devis.Dossier__c);
        }
        
        Map<Id , Dossier_Sinistre__c> DossiersMap = new Map<Id , Dossier_Sinistre__c>([SELECT id , name, Remise_MO__c , Remise_PR__c  from Dossier_Sinistre__c where id in: DossiersIds]);

        for(Devis_sinistre__c devis : DevisSinistreList){
            
            devis.Remise_PR__c = DossiersMap.get(devis.Dossier__c).Remise_PR__c;
            devis.Remise_MO__c = DossiersMap.get(devis.Dossier__c).Remise_MO__c;
            
        }
    }
    
    public static void MAJAncienStatut(List<Devis_sinistre__c> DevisSinistreList){
        
        for(Devis_sinistre__c devis : DevisSinistreList){
            devis.Ancien_statut__c = devis.DossierStatus__c; 
            
        }
    }
  
   /* public static void MAJRecordType(List<Devis_sinistre__c> devisSinistreList){
        Set<Id> dossiersId = new Set<Id>();
        Id devis_RT = Schema.SObjectType.Devis_sinistre__c.getRecordTypeInfosByDeveloperName().get('Devis_sinistre_Read_only').getRecordTypeId();
        Id dossier_RT = Schema.SObjectType.Dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Dossier_sinistre_Read_only').getRecordTypeId();
        for(Devis_sinistre__c devis :devisSinistreList ){
            devis.RecordTypeId = devis_RT;
            dossiersId.add(devis.Dossier__c);
        }
        
        List<Dossier_sinistre__c> dossiers = [SELECT id, RecordTypeId from Dossier_sinistre__c WHERE id in :dossiersId];
        if(!dossiers.isEmpty()){
            for(Dossier_sinistre__c dossier : dossiers ){
                dossier.RecordTypeId = dossier_RT ;
            }
            update dossiers;
        }
    }*/
   /* public static void MAJRecordType_All_RO(List<Devis_sinistre__c> devisSinistreList){
        Set<Id> dossiersId = new Set<Id>();
        Id devis_AllRO_RT = Schema.SObjectType.Devis_sinistre__c.getRecordTypeInfosByDeveloperName().get('Devis_sinitsre_All_Read_only').getRecordTypeId();
        Id dossier_AllRO_RT = Schema.SObjectType.Dossier_sinistre__c.getRecordTypeInfosByDeveloperName().get('Dossier_sinistre_All_Read_only').getRecordTypeId();
        
        for(Devis_sinistre__c devis :devisSinistreList ){
            devis.RecordTypeId = devis_AllRO_RT;
            dossiersId.add(devis.Dossier__c);
        }
        
        List<Dossier_sinistre__c> dossiers = [SELECT id, RecordTypeId,statut__c from Dossier_sinistre__c WHERE id in :dossiersId];
        
        if(!dossiers.isEmpty()){
            for(Dossier_sinistre__c dossier : dossiers ){
                dossier.RecordTypeId = dossier_AllRO_RT;                         
            }
            update dossiers;
        }
    }*/
}