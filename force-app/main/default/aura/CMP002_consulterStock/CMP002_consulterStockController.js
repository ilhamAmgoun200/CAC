({
    doInit : function(component, event, helper) {
       
                    component.set("v.searchType" , 'CAC_003_Stock__c');
                    component.set("v.currentObj" , 'CAC_003_Stock__c');
                    component.set("v.filterObj" , 'CAC_003_Stock__c');
                    component.set("v.isstockVN" , true);
                    component.set("v.isstock" , true);
                    component.set("v.isproduct" ,false);
                    component.set("v.opp",null);
                    component.set("v.isfilterchanged" , true);
    },  
    
    handleSearchEvent : function (component , event , helper) {
        helper.search(component , event);
    },
    
    closePopup: function (component, event, helper) {
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },
    
    closeModel: function(component, event, helper) {
        // for Hide/Close Model,set the "isOpen" attribute to "Fasle"  
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },
    
})