public class DashboardEmailController {
    
    /**
     * Send dashboard as PDF via email
     * @param dashboardId - The ID of the dashboard to export
     * @param recipientEmail - Email address to send to
     */
    public static void sendDashboardAsEmail(String dashboardId, String recipientEmail) {
        try {
            // Step 1: Get dashboard details
            Dashboard dashboard = [
                SELECT Id, Title, Description 
                FROM Dashboard 
                WHERE Id = :dashboardId 
                LIMIT 1
            ];
            
            if (dashboard == null) {
                throw new DashboardEmailException('Dashboard not found');
            }
            
            // Step 2: Create a reference to the Visualforce page
            // The page will render the dashboard as PDF
            PageReference pageRef = new PageReference('/apex/DashboardPDFExport');
            pageRef.getParameters().put('dashboardId', dashboardId);
            pageRef.setRedirect(false);
            
            // Step 3: Get the PDF content from the page
            Blob pdfContent;
            try {
                pdfContent = pageRef.getContent();
            } catch (Exception e) {
                // If page rendering fails, use alternative method
                pdfContent = getDashboardAsImage(dashboardId);
            }
            
            // Step 4: Create email with attachment
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setSubject('Dashboard Export: ' + dashboard.Title);
            email.setToAddresses(new String[] {recipientEmail});
            
            // Set email body
            String emailBody = 'Hello,\n\n';
            emailBody += 'Please find attached your dashboard report: ' + dashboard.Title + '\n';
            if (String.isNotBlank(dashboard.Description)) {
                emailBody += 'Description: ' + dashboard.Description + '\n';
            }
            emailBody += '\nBest regards,\nSalesforce System\n';
            email.setPlainTextBody(emailBody);
            
            // Step 5: Create and attach the PDF file
            Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
            attachment.setFileName(dashboard.Title.replaceAll('[^a-zA-Z0-9._-]', '_') + '_' + System.now().format('yyyy-MM-dd') + '.pdf');
            attachment.setBody(pdfContent);
            attachment.setContentType('application/pdf');
            attachment.setInline(false);
            
            email.setFileAttachments(new Messaging.EmailFileAttachment[] {attachment});
            
            // Step 6: Send the email
            Messaging.SendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});
            
            // Log results
            if (!results[0].isSuccess()) {
                throw new DashboardEmailException('Email failed to send: ' + results[0].getErrors()[0].getMessage());
            }
            
            System.debug('Dashboard email sent successfully to: ' + recipientEmail);
            
        } catch (Exception e) {
            System.debug('Error sending dashboard email: ' + e.getMessage());
            throw e;
        }
    }
    
    /**
     * Alternative method to capture dashboard image
     * This method constructs the dashboard URL and captures it
     */
    private static Blob getDashboardAsImage(String dashboardId) {
        // Method 1: Use iFrame approach to capture dashboard
        PageReference dashboardPage = new PageReference('/analytics/dashboards/' + dashboardId);
        dashboardPage.setRedirect(false);
        
        try {
            return dashboardPage.getContent();
        } catch (Exception e) {
            System.debug('Could not render dashboard directly: ' + e.getMessage());
            return null;
        }
    }
    
    /**
     * Method to send dashboard email from a Flow or Button
     */
    @InvocableMethod(label='Send Dashboard Email' description='Sends a dashboard as PDF attachment via email')
    public static void sendDashboardViaFlow(List<DashboardEmailRequest> requests) {
        if (requests != null && !requests.isEmpty()) {
            DashboardEmailRequest request = requests[0];
            sendDashboardAsEmail(request.dashboardId, request.recipientEmail);
        }
    }
    
    /**
     * Inner class for Flow invocation
     */
    public class DashboardEmailRequest {
        @InvocableVariable(label='Dashboard ID' required=true description='The ID of the dashboard to send')
        public String dashboardId;
        
        @InvocableVariable(label='Recipient Email' required=true description='Email address to send to')
        public String recipientEmail;
    }
    
    /**
     * Custom exception class
     */
    public class DashboardEmailException extends Exception {}
}