public with sharing class CAC_013_QuoteSendEmail {
public User utilisateur {get;set;}
public Quote devis {get;set;}
public String Objet {get;set;}
public string corps {get;set;}
transient List<Attachment> atta {get;set;}
public String CcAddress {get;set;}
public String imageURL{get;set;}
public String idfile{get;set;}
public Boolean existfile{get;set;}

public CAC_013_QuoteSendEmail (ApexPages.Standardcontroller std){
    existfile=false;
    
    utilisateur = [select Name ,Email,Phone, CAC_004_Region__c ,CAC_001_Societe__c, CAC_008_Succursale__c  ,CompanyName from User where Id =: Userinfo.getUserId() limit 1];

    Id accid=Apexpages.currentPage().getParameters().get('id');
    devis = [select Opportunity.Account.Name,Opportunity.Owner.Name, Opportunity.Account.BillingCity ,ExpirationDate,Opportunity.Account.BillingStreet , 
            Opportunity.Account.BillingPostalcode ,Opportunity.Account.BillingCountry ,Name ,Contact.Name,Contact.LastName,Contact.Salutation, QuoteNumber , 
            BillingName , BillingCity ,BillingStreet , BillingPostalCode , BillingCountry ,CreatedDate,
            CAC_001_Montant_acompte__c, CAC_004_Type_d_acompte__c, CAC_002_Date_de_depot__c ,Email ,Phone,RecordType.DeveloperName   from Quote where Id =: accid limit 1];
    
    // Check if ExpirationDate is null, if so use CreatedDate + 15 days
    String expirationDateStr = (devis.ExpirationDate != null) 
        ? devis.ExpirationDate.format() 
        : devis.CreatedDate.addDays(15).format(); 


    if(devis.RecordType.DeveloperName =='Bon_de_commande'){
        Objet =Label.boncommande+' '+devis .QuoteNumber;
        corps =Label.bonjour+'  '+devis.Contact.Salutation+' '+devis.Contact.LastName+', <br/><br/>'+Label.Objet1_BonCommande+' '+expirationDateStr+'.<br/>'+Label.Objet2+' '+devis.Contact.Salutation+' '+devis.Contact.LastName+''+Label.Cordialement+'<br/>'+devis.Opportunity.Owner.Name+'<br/>'+Label.conseillercommercial;
    
    }
    if(devis.RecordType.DeveloperName =='CAC_Proforma'){
        Objet =Label.numproforma+' '+devis .QuoteNumber;
        corps =Label.Bonjour+'  '+devis.Contact.Salutation+' '+devis.Contact.LastName+', <br/><br/>'+Label.Objet1+' '+expirationDateStr+'.<br/>'+Label.Objet2+' '+devis.Contact.Salutation+' '+devis.Contact.LastName+''+Label.Cordialement+'<br/>'+devis.Opportunity.Owner.Name+'<br/>'+Label.conseillercommercial;

    }
    
    imageURL='/servlet/servlet.FileDownload?file=';
    
    atta =new List<Attachment>();
    atta = [select Body,name from Attachment where ParentId =: devis.Id order by CreatedDate DESC ]; 
   
    if(atta .size()>0)
    {
      imageURL=imageURL+atta[0].id;
      existfile=true;
    }


}

public PageReference crSendingEmail (){

    try
    {
        list<String> toAddresses = new list<String>();
        if(devis.Email!=null)
        toAddresses = devis.Email.split(',');
        list<String> CcAddresses = new list<String>();
        
        if(CcAddress!=null && CcAddress != '')
        CcAddresses = CcAddress.split(',');
        list<String> bccRecipients = new list<String>();
    
        bccRecipients =  utilisateur.Email.split(',');
        List<Attachment> atta2 =new List<Attachment>();
        atta2 = [select Body,name,OwnerId,ParentId,ContentType from Attachment where ParentId =: devis.Id order by CreatedDate DESC ]; 
    
        
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        if(atta2.size()>0)
        {
        efa.setFileName(atta2[0].Name);
        efa.setBody(atta2[0].Body);
        email.setFileAttachments(new Messaging.EmailFileAttachment[] {efa});
        }
        email.setSubject(Objet);
        email.setToAddresses(toAddresses);
        System.debug('### CcAddresses : '+ CcAddresses ) ; 
        if(!CcAddresses.isEmpty()  )email.setCcAddresses(CcAddresses) ; 
        email.setBccAddresses(bccRecipients);
        email.setHtmlBody(corps);
        
        Messaging.SendEmailResult[] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});   
        
        //Track the sending Email in Activity History
        Task task=new Task();
        task.Subject='Email: '+Objet;
        corps= corps.unescapeHtml4();
        String NonHTMLField  =corps.replaceAll('\\<.*?\\>', '');
        
        
        
        task.Description=NonHTMLField ;
        task.OwnerId=utilisateur.Id;
        task.WhoId=devis.Contact.Id;
        task.WhatId=devis.Id;
        task.Status='Effectuée';
        insert task;
        if(atta2.size()>0)
        { 
            
            Attachment attTask=new Attachment();
            attTask.Name=atta2[0].Name;
            //attTask.OwnerId=atta2[0].OwnerId;
            attTask.OwnerId=utilisateur.Id;
            attTask.ParentId=task.Id;
            attTask.ContentType=atta2[0].ContentType;
            
            attTask.Body =atta2[0].Body;
            
            insert attTask;
        }
            PageReference Pdf = NEW PageReference('/'+devis.Id);
            pdf.setredirect(TRUE);
            RETURN Pdf;
            
    }catch(DmlException ex)
    {
        ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'l\'adresse email n\'est pas valide'));
        return null;
    }
    
}
public PageReference Cancel (){
    
    PageReference Pdf = NEW PageReference('/'+devis.Id);
    pdf.setredirect(TRUE);
    RETURN Pdf;
}
}