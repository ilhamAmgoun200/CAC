public with sharing class ReportDownloadVFController {

    public Blob fileBody { get; set; }

    public ReportDownloadVFController() {
        String reportId = ApexPages.currentPage().getParameters().get('reportId');
        if (String.isBlank(reportId)) {
            throw new AuraHandledException('No reportId provided');
        }

        HttpRequest req = new HttpRequest();
        req.setEndpoint(URL.getOrgDomainUrl().toExternalForm() + '/services/data/v58.0/analytics/reports/' 
                        + reportId + '?export=1&xf=xlsx');
        req.setMethod('GET');
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            fileBody = res.getBodyAsBlob(); // Keep as raw binary
        } else {
            throw new AuraHandledException('Failed to fetch report: ' + res.getStatusCode());
        }
    }

	@AuraEnabled(cacheable=true)
    public static List<Report> getReports() {
        return [SELECT Id, Name FROM Report WHERE DeveloperName != null ORDER BY Name LIMIT 100];
    }
}