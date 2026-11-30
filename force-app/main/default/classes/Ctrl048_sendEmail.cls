public class Ctrl048_sendEmail {
    

    @AuraEnabled 
   public static EmailInfo emailInfos (Id devisId, Boolean isClient){
        devis_sinistre__c devis = [SELECT id, name, dossier__r.Email__c, dossier__r.Email_expert__c, Num_devis__c, dossier__r.lead__c, dossier__r.Account__c from devis_sinistre__c where id = :devisId];
       
        system.debug('devis : ' + devis);
        system.debug('devis : ' + devisId);
        system.debug('isClient : ' + isClient);
        
        EmailInfo email = new EmailInfo();  
        
        //To adresse
        email.toAdresse = isClient ? (devis.dossier__r.Email__c != null ? devis.dossier__r.Email__c : '' ) : (devis.dossier__r.Email_expert__c != null ? devis.dossier__r.Email_expert__c : '' );
        
         //WHO ID 
        if(isClient && devis.dossier__r.Account__c != null){
            email.whoId = devis.dossier__r.Account__c;
        }
        else if(isClient && devis.dossier__r.lead__c != null){
            email.whoId = devis.dossier__r.lead__c;
        }
        
        //body & Subject
        String emailTemplateName = isClient ? 'Email_devis_sinistre_Client' : 'Email_devis_sinistre_Expert';
        List<EmailTemplate> emailTemplate = [SELECT id, body, Subject FROM EmailTemplate WHERE DeveloperName = :emailTemplateName ]; 
        
        if(!emailTemplate.isEmpty()){
            List<Messaging.RenderEmailTemplateBodyResult> bodies =  Messaging.renderEmailTemplate(email.whoId, devisId, new List<String> {emailTemplate.get(0).Body, emailTemplate.get(0).Subject });
            if(bodies != null && !bodies.isEmpty() ){
                email.body = bodies.get(0).getMergedBody();
                email.subject = bodies.get(1).getMergedBody();
                system.debug('body ' + email.body);
            }
            
        }
        
       
        
        //attached file 
       List<ContentDocumentLink> cdls = [SELECT ContentDocumentId FROM  ContentDocumentLink  WHERE   LinkedEntityId = :devisId AND ContentDocument.Title = :devis.name ];
        if(!cdls.isEmpty()){
            Set<Id> cdIds = new Set<Id>();
            for(ContentDocumentLink cdl : cdls ){
                cdIds.add(cdl.ContentDocumentId);
            }
            List<ContentVersion> cv = [SELECT id, Title, PathOnClient, VersionData  from ContentVersion WHERE ContentDocumentId In :cdIds AND Title = :devis.name AND Tech_isDevisSinistre__c = true AND IsLatest = true ];
            if(!cv.isEmpty()){
                email.attachedFileId = cv.get(0).Id;
            }
        }
        
 
        return email;
    }
    
    @AuraEnabled 
    public static boolean sendMailMethod(String to ,String copie, String cci ,String contentVertionId,String subject ,String body, String devisId, String whoId ){
        
        //Id dossierId = [Select Dossier__c from Devis_Sinistre__c where id =: devisId limit 1].Dossier__c;
        
        list<String> toAddresses = new list<String>();
        if(to!=null && to != '')
            toAddresses = to.split(',');
        
        list<String> CcAddresses = new list<String>();
        if(copie!=null && copie != '')
            CcAddresses = copie.split(',');
        
        list<String> CciAddresses = new List<String>();
        if(cci!=null && cci != '')
            CciAddresses = cci.split(',');
        
        if(!toAddresses.isEmpty()){
            
            User utilisateur = [select Name ,Email  from User where Id =: Userinfo.getUserId() limit 1];
            
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            
            email.setToAddresses(toAddresses);
            if(!CcAddresses.isEmpty()) email.setCcAddresses(CcAddresses) ; 
            if(!CciAddresses.isEmpty()) email.setBccAddresses(CciAddresses);
            email.setReplyTo(utilisateur.email); 
       		email.setSenderDisplayName(utilisateur.name);
            
            email.setSubject(subject);
            email.setHtmlBody(body);
            ContentVersion cversion;
            if(contentVertionId != null){
                cversion = [SELECT title,  PathOnClient, FileType, versiondata, contentDocumentId  FROM contentversion WHERE id = :contentVertionId];
                if(cversion != null ){
                    blob WOCFbody = cversion.versiondata;
                    Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
                    efa.setFileName(subject+'-'+cversion.title+'.' +cversion.FileType);
                    efa.setBody(WOCFbody);
                    email.setFileAttachments(new Messaging.EmailFileAttachment[] {efa});
                    
                }
            }
            
            Messaging.SendEmailResult[] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});
            
            if(r.get(0).isSuccess()){ 
                     system.debug('task.WhoId ' + whoId);           
                //Track the sending Email in Activity History
                Task task=new Task();
                task.Subject= subject;
                String corps = body.unescapeHtml4();
                String NonHTMLField  =corps.replaceAll('\\<.*?\\>', '');
               
                task.Description=NonHTMLField ;
                task.OwnerId=utilisateur.Id; 
                //if(whoId != null) task.WhoId = Id.valueOf(whoId);
               // task.WhoId= whoId; 
                task.WhatId= devisId;
                task.Status=Label.Effectuee;
                insert task;
                if(cversion != null && cversion.contentDocumentId != null){
                    ContentDocumentLink cdl = new ContentDocumentLink();
                    cdl.LinkedEntityId = task.id;
                    cdl.ContentDocumentId = cversion.contentDocumentId;
                    insert cdl;
                }  
                return true;
            }
            else{
                return false;
                
            }
        }
        
        return false; 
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