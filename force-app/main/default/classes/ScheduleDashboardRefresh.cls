global class ScheduleDashboardRefresh implements Schedulable {
    global void execute(SchedulableContext ctx) {
        // Replace with your actual Dashboard ID
        refreshDashboard('01Z2o000000gCqFEAU'); 
    }

    @future(callout=true)
    public static void refreshDashboard(String dashboardId) {
        HttpRequest req = new HttpRequest();
        // Uses the current session ID to authenticate the API call
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        req.setMethod('PUT');
        
        // Target the Analytics REST API for your dashboard
        req.setEndpoint(URL.getOrgDomainUrl().toExternalForm() + 
            '/services/data/v60.0/analytics/dashboards/' + dashboardId);
        
        Http http = new Http();
        HTTPResponse res = http.send(req);
        
        if (res.getStatusCode() == 200) {
            System.debug('Dashboard refresh triggered successfully: ' + res.getBody());
        } else {
            System.debug('Error refreshing dashboard: ' + res.getStatusCode() + ' ' + res.getStatus());
        }
    }
}