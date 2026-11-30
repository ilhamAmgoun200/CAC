public class CAC_012_SavePDF {
    public Boolean oneproforma { get; set; }
    public Boolean bonDeCommande { get; set; }
    public Boolean multiproforma { get; set; }
    public Quote devis { get; set; }


    public CAC_012_SavePDF(ApexPages.StandardController stdController) {
        Id accid = Apexpages.currentPage().getParameters().get('id');

        devis = [SELECT Id, RecordType.DeveloperName, QuoteNumber, Opportunity.Owner.is_Flotte__c, Opportunity.Generer_plusieurs_BC_Proforma__c
                 FROM Quote 
                 WHERE Id = :accid LIMIT 1];
        
        oneproforma= false;
   		bonDeCommande = false;
        multiproforma = false;

        if (devis.RecordType.DeveloperName == 'Bon_de_commande') {
            bonDeCommande = true;
        }
        if (devis.RecordType.DeveloperName == 'CAC_Proforma' && devis.Opportunity.Generer_plusieurs_BC_Proforma__c == true && devis.Opportunity.Owner.is_Flotte__c == true) {
            multiproforma = true;
        }else if ( devis.RecordType.DeveloperName == 'CAC_Proforma'){
            oneproforma = true;
        }
    }

    public PageReference savepdf() {
        try {
            if (oneproforma) {
                PageReference pa = Page.CAC_001_Proforma;
                pa.getParameters().put('id', (String) devis.Id);
                System.debug('Quote id ' + devis.Id);

                Blob body = !Test.isRunningTest() ? pa.getContentAsPdf() : Blob.valueOf('dummy text');
                Attachment attachment = new Attachment();
                attachment.ParentId = devis.Id;
                attachment.Name = 'Proforma - ' + devis.QuoteNumber + '.Pdf';
                attachment.IsPrivate = false;
                attachment.Body = body;
                System.debug('Attachment: ' + attachment);

                insert attachment;
                System.debug('Inserted attachment: ' + attachment.Id);
            }

            if (bonDeCommande) {
                PageReference pa = Page.CAC_002_BonDeCommande;
                pa.getParameters().put('id', (String) devis.Id);
                Blob body = !Test.isRunningTest() ? pa.getContentAsPdf() : Blob.valueOf('dummy text');
                Attachment attachment = new Attachment();
                attachment.ParentId = devis.Id;
                attachment.Name = 'Bon de commande - ' + devis.QuoteNumber + '.Pdf';
                attachment.IsPrivate = false;
                attachment.Body = body;

                insert attachment;
                System.debug('Inserted attachment: ' + attachment.Id);
            }
            if(multiproforma){
                list<QuoteLineItem> quoteLines = [Select Id from QuoteLineItem where QuoteId =: devis.Id AND CAC_001_Type__c = 'Produit'];
				Integer total = quoteLines.size();
                List<Attachment> attachments = new List<Attachment> ();
                Integer index = 1;
                for(QuoteLineItem qli : quoteLines) {
                    PageReference pa = Page.CAC_001_ProformaFlotteToSaved;
                    pa.getParameters().put('id', (String) qli.Id);
                    String proformaIndex = String.valueOf(index) + '/' + String.valueOf(total);
                    pa.getParameters().put('index', proformaIndex);
                    Blob body = !Test.isRunningTest() ? pa.getContentAsPdf() : Blob.valueOf('dummy text');
                    Attachment attachment = new Attachment();
                    attachment.ParentId = devis.Id;
                    attachment.Name = 'Proforma - ' + devis.QuoteNumber + ' - '+ index +'/'+ total +'.Pdf';
                    attachment.IsPrivate = false;
                    attachment.Body = body;
                    attachments.add(attachment);
                    index++;
                }

                insert attachments;
            }

            
            return Cancel() ;
        } catch (Exception e) {
            System.debug('Exception: ' + e);
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'An error occurred: ' + e.getMessage()));
            return null;
        }
    }

    public PageReference Cancel() {
        PageReference pdf = new PageReference('/' + devis.Id);
        pdf.setRedirect(true);
        return pdf;
    }
}