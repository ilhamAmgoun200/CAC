public class CAC_006_ProformaController {
    public Quote devis {get;set;}
    public boolean AfficheAcompte {get;set;}
    public list<QuoteLineItem> quoteLines {get;set;}
    public String DateBon {get;set;}
    public String createDateProforma {get;set;}
    public User utilisateur {get;set;}
    public CAC_021_Impression__c succursale {get;set;}
    public CAC_021_Impression__c marque {get;set;}
    public CAC_021_Impression__c logo {get;set;}
    public CAC_021_Impression__c ice {get;set;}
    public Boolean proforma {get;set;}
    public Boolean bonDeCommande {get;set;}
    public Boolean grandCompte {get;set;}
    public List<QuoteLineItemWrapper> quotelineItemWrappers { get; set; }
    
    public CAC_006_ProformaController(){
                
        proforma = false;
        bonDeCommande = false;
        grandCompte = false;
        succursale = new CAC_021_Impression__c ();
        ice = new CAC_021_Impression__c ();
        logo = new CAC_021_Impression__c();
        marque = new CAC_021_Impression__c();
        utilisateur = [select Name ,Email,Phone, CAC_004_Region__c ,CAC_001_Societe__c, CAC_008_Succursale__c  ,CompanyName from User where Id =: Userinfo.getUserId() limit 1];
        AfficheAcompte = false; 
        Datebon = String.ValueOf(Date.today().day())+'/';
        
        if(date.today().month()<10) 
            Datebon+=String.ValueOf(date.today().month());
        else
            Datebon+=String.ValueOf(date.today().month());
           
        Datebon+='/'+ String.ValueOf(date.today().year());quoteLines = new list<QuoteLineItem>();
        Id accid=Apexpages.currentPage().getParameters().get('id');
        
        devis = [select OpportunityId ,Opportunity.CAC_040_Mode_de_reglement__c,
                 Opportunity.CAC_110_organisme_de_credit__c ,Opportunity.Account.Name ,Opportunity.CAC_004_Marque__c, Opportunity.Nombre_de_marque_grand_compte__c, Opportunity.CAC_138_Marque__c,
                 Opportunity.CAC_066_Droitsproportionnels__c,CAC_020_Remise_pourcentage__c,Opportunity.CAC_072_Fraisdimmatriculation__c, Opportunity.Account.BillingCity ,
                 Opportunity.Account.BillingStreet , Opportunity.Account.BillingPostalcode ,
                 Opportunity.Account.BillingCountry ,Name ,Contact.Name , QuoteNumber , BillingName , 
                 BillingCity ,BillingStreet , BillingPostalCode , BillingCountry ,CAC_001_Montant_acompte__c,
                 Opportunity.CAC_049_TVA_sur_DP_applicable__c ,RecordType.DeveloperName,CAC_003_Prix_vehicule_HT__c,CAC_009_Prix_public_cl_en_main_hors_DP__c	,
                 CAC_004_Frais_de_mise_en_service_HT__c,CAC_009_Total_vehicule_s_HT_Hors_DP_FI__c,CAC_010_TVA_Total_vehicule_s_HT__c,
                 CAC_011_Prix_de_vehicule_s_TTC__c,CAC_012_Droit_proportionnel__c,CAC_014_TVA_Droits_proportionnels__c,CAC_015_Frais_d_immatriculation__c,
                 CAC_016_Prix_de_vente_cl_en_main__c,CreatedDate,Opportunity.Account.RecordType.DeveloperName,
                 CAC_004_Type_d_acompte__c, CAC_002_Date_de_depot__c ,Email ,Phone, Opportunity.Account.CAC_026_Code_client_Incadea__c  from Quote where Id =: accid limit 1];
        
        createDateProforma = String.ValueOf(devis.CreatedDate.day())+'/';
        createDateProforma += String.ValueOf(devis.CreatedDate.month());
        createDateProforma+='/'+ String.ValueOf(devis.CreatedDate.year());

        // Check if Grand compte
        if(devis.Opportunity.Account.RecordType.DeveloperName !='CAC_Particulier')
        grandCompte = true;
       

        if(devis.RecordType.DeveloperName =='Bon_de_commande')
        bonDeCommande = true;
        if(devis.RecordType.DeveloperName =='CAC_Proforma')
        proforma = true;
        
        quoteLines = [select CAC_011_Frais_de_mise_en_service_HT__c,Product2Id ,Prix_de_vente_remise__c,Prix_peinture_remis_e__c,
                       CAC_043_Garniture__r.Name ,Product2.CAC_030_marque__c, Product2.Name,CAC_002_Designation__c,
                      CAC_042_Couleur_exterieure__r.Name ,CAC_009_Frais_d_immatriculation__c, CAC_001_Type__c, CAC_024_Prix_option_remise__c, CAC_Prix_de_vente_cl_en_main__c,
                      Product2.CAC_028_Puissance_fiscale__c  
                      from QuoteLineItem where QuoteId =: devis.Id];

        quotelineItemWrappers = new List<QuoteLineItemWrapper>();
        for (QuoteLineItem item : quoteLines) {
            String designation = item.CAC_002_Designation__c;
            Decimal prixPeinture;
            Decimal prixVente;
            Decimal fraisImmatriculation;
            Decimal fraisMiseEnService;
            Decimal prixCEM;
            
            if (item.CAC_001_Type__c == 'Produit') {
                prixVente = (item.Prix_de_vente_remise__c != null ? item.Prix_de_vente_remise__c / 1.2 : 0);
                prixPeinture = (item.Prix_peinture_remis_e__c != null ? item.Prix_peinture_remis_e__c / 1.2 : 0);
                fraisImmatriculation = (item.CAC_009_Frais_d_immatriculation__c != null ? item.CAC_009_Frais_d_immatriculation__c : 0);
                fraisMiseEnService = (item.CAC_011_Frais_de_mise_en_service_HT__c != null ? item.CAC_011_Frais_de_mise_en_service_HT__c : 0);
                prixCEM = item.CAC_Prix_de_vente_cl_en_main__c;
                designation = designation + ' '+item.Product2.CAC_028_Puissance_fiscale__c+' CV';
            } else if (item.CAC_001_Type__c == 'Option') {
                prixVente = (item.CAC_024_Prix_option_remise__c != null ? item.CAC_024_Prix_option_remise__c / 1.2 : 0);
            }
            
            quotelineItemWrappers.add(new QuoteLineItemWrapper(designation, prixPeinture, prixVente, fraisImmatriculation, fraisMiseEnService,prixCEM));
        }
                
        

        if(devis.CAC_001_Montant_acompte__c != null && devis.CAC_001_Montant_acompte__c != 0 ){
            AfficheAcompte = true;
        }
        succursale = [ select id, CAC_003_Header__c, CAC_004_Footer__c, CAC_001_Cachet__c, CAC_002_ICE__c, CAC_005_Type__c, CAC_007_Succursale__c, CAC_008_Conditions_Generale_bon_commande__c,CAC_006_Marque__c,  Name from CAC_021_Impression__c  where CAC_007_Succursale__c =:utilisateur.CAC_008_Succursale__c limit 1 ];
        system.debug('imp'+succursale);
        
        
        if(devis.Opportunity.Account.RecordType.DeveloperName =='CAC_Particulier')
        marque = [ select id, CAC_003_Header__c, CAC_004_Footer__c, CAC_001_Cachet__c, CAC_002_ICE__c, CAC_005_Type__c, CAC_007_Succursale__c, CAC_008_Conditions_Generale_bon_commande__c,CAC_006_Marque__c,  Name from CAC_021_Impression__c  where CAC_006_Marque__c =: devis.Opportunity.CAC_004_Marque__c limit 1 ];
        system.debug('marque de lopp  = '+marque);
        if(devis.Opportunity.Account.RecordType.DeveloperName !='CAC_Particulier' && devis.Opportunity.Nombre_de_marque_grand_compte__c == 1){

                    marque = [ select id, CAC_003_Header__c, CAC_004_Footer__c, CAC_001_Cachet__c, CAC_002_ICE__c, CAC_005_Type__c, CAC_007_Succursale__c, CAC_008_Conditions_Generale_bon_commande__c,CAC_006_Marque__c,  Name from CAC_021_Impression__c  where CAC_006_Marque__c =: devis.Opportunity.CAC_138_Marque__c limit 1 ];
        }

        
       
        
        
        
       if(quoteLines!=null)
        logo = [ select id, CAC_003_Header__c, CAC_004_Footer__c, CAC_001_Cachet__c, CAC_002_ICE__c, CAC_005_Type__c, CAC_007_Succursale__c, CAC_008_Conditions_Generale_bon_commande__c,CAC_006_Marque__c,  Name from CAC_021_Impression__c  where CAC_006_Marque__c =: quoteLines[0].Product2.CAC_030_marque__c limit 1 ];
        
        
    }

    public class QuoteLineItemWrapper {
        public String designation { get; set; }
        public Decimal prixPeinture { get; set; }
        public Decimal prixVente { get; set; }
        public Decimal fraisImmatriculation { get; set; }
        public Decimal fraisMiseEnService { get; set; }
        public Decimal prixCEM { get; set; }
        
        public QuoteLineItemWrapper(String designation, Decimal prixPeinture, Decimal prixVente, Decimal fraisImmatriculation, Decimal fraisMiseEnService,Decimal prixCEM) {
            this.designation = designation;
            this.prixPeinture = prixPeinture;
            this.prixVente = prixVente;
            this.fraisImmatriculation = fraisImmatriculation;
            this.fraisMiseEnService = fraisMiseEnService;
            this.prixCEM = prixCEM;
        }   
    }
    
    public PageReference savepdf()
    {
        if(proforma){
        PageReference pa = Page.CAC_001_Proforma;
        pa.getParameters().put('id',(String)devis.Id);
        Blob body;
        //body = pa.getContentAsPdf();
        body = !Test.isRunningTest() ? pa.getContentAsPdf() : Blob.ValueOf('dummy text');
        Attachment attachment = new Attachment();
        attachment.ParentId = devis.Id ;
        attachment.name = 'Proforma - ' + devis.QuoteNumber+'.Pdf' ;
        attachment.IsPrivate = false;
        attachment.body = body ;
        insert attachment;
        
        }
        

        if(bonDeCommande){
            PageReference pa = Page.CAC_002_BonDeCommande;
            pa.getParameters().put('id',(String)devis.Id);
            Blob body;
            //body = pa.getContentAsPdf();
            body = !Test.isRunningTest() ? pa.getContentAsPdf() : Blob.ValueOf('dummy text');
            Attachment attachment = new Attachment();
            attachment.ParentId = devis.Id ;
            attachment.name = 'Bon de commande - ' + devis.QuoteNumber+'.Pdf' ;
            attachment.IsPrivate = false;
            attachment.body = body ;
            insert attachment;
            
        }
        PageReference Pdf = NEW PageReference('/'+devis.Id);
        pdf.setredirect(TRUE);
        RETURN Pdf;
        
        
    }

    public PageReference Cancel()
    {
        PageReference Pdf = NEW PageReference('/'+devis.Id);
        pdf.setredirect(TRUE);
        RETURN Pdf;
    }

    @InvocableMethod
    public static void createQuoteLinesOptions(List<QuoteLinesInfo> quoteInfo) {
        
        // Get opportunity line items
        List<OpportunityLineItem> listProductLine = [
            SELECT Id, Product2Id, PricebookEntryId, Quantity, UnitPrice, CAC_066_Code_options__c
            FROM OpportunityLineItem
            WHERE Id IN :quoteInfo[0].listIds
        ];

        Set<String> optionCodes = new Set<String>();

        // Collect all unique option codes from the opportunity line items
        for (OpportunityLineItem productItem : listProductLine) {
            String ensembleOptions = productItem.CAC_066_Code_options__c;
            if (String.isNotBlank(ensembleOptions)) {
                List<String> listOptions = ensembleOptions.split(';');
                optionCodes.addAll(listOptions);
            }
        }

        // Query related options based on the collected option codes
        List<CAC_004_Option__c> relatedOptions = [
            SELECT Id, CAC_006_Code_option__c, CAC_002_Prix_option__c, Name
            FROM CAC_004_Option__c
            WHERE CAC_006_Code_option__c IN :optionCodes
        ];

        List<QuoteLineItem> listQuoteLineOption = new List<QuoteLineItem>();

        // Create one QuoteLineItem per unique option code
        Map<String, QuoteLineItem> uniqueOptionQuoteLines = new Map<String, QuoteLineItem>();
        for (OpportunityLineItem productItem : listProductLine) {
            String ensembleOptions = productItem.CAC_066_Code_options__c;
            if (String.isNotBlank(ensembleOptions)) {
                List<String> listOptions = ensembleOptions.split(';');
                for (String optionCode : listOptions) {
                    for (CAC_004_Option__c option : relatedOptions) {
                        if (option.CAC_006_Code_option__c == optionCode) {
                            // Avoid duplicate QuoteLineItems for the same option code
                            if (!uniqueOptionQuoteLines.containsKey(optionCode)) {
                                QuoteLineItem quoteLineItem = new QuoteLineItem();
                                // Information from OpportunityLineItem
                                quoteLineItem.Product2Id = productItem.Product2Id;
                                quoteLineItem.Quantity = productItem.Quantity;
                                quoteLineItem.UnitPrice = productItem.UnitPrice;
                                quoteLineItem.PricebookEntryId = productItem.PricebookEntryId;
                                quoteLineItem.QuoteId = quoteInfo[0].quoteId;
                                quoteLineItem.CAC_001_Type__c = 'Option';

                                // Information from CAC_004_Option__c
                                quoteLineItem.CAC_002_Designation__c = option.Name;
                                quoteLineItem.CAC_024_Prix_option_remise__c = option.CAC_002_Prix_option__c;
                                quoteLineItem.CAC_066_Code_options__c = option.CAC_006_Code_option__c;
                                
                                uniqueOptionQuoteLines.put(optionCode, quoteLineItem);
                            }
                        }
                    }
                }
            }
        }

        listQuoteLineOption.addAll(uniqueOptionQuoteLines.values());

        System.debug('listQuoteLineOption @@@ ' + listQuoteLineOption);

        // Insert the QuoteLineItem records
        if (!listQuoteLineOption.isEmpty()) {
            insert listQuoteLineOption;
        }
    }



    public class QuoteLinesInfo {
        @InvocableVariable(label='List opportunity products' required=true)
        public List<Id> listIds;
        
        @InvocableVariable(label='Quote Id' required=true)
        public Id quoteId;
        
         

    }


}