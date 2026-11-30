public class CAC_008_BonSortie {

    public CAC_021_Impression__c succursale {get;set;}
    public CAC_021_Impression__c logo {get;set;}
    Public String idstock{get;set;}
    Public List<CAC_003_Stock__c> lststock {get;set;}
    Public Date dateimpression{get;set;}
    public User utilisateur {get;set;}
    public CAC_021_Impression__c marque{get;set;}
    public Integer annee{get;set;}
    public DateTime dateTimeValue { get; set; }
    public String currentTimeValue { get; set; }
    public string client {get; set;}

    public CAC_008_BonSortie() 
    {    
        Datetime now = Datetime.now();
        currentTimeValue = now.format('HH:mm ');
        
        
        dateimpression=Date.Today();
        annee=dateimpression.year();
        utilisateur = [select Name ,Email,Phone, CAC_004_Region__c ,CAC_001_Societe__c, CAC_008_Succursale__c  ,CompanyName from User where Id =: Userinfo.getUserId() limit 1];

        idstock=Apexpages.currentPage().getParameters().get('id');
        lststock =new List<CAC_003_Stock__c>();
        
        lststock =[select Id ,Name,CAC_189_Garniture__r.Name,CAC_190_Couleur_exterieure__r.Name,CAC_159_Produit__r.Name,CAC_159_Produit__r.CAC_030_marque__c, CAC_106_Immatriculation__c,
        CAC_143_Opportunite__r.CAC_040_Mode_de_reglement__c,CAC_159_Produit__r.CAC_019_Modele__c,CAC_136_Numero_de_chassis__c,CAC_032_Compte__r.FirstName, CAC_032_Compte__r.lastName,
        CAC_032_Compte__r.Name,CAC_031_Commercial__r.Name, CAC_143_Opportunite__r.CAC_031_NomConseiller_de_servicePresente__c, CAC_143_Opportunite__r.Pi_ces_manquantes__c, 
         CAC_032_Compte__r.RecordType.DeveloperName,CAC_143_Opportunite__c from CAC_003_Stock__c where Id=:idstock ];
    	
        if(lststock[0].CAC_032_Compte__r.RecordType.DeveloperName == 'CAC_Particulier'){
            Quote proforma = [SELECT Id, Contact.Name from Quote WHERE OpportunityId = : lststock[0].CAC_143_Opportunite__c 
                              AND (Status ='Approuvé' OR Status ='Clôturé') AND RecordType.DeveloperName = 'CAC_Proforma' 
                             LIMIT 1];
            client = proforma.Contact.Name;
        }else{
            client = lststock[0].CAC_032_Compte__r.Name;
        }
        
        succursale = new CAC_021_Impression__c ();
        logo = new CAC_021_Impression__c();
        
        succursale = [ select id, CAC_003_Header__c, CAC_004_Footer__c, CAC_001_Cachet__c, CAC_002_ICE__c, CAC_005_Type__c, CAC_007_Succursale__c, CAC_008_Conditions_Generale_bon_commande__c,CAC_006_Marque__c,  Name from CAC_021_Impression__c  where CAC_007_Succursale__c =:utilisateur.CAC_008_Succursale__c limit 1 ];
        system.debug('imp'+succursale);
        
        
        if(lststock.size()>0)
        marque = [ select id, CAC_003_Header__c, CAC_004_Footer__c, CAC_001_Cachet__c, CAC_002_ICE__c, CAC_005_Type__c, CAC_007_Succursale__c, CAC_008_Conditions_Generale_bon_commande__c,CAC_006_Marque__c,  Name from CAC_021_Impression__c  where CAC_006_Marque__c =:lststock[0].CAC_159_Produit__r.CAC_030_marque__c limit 1 ];
        system.debug('marque de lopp  = '+marque);
        
       
        if(lststock.size()>0)
        logo = [ select id, CAC_003_Header__c, CAC_004_Footer__c, CAC_001_Cachet__c, CAC_002_ICE__c, CAC_005_Type__c, CAC_007_Succursale__c, CAC_008_Conditions_Generale_bon_commande__c,CAC_006_Marque__c,  Name from CAC_021_Impression__c  where CAC_006_Marque__c =:lststock[0].CAC_159_Produit__r.CAC_030_marque__c limit 1 ];
          

    }

    @InvocableMethod
    public static void generateBonSortie(List<BonDeSortieInfoWrapper> bonSortieInfo) {
        
        
        // get list of stock ids
        List<Id> stockIds = new List<Id>();
        for(CAC_003_Stock__c stock : bonSortieInfo[0].listChassis){
            stockIds.add(stock.Id);
        }
        
        //Get stock list
        List<CAC_003_Stock__c> stockList = [Select Id,CAC_143_Opportunite__c,CAC_032_Compte__r.Name, CAC_032_Compte__r.FirstName, CAC_032_Compte__r.LastName, CAC_136_Numero_de_chassis__c, CAC_032_Compte__r.RecordType.DeveloperName
                                           From CAC_003_Stock__c WHERE Id IN :stockIds ];
        Quote proforma = [SELECT Id, Contact.Name from Quote WHERE OpportunityId = : stockList[0].CAC_143_Opportunite__c 
                              AND (Status ='Approuvé' OR Status ='Clôturé') AND RecordType.DeveloperName = 'CAC_Proforma' 
                             LIMIT 1];

        // Generate Bon de sortie for each Product line item
        for (CAC_003_Stock__c stock : stockList) {
            
            PageReference pa = Page.CAC_003_BonSortie;
            pa.getParameters().put('id',stock.Id);
            Blob body;
            body = !Test.isRunningTest() ? pa.getContentAsPdf() : Blob.ValueOf('dummy text');
            Attachment attachment = new Attachment();
            attachment.ParentId = stock.CAC_143_Opportunite__c ;

            Datetime now = Datetime.now();
            String currentTimeValue = now.format('dd/MM/yyyy HH:mm ');
            String clientName;
            if(stock.CAC_032_Compte__r.RecordType.DeveloperName == 'CAC_Professionnel')
            {
                clientName = stock.CAC_032_Compte__r.Name;
            }
            else
            {
               clientName = proforma.Contact.Name;
            }

            attachment.name = 'Bon de sortie - '+stock.CAC_136_Numero_de_chassis__c+' - '+clientName+' - '+currentTimeValue+'.Pdf' ;
            attachment.IsPrivate = false;
            attachment.body = body ;
            insert attachment;

        }

    }


    public class BonDeSortieInfoWrapper {
        @InvocableVariable(label='List des stock' required=true)
        public List<CAC_003_Stock__c> listChassis;
    }

}