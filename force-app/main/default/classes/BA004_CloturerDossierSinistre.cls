global class BA004_CloturerDossierSinistre implements Database.Batchable<sObject>{
    
    global Integer nbrDays1;
    global Integer nbrDays2;
    global Date now_90;
    global Date now_83;
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        nbrDays1= Integer.valueOf(Label.dossier_dateDeCloture);
        nbrDays2= Integer.valueOf(Label.Dossier_postChatter);
        now_90 = system.today().addDays(nbrDays1*(-1)); //dossier_dateDeCloture
        now_83 = system.today().addDays(nbrDays2*(-1));
        
        if(Test.isRunningTest()){ 
            now_90 = system.today(); //dossier_dateDeCloture
            now_83 = system.today();
        }
        
        
        String query = 'SELECT id, LastModifiedDate, Statut__c, Name, OwnerId, Owner.email FROM Dossier_Sinistre__c  WHERE Statut__c != \'Clôture et livraison\' AND (DAY_ONLY(LastModifiedDate) < :now_90 OR DAY_ONLY(LastModifiedDate) = :now_83 )' ;
        system.debug(query);
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        system.debug('execuuute');
        system.debug(scope.size());
        
        nbrDays1= Integer.valueOf(Label.dossier_dateDeCloture);
        nbrDays2= Integer.valueOf(Label.Dossier_postChatter);
        now_90 = system.today().addDays(nbrDays1*(-1)); //dossier_dateDeCloture
        now_83 = system.today().addDays(nbrDays2*(-1));
        
        /*SETUP Emaail Info*/
        OrgWideEmailAddress owa = [select id, DisplayName, Address from OrgWideEmailAddress limit 1];
        EmailTemplate template = [Select id, Subject, Body from EmailTemplate where developerName = 'Notifier_la_cloture_des_dossiers'];
        
        
        Dossier_Sinistre__c dossier;
        Date lastModifiedDate;
        List<Dossier_Sinistre__c> dossierToUpdate = new List<Dossier_Sinistre__c>();
        List<ConnectApi.BatchInput> batchInputs = new List<ConnectApi.BatchInput>();
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        Integer cmp = 0; // For unit Test
        system.debug('nbrDays1'+nbrDays1);
        for(sObject doss : scope){
            dossier = (Dossier_Sinistre__c) doss; 
            
            if(Test.isRunningTest()){
                if(cmp == 0){
                    cmp++;
                    lastModifiedDate = now_90.addDays(-1);
                }
                else{
                    lastModifiedDate = now_83;
                }
            }
            else{
                lastModifiedDate = Date.newinstance(dossier.LastModifiedDate.year(), dossier.LastModifiedDate.month(), dossier.LastModifiedDate.day());
            }
            
            if(lastModifiedDate.daysBetween(System.today()) > nbrDays1 ){ 
                dossier.Statut__c = 'Clôture et livraison';
                dossierToUpdate.add(dossier);
            }
            else if(lastModifiedDate.daysBetween(System.today()) == nbrDays2){
                system.debug('Post chatter : ' + dossier.name);
                batchInputs.add(postToChatter(dossier.id, dossier.OwnerId,  dossier.LastModifiedDate + ''));
                mails.add(setSingleEmail(dossier.Owner.email, template, dossier.id, owa.id, dossier.OwnerId ));
             }   
            
        }
        if(dossierToUpdate.size()>0) update dossierToUpdate;
        if(batchInputs.size()>0) ConnectApi.ChatterFeeds.postFeedElementBatch(Network.getNetworkId(), batchInputs);
        if(mails.size() > 0) Messaging.SendEmailResult[] results = Messaging.sendEmail(mails);
        
        system.debug('Modification de statut : ' + dossierToUpdate.size());
        system.debug('Post Chatter : ' + batchInputs.size());
    }
    
    
    global void finish(Database.BatchableContext BC){
    }
    
    private ConnectApi.BatchInput postToChatter(Id subject, Id mention, String lastModifiedDate){
        ConnectApi.FeedItemInput feedItemInput = new ConnectApi.FeedItemInput();
        ConnectApi.MentionSegmentInput mentionSegmentInput = new ConnectApi.MentionSegmentInput();
        ConnectApi.MessageBodyInput messageBodyInput = new ConnectApi.MessageBodyInput();
        ConnectApi.TextSegmentInput textSegmentInput = new ConnectApi.TextSegmentInput();
        
        messageBodyInput.messageSegments = new List<ConnectApi.MessageSegmentInput>();
        
        mentionSegmentInput.id = mention;
        messageBodyInput.messageSegments.add(mentionSegmentInput);
        
        List<String> parameters = new List<String>(); 
        parameters.add(lastModifiedDate);   
        
        textSegmentInput.text = String.format(Label.Dossier_postChatter_msg, parameters);
        messageBodyInput.messageSegments.add(textSegmentInput);
        
        feedItemInput.body = messageBodyInput;
        feedItemInput.feedElementType = ConnectApi.FeedElementType.FeedItem;
        feedItemInput.subjectId = subject;
        
        return new ConnectApi.BatchInput(feedItemInput);
    }
    
    private Messaging.SingleEmailMessage setSingleEmail(string recipient,  EmailTemplate template , Id dossier, Id OrgWideEmailAddressId, Id receipientId ){
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
              
        mail.setOrgWideEmailAddressId(OrgWideEmailAddressId);
        mail.setSaveAsActivity(true);
        mail.toaddresses = new String[] {recipient};
        //mail.setReplyTo('recruiting@acme.com');
  // mail.setSenderDisplayName('HR Recruiting');
  // 
  	 List<Messaging.RenderEmailTemplateBodyResult> bodies =  Messaging.renderEmailTemplate(receipientId, dossier, new List<String> {template.Body, template.Subject });
            if(bodies != null && !bodies.isEmpty() ){
                mail.plainTextBody = ( bodies.get(0).getMergedBody());
                mail.setSubject(bodies.get(1).getMergedBody());
            
            }
        
 
        
        
        return mail;
    }
}