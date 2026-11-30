/**
* @File Name : ReportGenerator.cls
* @Description : Sends a report (by DeveloperName) via email as CSV attachment.
* @Author : Soukaina
* @Last Modified By : Soukaina
* @Last Modified On : June 18, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | June 18, 2025 | Soukaina | Initial Version
**/

public class ReportGenerator {

    public class ReportInput {
        @InvocableVariable(required=true)
        public String reportDeveloperName;

        @InvocableVariable(required=true)
        public List<String> emailList;
    }

    @InvocableMethod(label='Send Report via Email')
    public static void sendReportEmail(List<ReportInput> inputs) {
        for (ReportInput input : inputs) {
            sendAsyncEmail(input.reportDeveloperName, input.emailList);
        }
    }

    @future(callout=true)
    public static void sendAsyncEmail(String developerName, List<String> emailList) {
        List<Report> reportList = [
            SELECT Id, DeveloperName, Name
            FROM Report
            WHERE DeveloperName = :developerName
            LIMIT 1
        ];

        if (!reportList.isEmpty()) {
            Report report = reportList[0];
            String reportId = report.Id;
            String reportName = report.Name;

            ApexPages.PageReference pageRef = new ApexPages.PageReference(
                '/servlet/PrintableViewDownloadServlet?isdtp=p1&reportId=' + reportId
            );

            Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
            attachment.setFileName(reportName + '.csv');
            attachment.setBody(pageRef.getContent());
            attachment.setContentType('text/csv');

            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(emailList);
            email.setSubject('Salesforce Report: ' + reportName);
            email.setHtmlBody('Hello,<br/><br/>Please find the requested report attached.<br/><br/>Regards,<br/>Salesforce');
            email.setFileAttachments(new List<Messaging.EmailFileAttachment>{attachment});
            email.setUseSignature(false);

            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
        }
    }
}