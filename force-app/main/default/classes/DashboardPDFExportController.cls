public class DashboardPDFExportController {
    
    public String dashboardId { get; set; }
    public String dashboardTitle { get; set; }
    public String dashboardDescription { get; set; }
    public String dashboardImageUrl { get; set; }
    public String generatedDate { get; set; }
    
    public DashboardPDFExportController() {
        // Get dashboard ID from page parameters
        dashboardId = ApexPages.currentPage().getParameters().get('dashboardId');
        
        if (String.isNotBlank(dashboardId)) {
            loadDashboardData();
        }
    }
    
    private void loadDashboardData() {
        try {
            // Query dashboard information
            Dashboard dashboard = [
                SELECT Id, Title, Description, CreatedDate, LastModifiedDate
                FROM Dashboard
                WHERE Id = :dashboardId
                LIMIT 1
            ];
            
            if (dashboard != null) {
                dashboardTitle = dashboard.Title;
                dashboardDescription = dashboard.Description;
                
                // Generate the dashboard image URL
                // This is the KEY part - constructing the proper URL
                dashboardImageUrl = getDashboardImageUrl(dashboardId);
                
                generatedDate = System.now().format('MMMM dd, yyyy \'at\' hh:mm a');
            }
        } catch (Exception e) {
            System.debug('Error loading dashboard data: ' + e.getMessage());
            dashboardTitle = 'Error Loading Dashboard';
            dashboardDescription = 'An error occurred while loading the dashboard: ' + e.getMessage();
        }
    }
    
    /**
     * THIS IS THE KEY METHOD - Get the Dashboard Image URL
     * 
     * The dashboard image URL follows this pattern:
     * /analytics/dashboards/{DASHBOARD_ID}?render=true
     * 
     * OR for specific dashboard component:
     * /analytics/dashboards/{DASHBOARD_ID}?render=true&_STAT=xlsx&size=L
     */
    private String getDashboardImageUrl(String dbId) {
        String baseUrl = URL.getOrgDomainUrl().toExternalForm();
        
        // Method 1: Use the rendering URL (most reliable for PDF export)
        String imageUrl = baseUrl + '/analytics/dashboards/' + dbId + '?render=true';
        
        // Method 2: Direct visualization (if Method 1 doesn't work)
        // String imageUrl = baseUrl + '/analytics/dashboards/' + dbId;
        
        System.debug('Dashboard Image URL: ' + imageUrl);
        return imageUrl;
    }
}