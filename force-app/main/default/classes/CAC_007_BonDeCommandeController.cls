public class CAC_007_BonDeCommandeController {

    public Quote devis {get;set;}
    public boolean AfficheAcompte {get;set;}
    public list<QuoteLineItem> quoteLines {get;set;}
    public String DateBon {get;set;}
    public String createDateProforma {get;set;}
    public User utilisateur {get;set;}
    public CAC_021_Impression__c succursale {get;set;}
    public CAC_021_Impression__c marque {get;set;}
    public CAC_023_Regles_generales__c regleGenerale {get;set;}
    public CAC_021_Impression__c logo {get;set;}
    public Boolean grandCompte {get;set;}
    public String URLQuote {get;set;}

    public List<QuoteLineItemWrapper> quotelineItemWrappers { get; set; }
    
    public CAC_007_BonDeCommandeController (){

        grandCompte = false;
        succursale = new CAC_021_Impression__c ();
        logo = new CAC_021_Impression__c();
        utilisateur = [select Name ,Email,Phone, CAC_004_Region__c ,CAC_001_Societe__c, CAC_008_Succursale__c  ,CompanyName from User where Id =: Userinfo.getUserId() limit 1];
        AfficheAcompte = false; 
        Datebon = String.ValueOf(Date.today().day())+'/';
        
        if(date.today().month()<10) 
            Datebon+=String.ValueOf(date.today().month());
        else
            Datebon+=String.ValueOf(date.today().month());

        Datebon+='/'+ String.ValueOf(date.today().year());
        
        quoteLines = new list<QuoteLineItem>();
        Id accid=Apexpages.currentPage().getParameters().get('id');
        devis = [select OpportunityId,
                        Opportunity.CAC_040_Mode_de_reglement__c,
                        Opportunity.Nombre_de_marque_grand_compte__c,
                        Opportunity.CAC_138_Marque__c,
                        Opportunity.CAC_110_organisme_de_credit__c,
                        Opportunity.Account.Name,
                        Opportunity.CAC_004_Marque__c,
                        Opportunity.CAC_066_Droitsproportionnels__c,
                        CAC_020_Remise_pourcentage__c,
                        Opportunity.CAC_072_Fraisdimmatriculation__c,
                        Opportunity.Account.BillingCity,
                        Opportunity.Account.BillingStreet,
                        Opportunity.Account.BillingPostalcode,
                        Opportunity.Account.BillingCountry,
                        Opportunity.Account.CAC_026_Code_client_Incadea__c, // <-- Ajout du champ ici
                        Name,
                        Contact.Name,
                        QuoteNumber,
                        BillingName,
                        BillingCity,
                        BillingStreet,
                        BillingPostalCode,
                        BillingCountry,
                        CAC_001_Montant_acompte__c,
                        Opportunity.CAC_049_TVA_sur_DP_applicable__c,
                        RecordType.DeveloperName,
                        CAC_009_Prix_public_cl_en_main_hors_DP__c,
                        CAC_003_Prix_vehicule_HT__c,
                        Opportunity.Account.Owner.LastName,
                        Opportunity.CAC_020_Date_de_livraison_souhaite__c,
                        CAC_004_Frais_de_mise_en_service_HT__c,
                        CAC_009_Total_vehicule_s_HT_Hors_DP_FI__c,
                        CAC_010_TVA_Total_vehicule_s_HT__c,
                        Opportunity.Owner.LastName,
                        Opportunity.owner.CAC_008_Succursale__c,
                        CAC_011_Prix_de_vehicule_s_TTC__c,
                        CAC_012_Droit_proportionnel__c,
                        CAC_014_TVA_Droits_proportionnels__c,
                        CAC_015_Frais_d_immatriculation__c,
                        CAC_016_Prix_de_vente_cl_en_main__c,
                        CreatedDate,
                        Opportunity.Account.RecordType.DeveloperName,
                        CAC_004_Type_d_acompte__c,
                        CAC_002_Date_de_depot__c,
                        Email,
                        Phone  
                 from Quote where Id =: accid limit 1];

        // Check if Grand compte
        if(devis.Opportunity.Account.RecordType.DeveloperName !='CAC_Particulier')
            grandCompte = true;
        
        createDateProforma = String.ValueOf(devis.CreatedDate.day())+'/';
        createDateProforma += String.ValueOf(devis.CreatedDate.month());
        createDateProforma+='/'+ String.ValueOf(devis.CreatedDate.year());

        List<CAC_023_Regles_generales__c> reglesGenerales = new List<CAC_023_Regles_generales__c> ();
        if(devis.Opportunity.Account.RecordType.DeveloperName =='CAC_Particulier')
            reglesGenerales = [select CAC_003_Template__c from CAC_023_Regles_generales__c where CAC_002_Succursale__c = :devis.Opportunity.owner.CAC_008_Succursale__c and CAC_001_Marque__c includes(:devis.Opportunity.CAC_004_Marque__c)];
        else
            reglesGenerales = [select CAC_003_Template__c from CAC_023_Regles_generales__c where CAC_002_Succursale__c = :devis.Opportunity.owner.CAC_008_Succursale__c and CAC_001_Marque__c includes(:devis.Opportunity.CAC_138_Marque__c)];

        if(reglesGenerales.size()!=0)
        {
            regleGenerale = reglesGenerales.get(0);
        }
        else 
        {
            reglesGenerales = [select CAC_003_Template__c from CAC_023_Regles_generales__c where CAC_002_Succursale__c = null limit 1];
            if(reglesGenerales.size() > 0)
                regleGenerale = reglesGenerales.get(0);
        }
        
        quoteLines = [select CAC_011_Frais_de_mise_en_service_HT__c,
                             Product2Id,
                             Prix_de_vente_remise__c,
                             Prix_peinture_remis_e__c,
                             CAC_043_Garniture__r.Name,
                             Product2.CAC_030_marque__c,
                             Product2.Name,
                             Product2.CAC_028_Puissance_fiscale__c, // <-- Ajout du champ ici
                             CAC_002_Designation__c,
                             CAC_042_Couleur_exterieure__r.Name,
                             CAC_009_Frais_d_immatriculation__c,
                             CAC_001_Type__c,
                             CAC_024_Prix_option_remise__c,
                             CAC_Prix_de_vente_cl_en_main__c
                      from QuoteLineItem where QuoteId =: devis.Id];
        quotelineItemWrappers = new List<QuoteLineItemWrapper>();
        for (QuoteLineItem item : quoteLines) {
            String designation = item.CAC_002_Designation__c ;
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
        succursale = [ select id,
                              CAC_003_Header__c,
                              CAC_004_Footer__c,
                              CAC_001_Cachet__c,
                              CAC_002_ICE__c,
                              CAC_005_Type__c,
                              CAC_007_Succursale__c,
                              CAC_008_Conditions_Generale_bon_commande__c,
                              CAC_006_Marque__c,
                              Name from CAC_021_Impression__c  where CAC_007_Succursale__c =:utilisateur.CAC_008_Succursale__c limit 1 ];
        system.debug('devis.Opportunity.Sous_marque__c = '+devis.Opportunity.CAC_004_Marque__c);
        
       
        if(devis.Opportunity.Account.RecordType.DeveloperName =='CAC_Particulier')
            marque = [ select id,
                              CAC_003_Header__c,
                              CAC_004_Footer__c,
                              CAC_001_Cachet__c,
                              CAC_002_ICE__c,
                              CAC_005_Type__c,
                              CAC_007_Succursale__c,
                              CAC_008_Conditions_Generale_bon_commande__c,
                              CAC_006_Marque__c,
                              Name from CAC_021_Impression__c  where CAC_006_Marque__c =: devis.Opportunity.CAC_004_Marque__c limit 1 ];
        system.debug('marque de lopp  = '+marque);
        if(devis.Opportunity.Account.RecordType.DeveloperName !='CAC_Particulier' && devis.Opportunity.Nombre_de_marque_grand_compte__c == 1){

            marque = [ select id,
                              CAC_003_Header__c,
                              CAC_004_Footer__c,
                              CAC_001_Cachet__c,
                              CAC_002_ICE__c,
                              CAC_005_Type__c,
                              CAC_007_Succursale__c,
                              CAC_008_Conditions_Generale_bon_commande__c,
                              CAC_006_Marque__c,
                              Name from CAC_021_Impression__c  where CAC_006_Marque__c =: devis.Opportunity.CAC_138_Marque__c limit 1 ];
        }

       if(quoteLines!=null)
            logo = [ select id,
                             CAC_003_Header__c,
                             CAC_004_Footer__c,
                             CAC_001_Cachet__c,
                             CAC_002_ICE__c,
                             CAC_005_Type__c,
                             CAC_007_Succursale__c,
                             CAC_008_Conditions_Generale_bon_commande__c,
                             CAC_006_Marque__c,
                             Name from CAC_021_Impression__c  where CAC_006_Marque__c =: quoteLines[0].Product2.CAC_030_marque__c limit 1 ];    
    }
    public class QuoteLineItemWrapper {
        public String designation { get; set; }
        public Decimal prixPeinture { get; set; }
        public Decimal prixVente { get; set; }
        public Decimal fraisImmatriculation { get; set; }
        public Decimal fraisMiseEnService { get; set; }
        public Decimal prixCEM { get; set; }

        public QuoteLineItemWrapper(String designation, Decimal prixPeinture, Decimal prixVente, Decimal fraisImmatriculation, Decimal fraisMiseEnService, Decimal prixCEM) {
            this.designation = designation;
            this.prixPeinture = prixPeinture;
            this.prixVente = prixVente;
            this.fraisImmatriculation = fraisImmatriculation;
            this.fraisMiseEnService = fraisMiseEnService;
            this.prixCEM = prixCEM;
        }   
    }    
}