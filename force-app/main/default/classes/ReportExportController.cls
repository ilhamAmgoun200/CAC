public with sharing class ReportExportController {

    public String fileBody { get; set; }

    public ReportExportController() {
        // Get the report ID from URL parameter
        String reportId = ApexPages.currentPage().getParameters().get('reportId');
        if (String.isBlank(reportId)) {
            throw new AuraHandledException('No reportId provided in URL');
        }

        // Call Analytics REST API to get the XLSX file
        HttpRequest req = new HttpRequest();
        req.setEndpoint(URL.getOrgDomainUrl().toExternalForm() + '/services/data/v58.0/analytics/reports/' 
                        + reportId + '?export=1&xf=xlsx');
        req.setMethod('GET');
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            // Convert binary body to Base64 for VF page output
            fileBody = EncodingUtil.base64Encode(res.getBodyAsBlob());
        } else {
            throw new AuraHandledException('Failed to fetch report. Status: ' + res.getStatusCode());
        }
    }
}