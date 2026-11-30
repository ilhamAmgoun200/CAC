public with sharing class CAC_016_DocumentApprobationPaiement {
    
    public CAC_015_Demande_de_paiement_de_support__c DemandePaiement  {get; set;}
    public Map<String,String> Approbations {get; set;}
	public List<String> orderApprobation {get; set;}

    
    
    public CAC_016_DocumentApprobationPaiement(ApexPages.StandardController stdController)
    {
        
        Approbations = new Map<String,String>();
        orderApprobation = new List<String>();
            
        Id DemandePaiementId = ((CAC_015_Demande_de_paiement_de_support__c)stdController.getRecord()).id;
        
        DemandePaiement = [SELECT id,CAC_004_Demande_de_support__r.CAC_003_Concession__c,CAC_004_Demande_de_support__r.CAC_020_Marque__c,
        CAC_008_Modele__c,CAC_012_N_de_chassis__c,CAC_016_Prix_conseiller_actuel__c,CAC_019_Remise_prix_conseiller__c,
        CAC_020_Remise_prix_conseiller_en_MAD__c,CAC_017_Prix_pulic_actuel__c,CAC_018_Produit__c,CAC_015_Opportunite__c,CAC_013_N_de_facture_definitive__c,
        CAC_022_Subventionne__c,Valeur_d_exoneration__c,CAC_025_Valeur_de_la_subvention__c,CAC_003_Date_soumission_pour_approbation__c,CAC_004_Demande_de_support__r.CAC_023_Montant_de_support__c,createddate,
        CAC_021_Statut__c,CAC_001_Active__c,CAC_005_Etat_de_chassis__c,Name,CAC_010_Nom_du_compte__c,CAC_004_Demande_de_support__r.CAC_006_Stock__r.CAC_143_Opportunite__r.CAC_107_prix_vente_public_cle_main__c,
        CAC_004_Demande_de_support__r.CAC_016_Justif_du_support__c,CAC_004_Demande_de_support__r.Recordtype.Name, CAC_004_Demande_de_support__r.CAC_006_Stock__r.CAC_159_Produit__r.CAC_017_Finition__c, CAC_004_Demande_de_support__r.CAC_040_Type_de_support__c,
		CAC_004_Demande_de_support__r.Code_action__c
                           FROM CAC_015_Demande_de_paiement_de_support__c where id =: DemandePaiementId]; 
        
        
        ProcessInstance [] op = [SELECT LastActorId,LastActor.Name, (SELECT Id, ActorId,OriginalActor.Name,createddate FROM Steps WHERE StepStatus = 'Approved' Order BY createddate ASC)
                                 FROM ProcessInstance WHERE TargetObjectId =: DemandePaiementId ];
        
        
        for (ProcessInstance op1 : op) {
            
            for (ProcessInstanceStep pis : op1.steps) {
                
                Approbations.put(pis.OriginalActor.Name,pis.createddate.format('dd/MM/yyyy'));
                                
            }
        }    
        
       orderApprobation.addAll(Approbations.keySet());	
 
       String myGeneratedFileName = 'Demande de support pour vente de châssis.pdf';
       Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+myGeneratedFilename);
        
    }
    
    public PageReference CheckValidity(){
        
        PageReference pr;
        
        if(DemandePaiement.CAC_001_Active__c == true && DemandePaiement.CAC_021_Statut__c == 'Approuvée' && DemandePaiement.CAC_005_Etat_de_chassis__c == 'Livré'){
		
            pr = new PageReference('/apex/CAC_009_Demande_paiment_Support?id=' + DemandePaiement.Id);            
            savePDF(DemandePaiement.Id, pr);
        }else{
            
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'Vous ne pouvez pas générer ce document ! Vérifiez que la demande est : Active et Approuvée avec un état Livré du châssis'));
            
        }
        
        return pr;
    }    
    
    

	public static void savePDF(Id DmdPaiementId , PageReference pg){
        
        
        CAC_015_Demande_de_paiement_de_support__c DmPaiement = [select id,CAC_023_TECH_DocPaiementGenere__c from CAC_015_Demande_de_paiement_de_support__c where id =: DmdPaiementId];
        
        if(!DmPaiement.CAC_023_TECH_DocPaiementGenere__c){
            
            ContentVersion cont = new ContentVersion();        
            cont.Title = 'Document d\'approbation Paiement Support';
            cont.PathOnClient = 'Document_approbation_Paiement_Support.pdf';
            cont.Origin = 'C';
            if (!Test.isRunningTest()){
                
                cont.VersionData = pg.getContentAsPDF(); 
            }
            else{
                cont.VersionData = Blob.valueof('For Unit test !');
            }  
            
            insert cont;
            
            ContentVersion contentdoc = [SELECT id,VersionNumber,ContentDocumentId FROM ContentVersion where Id = :cont.Id limit 1];
            
            ContentDocumentLink link = new ContentDocumentLink();
            link.LinkedEntityId = DmdPaiementId;
            link.ContentDocumentId = contentdoc.ContentDocumentId;
            link.ShareType = 'I';
            link.Visibility = 'AllUsers';
            insert link; 
            
            DmPaiement.CAC_023_TECH_DocPaiementGenere__c = true;
            update DmPaiement;
            
        }
        
        else{
            
            
            ContentDocumentLink CDL = [Select id, ContentDocumentId, ContentDocument.LatestPublishedVersionId from ContentDocumentLink where LinkedEntityId =: DmdPaiementId AND ContentDocument.title like '%Paiement Support%'];
            ContentVersion contV = new ContentVersion();
            
            contV.Title = 'Document d\'approbation Paiement Support';
            contV.ContentDocumentId = CDL.ContentDocumentId;
            contV.PathOnClient = 'Document_approbation_Paiement_Support.pdf';
            try {
                contV.VersionData = pg.getContentAsPdf();
                
            } catch (VisualforceException e) {
                
                contV.VersionData = Blob.valueOf('For unit test ! ');
                
            }                
            contV.Origin = 'C';            
            insert contV; 
            
            ContentVersion contentdoc = [SELECT id,VersionNumber,ContentDocumentId FROM ContentVersion where Id = :contV.Id limit 1];          
            system.debug('Nouvelle Verison Number : ' + contentdoc.VersionNumber);
            
        }
    }
}