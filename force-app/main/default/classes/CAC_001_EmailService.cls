public class CAC_001_EmailService {
    /*@InvocableMethod(label='Send Email with Template' description='Send an email using a template')
    public static void sendEmailWithTemplate(List<EmailRequest> emailRequests) {
        for (EmailRequest request : emailRequests) {
            //get email template
            EmailTemplate emailtemplate = [SELECT Id,Subject,Description,HtmlValue,
                                            DeveloperName,Body 
                                            FROM EmailTemplate 
                                            WHERE DeveloperName = :request.emailTemplate];
            Id emailTemplateId = emailtemplate.Id;
            Messaging.SingleEmailMessage email = Messaging.renderStoredEmailTemplate(emailTemplateId, UserInfo.getUserId(), request.targetObjectId);
            
            if (request.ccAddress != null) {
                email.setCcAddresses(new List<String>{request.ccAddress});
            }
            


            email.setSenderDisplayName(request.senderName);
            email.toAddresses = new String[] { request.recipient };
            email.setSaveAsActivity(false);

            try {
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
                system.debug('Success  !!!!!!!!!!! ');
            } catch (Exception e) {
                System.debug('Error sending email: ' + e.getMessage());
            }
        }
    }*/

    public class EmailRequest {
        @InvocableVariable(label='recordId' required=true)
        public Case ticket;
       
        @InvocableVariable(label='CC Address')
        public String ccAddress;
        
        @InvocableVariable(label='Email Template' required=true)
        public String emailTemplate;
        
        @InvocableVariable(label='to Adresse' required=true)
        public String toAddress;

    }

    @InvocableMethod(label='Send Email with Template' description='Send an email using a template')
    public  static void notifyUsers(List<EmailRequest> emailRequests){

        //get email template
            EmailTemplate emailtemplate = [SELECT Id,Subject,Description,HtmlValue,
                                            DeveloperName,Body 
                                            FROM EmailTemplate 
                                            WHERE DeveloperName = :emailRequests[0].emailTemplate];

        Messaging.SingleEmailMessage message = Messaging.renderStoredEmailTemplate(emailTemplate.Id, UserInfo.getUserId(), emailRequests[0].ticket.Id);
        message.toAddresses = new String[]{emailRequests[0].toAddress};
            if(Test.isRunningTest()){
              message.toAddresses = new String[]{'soukaina.elabbasy@nbs-consulting.net'};  
            }
        if(emailRequests[0].ccAddress != null){
            message.ccAddresses = new String[]{emailRequests[0].ccAddress};
                
        }

        message.setTreatTargetObjectAsRecipient(false);
        message.setSaveAsActivity(true);
        String emailSubject = message.getSubject();
        String emailTextBody = message.getPlainTextBody();
        message.setSubject(emailSubject);
        message.setPlainTextBody(emailTextBody);
        Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {message};
            Messaging.SendEmailResult[] results =
            Messaging.sendEmail(messages);
        
    }
}