public with sharing class Ctrl047_GenerateCustomQuote {
    
    public Devis_sinistre__c devisSinistre {get; set;}
    public Dossier_Sinistre__c dossierSinistre {get; set;}
    public Map<String, Wrapper_ListElementDevis> elParType {get; set;}
    public Decimal tauxTVA {get; set;}
    public Decimal montantTaxable {get; set;}
    public Decimal montantTVA {get; set;}
    public Decimal totalNetTTC {get; set;}
    public String prixTotal {get; set;}
    public String accountName {get; set;}
    public String accountAdresse {get; set;}
    public Boolean showInfos {get; set;}
    public Set<String> photosAvantRep {get; set;}
    public Set<String> photosApresRep {get; set;}
    public Boolean showPhotosAvant {get; set;}
    public Boolean showPhotosApres {get; set;}
    
    public Ctrl047_GenerateCustomQuote(ApexPages.StandardController stdController){
        
        Id devisId = ((Devis_sinistre__c)stdController.getRecord()).id;  //'a21S8000000UaAvIAK';
        system.debug('devisId' + devisId);
        List<Devis_sinistre__c> listDevis = [SELECT id,Name,Num_devis__c, Numero_Devis__c, dossier__c, CreatedDate  FROM Devis_sinistre__c WHERE id = :devisId];
        if(listDevis != null && !listDevis.isEmpty()){
            showInfos = true;
            devisSinistre = listDevis.get(0);
            if(devisSinistre.dossier__c != null){
                
                //******************** Infos Devis ********************************************// 
                dossierSinistre = [SELECT id, Nom__c, Lead__r.LastName,Lead__r.FirstName, Lead__r.Address, KM__c,Nom_de_la_compagnie__c, Mode_de_paiement__c, Name, CreatedDate,  Marque__c, Modele__c, N_de_matricule__c, N_de_chassis__c, Date_de_1ere_mise_en_circulation__c, N_OR__c, Responsable_du_dossier__c,Account__c, Account__r.CAC_026_Code_client_Incadea__c, Account__r.isPersonAccount, Account__r.name, Account__r.FirstName, Account__r.LastName, Account__r.BillingAddress, Account__r.PersonMailingAddress, owner.name FROM Dossier_Sinistre__c WHERE id = :devisSinistre.dossier__c   ];
                system.debug('dossierSinistre : ' + dossierSinistre);
                
                // Check if the account is filled or not :
                if(dossierSinistre.Account__c != null){
                    system.debug(dossierSinistre.Account__c);
                    system.debug(dossierSinistre.Account__r.isPersonAccount);
                        if(dossierSinistre.Account__r.isPersonAccount){
                            accountName=dossierSinistre.Account__r.LastName + ' ' + dossierSinistre.Account__r.FirstName;
                            if(dossierSinistre.Account__r.BillingAddress != null){
                                accountAdresse =  dossierSinistre.Account__r.BillingAddress.getStreet() != null ? dossierSinistre.Account__r.BillingAddress.getStreet() + ', ' : '';
                                accountAdresse =  dossierSinistre.Account__r.BillingAddress.getState() != null ? accountAdresse + dossierSinistre.Account__r.BillingAddress.getState() + ', ' : accountAdresse;
                                accountAdresse =  dossierSinistre.Account__r.BillingAddress.getCity() != null ? accountAdresse + dossierSinistre.Account__r.BillingAddress.getCity() + ', ' : accountAdresse;
                                accountAdresse =  dossierSinistre.Account__r.BillingAddress.getCountry() != null ? accountAdresse + dossierSinistre.Account__r.BillingAddress.getCountry() + ', ' : accountAdresse;
                                accountAdresse = accountAdresse.substringBeforeLast(',');
                            }
                        }
                        else{
                            accountName=dossierSinistre.Account__r.Name;
                            if(dossierSinistre.Account__r.BillingAddress != null){
                                accountAdresse =  dossierSinistre.Account__r.BillingAddress.getStreet() != null ? dossierSinistre.Account__r.BillingAddress.getStreet() + ', ' : '';
                                accountAdresse =  dossierSinistre.Account__r.BillingAddress.getState() != null ? accountAdresse + dossierSinistre.Account__r.BillingAddress.getState() + ', ' : accountAdresse;
                                accountAdresse =  dossierSinistre.Account__r.BillingAddress.getCity() != null ? accountAdresse + dossierSinistre.Account__r.BillingAddress.getCity() + ', ' : accountAdresse;
                                accountAdresse =  dossierSinistre.Account__r.BillingAddress.getCountry() != null ? accountAdresse + dossierSinistre.Account__r.BillingAddress.getCountry() + ', ' : accountAdresse;
                                accountAdresse = accountAdresse.substringBeforeLast(',');
                            }
                        }
                
                    
                    // Check if the lead is filled or not :
                }else if(dossierSinistre.Lead__c != null){
                    accountName=dossierSinistre.Lead__r.LastName + ' ' + dossierSinistre.Lead__r.FirstName;
                     if(dossierSinistre.Lead__r.Address != null){
                                accountAdresse =  dossierSinistre.Lead__r.Address.getStreet() != null ? dossierSinistre.Lead__r.Address.getStreet() + ', ' : '';
                                accountAdresse =  dossierSinistre.Lead__r.Address.getState() != null ? accountAdresse + dossierSinistre.Lead__r.Address.getState() + ', ' : accountAdresse;
                                accountAdresse =  dossierSinistre.Lead__r.Address.getCity() != null ? accountAdresse + dossierSinistre.Lead__r.Address.getCity() + ', ' : accountAdresse;
                                accountAdresse =  dossierSinistre.Lead__r.Address.getCountry() != null ? accountAdresse + dossierSinistre.Lead__r.Address.getCountry() + ', ' : accountAdresse;
                                accountAdresse = accountAdresse.substringBeforeLast(',');
                            }
                }else{
                    accountName= dossierSinistre.Nom__c;
                }
                List<Element_de_devis_sinistre__c> elementsDevis = [SELECT id, Type__c, Prix__c, Prix_net__c, Prix_total_HT__c, Remise_PR_MO__c,  Quantite__c,    Reference__c,Designation__c   FROM Element_de_devis_sinistre__c WHERE Devis_sinistre__c =:devisId ORDER BY Type__c ];
                
                if(elementsDevis != null && !elementsDevis.isEmpty()){ 
                    elParType = new Map<String, Wrapper_ListElementDevis>();
                    totalNetTTC = 0;
                    tauxTVA = Decimal.valueOf(Label.devis_TauxTVA);
                    montantTaxable = 0;
                    for(Element_de_devis_sinistre__c el : elementsDevis){
                        if(elParType.ContainsKey(el.Type__c)){
                            elParType.get(el.Type__c).liste_ED.add(el);
                            elParType.get(el.Type__c).TotatlHT += el.Prix_total_HT__c;
                            montantTaxable += el.Prix_total_HT__c;
                        }
                        else{
                            elParType.put(el.Type__c, new Wrapper_ListElementDevis(el.Type__c, new List<Element_de_devis_sinistre__c>{el}, el.Prix_total_HT__c ) ); 
                            montantTaxable += el.Prix_total_HT__c;
                        }
                        
                    }
                    montantTVA = ((montantTaxable*tauxTVA)/100).SetScale(2);
                    totalNetTTC = (montantTaxable + montantTVA).SetScale(2);
                    prixTotal = (NumberToWord.convertToFr(totalNetTTC+'','Dirhams','Centimes')).toUpperCase('fr');
                }
                
          		system.debug('µµµµµµµµµµµµµµµµµµµ photos avant reparation **************************');
                
                //***************** Photos Avant et Après la réparation *******************************//
                List<ContentDocumentLink> cdls = [SELECT id, ContentDocumentId, ContentDocument.Title FROM ContentDocumentLink WHERE linkedEntityId = :devisSinistre.dossier__c and ( ContentDocument.Title like 'Avant_reparation_%' or  ContentDocument.Title like 'Apres_reparation_%')];
                SET<Id> cdIds_avantRep = new SET<Id>();
                SET<Id> cdIds_apresRep = new SET<Id>();
                
                for(ContentDocumentLink cdl : cdls){
                    if(cdl.ContentDocument.Title.contains('Avant_reparation_') ){
                        cdIds_avantRep.add(cdl.ContentDocumentId);
                    }
                    else if (cdl.ContentDocument.title.contains('Apres_reparation_')){
                        cdIds_apresRep.add(cdl.ContentDocumentId);
                    }
                    
                }
                
                photosAvantRep = (new Map<String, ContentVersion>([SELECT id FROM ContentVersion WHERE ContentDocumentId in :cdIds_avantRep and islatest = true ])).KeySet();
                photosApresRep = (new Map<String, ContentVersion>([SELECT id FROM ContentVersion WHERE ContentDocumentId in :cdIds_apresRep and isLatest = true ])).KeySet();
                
             
                showPhotosAvant = photosAvantRep != null && photosAvantRep.size() > 0 ? true : false;
                showPhotosApres = photosApresRep != null && photosApresRep.size() > 0 ? true : false;
               
               system.debug('photosAvantRep ' + photosAvantRep); 
                system.debug('photosApresRep ' + photosApresRep); 
                
                system.debug('photosAvantRep ' + showPhotosAvant); 
                system.debug('photosApresRep ' + showPhotosApres); 
                
             
            }
            
            
            
        }
        else showInfos = false;
        
    }   
    
    @AuraEnabled 
    public static Id saveDevisPDF(Id devisId){ 
        
        PageReference pdfPage = new PageReference('/apex/VF047_GenerateCustomQuote?id=' + devisId);
        
        Devis_Sinistre__c devis = [SELECT id,Name,Devis_genere__c from Devis_Sinistre__c where id =: devisId limit 1];     
        
            if(devis.Devis_genere__c == false){
                ContentVersion cont = new ContentVersion();
                
                cont.Title = devis.Name;
                cont.PathOnClient = 'file.pdf';
                
				try {

                    cont.VersionData = pdfPage.getContentAsPdf();
                    
                    } catch (VisualforceException e) {
                        
                    cont.VersionData = Blob.valueOf('For unit test ! ');
                    
                    }				
                cont.Origin = 'C';
                cont.Tech_isDevisSinistre__c = true;
                insert cont;             
                ContentVersion contentdoc = [SELECT id,VersionNumber,ContentDocumentId, Title  FROM ContentVersion where Id = :cont.Id limit 1];          
                system.debug('## 1 ## contentdoc version : ' + contentdoc.VersionNumber);
                
                ContentDocumentLink link = new ContentDocumentLink();
                link.LinkedEntityId = devisId;
                link.ContentDocumentId = contentdoc.ContentDocumentId;
                link.ShareType = 'I';
                link.Visibility = 'AllUsers';
                insert link; 
                
             
                devis.Devis_genere__c = true; 
                update devis;
                
                // Génère une nouvelle version du public link
                ContentDistribution distribution = new ContentDistribution(
                    Name = contentdoc.Title,
                    ContentVersionId = contentdoc.Id,
                    PreferencesAllowViewInBrowser = true,
                    PreferencesLinkLatestVersion = true,
                    PreferencesNotifyOnVisit = false,
                    PreferencesPasswordRequired = false,
                    PreferencesAllowOriginalDownload = true
                );
                insert distribution;
                
                // Récupérer la dernière version du document
                ContentDistribution cd = [
                    SELECT Id, ContentDownloadUrl 
                    FROM ContentDistribution 
                    WHERE Id = :distribution.Id
                ];
                
                // Mettre à jour le devis avec le lien
                Devis_Sinistre__c devisToUpdate = [
                    SELECT Id, Lien_PDF_Devis__c
                    FROM Devis_Sinistre__c
                    WHERE Id = :devisId
                    LIMIT 1
                ];
                devisToUpdate.Lien_PDF_Devis__c = cd.ContentDownloadUrl;
                update devisToUpdate;


                
                return cont.Id;
                
           }
            else{  
                
                
                ContentDocumentLink CDL = [Select id, ContentDocumentId, ContentDocument.LatestPublishedVersionId from ContentDocumentLink where LinkedEntityId =: devis.id AND ContentDocument.title = :devis.name ];
                ContentVersion contV = new ContentVersion();
                
                contV.Title = devis.Name;
                contV.ContentDocumentId = CDL.ContentDocumentId;
                contV.PathOnClient = 'file.pdf';
                try {
					contV.VersionData = pdfPage.getContentAsPdf();
                    
                    } catch (VisualforceException e) {
                        
                    contV.VersionData = Blob.valueOf('For unit test ! ');
                    
                    }                
                contV.Origin = 'C';
                contV.Tech_isDevisSinistre__c = true;
                
                insert contV; 
                
                ContentVersion contentdoc = [SELECT id,VersionNumber,ContentDocumentId,Title FROM ContentVersion where Id = :contV.Id limit 1];          
                system.debug('## 2 ## contentdoc version : ' + contentdoc.VersionNumber);
                
                // Génère une nouvelle version du public link
                ContentDistribution distribution = new ContentDistribution(
                    Name = contentdoc.Title,
                    ContentVersionId = contentdoc.Id,
                    PreferencesAllowViewInBrowser = true,
                    PreferencesLinkLatestVersion = true,
                    PreferencesNotifyOnVisit = false,
                    PreferencesPasswordRequired = false,
                    PreferencesAllowOriginalDownload = true
                );
                insert distribution;
                
                // Récupérer la dernière version du document
                ContentDistribution cd = [
                    SELECT Id, ContentDownloadUrl 
                    FROM ContentDistribution 
                    WHERE Id = :distribution.Id
                ];
                
                // Mettre à jour le devis avec le lien
                Devis_Sinistre__c devisToUpdate = [
                    SELECT Id, Lien_PDF_Devis__c
                    FROM Devis_Sinistre__c
                    WHERE Id = :devisId
                    LIMIT 1
                ];
                devisToUpdate.Lien_PDF_Devis__c = cd.ContentDownloadUrl;
                update devisToUpdate;

                
            }
       
        return null;
        
    }
    
        
    
    public class Wrapper_ListElementDevis{
        public String type_ED{get; set;}
        public List<Element_de_devis_sinistre__c> liste_ED {get; set;}
        public Decimal totatlHT {get; set;}
        public Wrapper_ListElementDevis(String type_ED, List<Element_de_devis_sinistre__c> liste_ED, Decimal totatlHT ){
            this.type_ED = type_ED;
            this.liste_ED = liste_ED;
            this.totatlHT = totatlHT;
            
        }
        
    }
    
    public class EmailInfo{ 
        @AuraEnabled
        public String toAdresse {get; set;}
        @AuraEnabled
        public String ccAdresse {get; set;}
        @AuraEnabled
        public String bccAdresse {get; set;}
        @AuraEnabled
        public String attachedFileId {get; set;}
        @AuraEnabled
        public String subject {get; set;}
        @AuraEnabled
        public String body {get; set;}
        @AuraEnabled
        public String whoId {get; set;}
        
    }
    
    
    
}