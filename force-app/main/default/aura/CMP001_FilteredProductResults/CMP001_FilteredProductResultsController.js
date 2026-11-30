({
    doInit : function(component, event, helper) { 
        helper.getColumnAndAction(component);
    },
    
    handleNext : function(component, event, helper) { 
        var pageNumber = component.get("v.pageNumber");
        helper.handleOverallSelected(component , pageNumber , ++pageNumber);
        helper.getData(component, helper);
    },
    
    handlePrev : function(component, event, helper) {        
        var pageNumber = component.get("v.pageNumber");
        helper.handleOverallSelected(component , pageNumber , --pageNumber);
        helper.getData(component, helper);
    },
    
    handleDataChange : function(component, event, helper) {        
        var resultData = component.get("v.data");
        if(resultData.length < component.get("v.pageSize")){
            component.set("v.isLastPage", true);
        } else{
            component.set("v.isLastPage", false);
        }
        component.set("v.dataSize", resultData.length);
        var pageNumber = component.get("v.pageNumber");
        var overallSelectedRows = component.get("v.overallSelectedRows") || {};
        component.set("v.currentSelectedRows", []);
        component.set("v.spinner" , false);
    },
    
    selectedRows : function(component, event, helper) {
        
        var selectedRows = event.getParam('selectedRows');
        var currentSelectedRows = [];
        
            selectedRows.forEach(function(selectedRow) {
                currentSelectedRows.push(selectedRow);
            });
       
        var currentPage = component.get("v.pageNumber");
        component.set("v.currentSelectedRows", currentSelectedRows);
        helper.handleOverallSelected(component, currentPage, currentPage);
    },
    
    handleRowAction: function ( cmp, event, helper ) {
        
        var action = event.getParam( 'action' );
        var row = event.getParam( 'row' );
        var recId = row.Id;
        
        switch ( action.name ) {
            case 'edit':
                var editRecordEvent = $A.get("e.force:editRecord");
                editRecordEvent.setParams({
                    "recordId": recId
                });
                editRecordEvent.fire();
                break;
            case 'view':
                var viewRecordEvent = $A.get("e.force:navigateToURL");
                viewRecordEvent.setParams({
                    "url": "/" + recId
                });
                viewRecordEvent.fire();
                break;
        }
    },
    
    resetSelection : function(component, event, helper) {
        var overallSelectedRows = {};
        var pageNumber = component.get("v.pageNumber");
        var currentPage = component.get("v.pageNumber");
        component.set("v.overallSelectedRows", overallSelectedRows);
        component.set("v.currentSelectedRows", overallSelectedRows[pageNumber] || []);
        helper.handleOverallSelected(component, currentPage, currentPage);
    }
})