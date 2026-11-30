public with sharing class CAC_021_ProformaFlotteController {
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
    public List<ChassisWrapper> chassisWrap { get; set; }
    
    public CAC_021_ProformaFlotteController(){
                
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
       
        
        quoteLines = [select Id,CAC_011_Frais_de_mise_en_service_HT__c,Product2Id ,Prix_de_vente_remise__c,Prix_peinture_remis_e__c,
                       CAC_043_Garniture__r.Name ,Product2.CAC_030_marque__c, Product2.Name,CAC_002_Designation__c,
                      CAC_042_Couleur_exterieure__r.Name ,CAC_009_Frais_d_immatriculation__c, CAC_001_Type__c, CAC_024_Prix_option_remise__c, CAC_Prix_de_vente_cl_en_main__c,
                      Product2.CAC_028_Puissance_fiscale__c, Quantity, CAC_008_Prix_vehicule_HT__c,CAC_090_Prix_de_vehicules_TTC__c,CAC_005_TVA_Total_vehicule_s_HT__c,
                      CAC_027_Droit_proportionnel__c,CAC_TVA_Droits_proportionnels__c,CAC_022_Prix_public_cle_en_main_hors_DP__c,CAC_074_Total_vehicule_s_HT_Hors_DP_FI__c,
                      CAC_041_Options__c
                      from QuoteLineItem where QuoteId =: devis.Id AND CAC_001_Type__c = 'Produit'];

        
                
        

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
       
        // Initialisation de la nouvelle liste
        chassisWrap = new List<ChassisWrapper>();
        Integer unitIndex = 1;
        
    for(QuoteLineItem qli : quoteLines) {
        Integer qty = (qli.Quantity != null) ? Integer.valueOf(qli.Quantity) : 1;
        

        String designation = qli.CAC_002_Designation__c != null ? qli.CAC_002_Designation__c : qli.Product2.Name;
        Decimal prixPeinture = 0;
        Decimal prixVente = 0;
        Decimal fraisImmat = 0;
        Decimal fraisMiseEnService = 0;
        Decimal prixCEM = 0;
        Decimal prixVehiculeHT = 0;
        Decimal prixVehiculeTTC = 0;
        Decimal tvatotalVehiculeHT = 0;
        Decimal droitProportionnel = 0;
        Decimal tvaDroitProportionnel = 0;
        Decimal prixPublicCEMhorsDP = 0;
        Decimal prixHThorsDPFI = 0;


        if (qli.CAC_001_Type__c == 'Produit') {
            prixVente = (qli.Prix_de_vente_remise__c != null ? qli.Prix_de_vente_remise__c / 1.2 : 0);
            prixPeinture = (qli.Prix_peinture_remis_e__c != null ? qli.Prix_peinture_remis_e__c / 1.2 : 0);
            fraisImmat = (qli.CAC_009_Frais_d_immatriculation__c != null ? qli.CAC_009_Frais_d_immatriculation__c : 0);
            fraisMiseEnService = (qli.CAC_011_Frais_de_mise_en_service_HT__c != null ? qli.CAC_011_Frais_de_mise_en_service_HT__c : 0);
            prixCEM = qli.CAC_Prix_de_vente_cl_en_main__c;
            prixVehiculeHT = qli.CAC_008_Prix_vehicule_HT__c;
            prixVehiculeTTC = qli.CAC_090_Prix_de_vehicules_TTC__c;
            tvatotalVehiculeHT = qli.CAC_005_TVA_Total_vehicule_s_HT__c;
            droitProportionnel = qli.CAC_027_Droit_proportionnel__c;
            tvaDroitProportionnel = qli.CAC_TVA_Droits_proportionnels__c;
            prixPublicCEMhorsDP = qli.CAC_022_Prix_public_cle_en_main_hors_DP__c;
            prixHThorsDPFI = qli.CAC_074_Total_vehicule_s_HT_Hors_DP_FI__c;  

            designation = designation + ' ' + 
                (qli.Product2 != null && qli.Product2.CAC_028_Puissance_fiscale__c != null 
                    ? String.valueOf(qli.Product2.CAC_028_Puissance_fiscale__c) + ' CV' 
                    : '');
        } 
            // PARSING DES OPTIONS 
            List<String> optionsList = new List<String>();
            if (String.isNotBlank(qli.CAC_041_Options__c)) {
                List<String> splitOpts = qli.CAC_041_Options__c.split(';');
                for (String o : splitOpts) {
                    if (String.isNotBlank(o)) {
                        optionsList.add(o.trim());
                    }
                }
            }
        System.debug('Befooore ');
        for (Integer i = 1; i <= qty; i++) {
            chassisWrap.add(new ChassisWrapper(
                qli.Id, designation, prixPeinture, prixVente, fraisImmat, fraisMiseEnService, prixCEM,
                unitIndex , qty, qli.Product2 != null ? qli.Product2.Name : '', prixVehiculeHT, prixVehiculeTTC, 
                tvatotalVehiculeHT, droitProportionnel, tvaDroitProportionnel, prixPublicCEMhorsDP, prixHThorsDPFI,
                optionsList
            ));
        }
        System.debug('Afterr ');
        unitIndex++;
    }
        
    }

    // Wrapper pour chaque véhicule 
    public class ChassisWrapper {
        public Id quoteLineItemId { get; set; }
        public String designation { get; set; }
        public Decimal prixPeinture { get; set; }
        public Decimal prixVente { get; set; }
        public Decimal fraisImmatriculation { get; set; }
        public Decimal fraisMiseEnService { get; set; }
        public Decimal prixCEM { get; set; }
        public Integer unitIndex { get; set; }
        public Integer totalUnitsForLine { get; set; }
        public String productName { get; set; }
        public Decimal prixVehiculeHT { get; set; }
        public Decimal prixVehiculeTTC { get; set; }
        public Decimal tvatotalVehiculeHT { get; set; }
        public Decimal droitProportionnel { get; set; }
        public Decimal tvaDroitProportionnel { get; set; }
        public Decimal prixPublicCEMhorsDP { get; set; }
        public Decimal prixHThorsDPFI { get; set; }
        public List<String> options { get; set; }

        public ChassisWrapper(Id qliId, String designation, Decimal prixPeinture, Decimal prixVente,
                                    Decimal fraisImmatriculation, Decimal fraisMiseEnService, Decimal prixCEM,
                                    Integer unitIndex, Integer totalUnitsForLine, String productName,
                                    Decimal prixVehiculeHT, Decimal prixVehiculeTTC, Decimal tvatotalVehiculeHT, 
                                    Decimal droitProportionnel, Decimal tvaDroitProportionnel, Decimal prixPublicCEMhorsDP, 
                                    Decimal prixHThorsDPFI, List<String> options) {
            this.quoteLineItemId = qliId;
            this.designation = designation;
            this.prixPeinture = prixPeinture;
            this.prixVente = prixVente;
            this.fraisImmatriculation = fraisImmatriculation;
            this.fraisMiseEnService = fraisMiseEnService;
            this.prixCEM = prixCEM;
            this.unitIndex = unitIndex;
            this.totalUnitsForLine = totalUnitsForLine;
            this.productName = productName;
            this.prixVehiculeHT = prixVehiculeHT;
            this.prixVehiculeTTC = prixVehiculeTTC;
            this.tvatotalVehiculeHT = tvatotalVehiculeHT;
            this.droitProportionnel = droitProportionnel;
            this.tvaDroitProportionnel = tvaDroitProportionnel;
            this.prixPublicCEMhorsDP = prixPublicCEMhorsDP;
            this.prixHThorsDPFI = prixHThorsDPFI;
            this.options = options;
        }
    }
    

   @InvocableMethod 
    public static void createQuoteLinesOptionsFlotte(List<QuoteLinesInfo> quoteInfo) { 
    // Get quote line items 
    List<QuoteLineItem> listQuoteLine = [ SELECT Id, Product2Id, PricebookEntryId, Quantity, UnitPrice, CAC_041_Options__c,CAC_066_Code_options__c, QuoteId 
    FROM QuoteLineItem WHERE Id IN :quoteInfo[0].listIds ]; 
    Set<String> optionCodes = new Set<String>();
    Set<String> relatedProducts = new Set<String>();  
    // Collect all unique option codes from the opportunity line items 
    for (QuoteLineItem quoteLine : listQuoteLine) {
         String ensembleOptions = quoteLine.CAC_066_Code_options__c; 
         relatedProducts.add(quoteLine.Product2Id);
         if (String.isNotBlank(ensembleOptions)) { 
            List<String> listOptions = ensembleOptions.split(';'); 
            optionCodes.addAll(listOptions); } 
        } 
            // Query related options based on the collected option codes 
            List<CAC_004_Option__c> relatedOptions = [ SELECT Id, CAC_006_Code_option__c, CAC_002_Prix_option__c, Name 
            FROM CAC_004_Option__c WHERE CAC_006_Code_option__c IN :optionCodes AND CAC_001_Produit__c IN :relatedProducts ];
             // Create one QuoteLineItem per unique option code 
             List<QuoteLineItem> OptionQuoteLinesToInsert = new List<QuoteLineItem>(); 
             for (QuoteLineItem qli : listQuoteLine) { 
                String ensembleOptions = qli.CAC_066_Code_options__c; 
                if (String.isNotBlank(ensembleOptions)) { 
                    List<String> listOptions = ensembleOptions.split(';'); 
                    for (String optionCode : listOptions) { 
                        for (CAC_004_Option__c option : relatedOptions) {
                             if (option.CAC_006_Code_option__c == optionCode) { 
                                QuoteLineItem quoteLineItem = new QuoteLineItem(); 
                                // Information from QuoteLineItem 
                                quoteLineItem.Product2Id = qli.Product2Id; 
                                quoteLineItem.Quantity = qli.Quantity; 
                                quoteLineItem.UnitPrice = qli.UnitPrice; 
                                quoteLineItem.PricebookEntryId = qli.PricebookEntryId; 
                                quoteLineItem.QuoteId = qli.QuoteId; 
                                quoteLineItem.CAC_001_Type__c = 'Option'; 
                                // Information from CAC_004_Option__c 
                                quoteLineItem.CAC_002_Designation__c = option.Name; 
                                quoteLineItem.CAC_024_Prix_option_remise__c = option.CAC_002_Prix_option__c; 
                                quoteLineItem.CAC_066_Code_options__c = option.CAC_006_Code_option__c; 
                                OptionQuoteLinesToInsert.add(quoteLineItem); 
                            } 
                        } 
                    } 
                }
             } 
             // Insert the QuoteLineItem records 
             if (!OptionQuoteLinesToInsert.isEmpty()) { 
                insert OptionQuoteLinesToInsert; 
            } 
        }



    public class QuoteLinesInfo {
        @InvocableVariable(label='List quote lines' required=true)
        public List<Id> listIds;
        
        
    } 




}