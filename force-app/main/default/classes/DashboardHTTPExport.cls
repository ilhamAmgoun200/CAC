public class DashboardHTTPExport {
    public static void exportAndEmailDashboard(String dashboardId, String email) {
        // Create HTTP request to get dashboard data
        HttpRequest req = new HttpRequest();
        req.setEndpoint(URL.getOrgDomainUrl().toExternalForm() + 
            '/api/v52.0/analytics/dashboards/' + dashboardId);
        req.setMethod('GET');
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        
        Http http = new Http();
        HttpResponse res = http.send(req);
		System.debug(res.getStatusCode());
		System.debug(res.getBody());
        
        if (res.getStatusCode() == 200) {
            // Parse response and send email with attachment
            Blob dashboardData = res.getBodyAsBlob();
            sendEmailWithAttachment(email, dashboardData);
			System.debug('Helloo');
        }
    }
    
    private static void sendEmailWithAttachment(String toEmail, Blob fileData) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[]{toEmail});
        mail.setSubject('Dashboard Export');
        mail.setPlainTextBody('Your dashboard is attached.');
        
        Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
        attach.setFileName('dashboard.pdf');
        attach.setBody(fileData);
        attach.setContentType('application/pdf');
        
        mail.setFileAttachments(new Messaging.EmailFileAttachment[]{attach});
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
    }
}