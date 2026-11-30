public class DashboardEmailSender {
    
    public static void sendDashboardEmail(String dashboardId, String recipientEmail) {
        // Query the dashboard
        Dashboard dashboard = [SELECT Id, Title FROM Dashboard WHERE Id = :dashboardId LIMIT 1];
        
        // Create email
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setSubject('Dashboard Report: ' + dashboard.Title);
        email.setPlainTextBody('Please find your dashboard report attached.');
        email.setToAddresses(new String[]{recipientEmail});
        
        // Create PDF attachment from Visualforce Page
        PageReference pageRef = new PageReference('/apex/DashboardRendred?id=' + dashboardId);
        pageRef.setRedirect(true);
        
        Blob pdfBlob = pageRef.getContent();
        
        // Create email attachment
        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setFileName(dashboard.Title + '.pdf');
        attachment.setBody(pdfBlob);
        attachment.setContentType('application/pdf');
        
        email.setFileAttachments(new Messaging.EmailFileAttachment[]{attachment});
        
        // Send email
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{email});
    }
}