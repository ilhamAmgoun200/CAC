({
    doInit : function(component, event, helper) {
        helper.setFields(component , event);

    },
    
    handleChangeField : function(component, event, helper) {
        helper.setOperators(component , event);
    },
    
    addFilterRow : function(component, event, helper) {
        var selectedField = component.get("v.selectedField");
        if(selectedField != ''){
            var selectedValue = component.get("v.selectedValue");
            var selectedOperator = component.get("v.selectedOperator");
            var fieldsMap = component.get("v.fieldsMap");
            if(selectedValue == '' && fieldsMap[selectedField].fieldtype!='STRING'){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error!",
                    "message": "Please enter a value"
                });
                toastEvent.fire();
            }
            else{
                if(selectedValue == '' && fieldsMap[selectedField].fieldtype=='STRING'){
                    selectedValue = '""';
                }
                var row = {fieldName: selectedField , field: fieldsMap[selectedField].label , operator: selectedOperator , value: selectedValue , isWithoutQuotes: fieldsMap[selectedField].isWithoutQuotes};
                var filters = component.get("v.filters");
                filters.push(row);
                component.set("v.filters" , filters);
                component.set("v.selectedValue" , '');
            }
        }
        else
        {
            helper.showToast('warning', 'WARNING', 'You must select at least one field to filter');
        }
        
    },
    
    removeRow : function(component, event, helper) {
        var ctarget = event.currentTarget;
        var index = ctarget.dataset.value;
        var filters = component.get("v.filters");
        filters.splice(index, 1);
        component.set("v.filters" , filters);
    },
    
    addFilterLogic : function(component, event, helper) {
        component.set('v.isCustomLogic',true);
    },
    
    removeFilterLogic : function(component, event, helper) {
        component.set('v.filterLogic' , '');
        component.set('v.isCustomLogic',false);
    },
    
    handleChangeObj : function(component, event, helper) {
        component.set('v.filterLogic' , '');
        component.set('v.isCustomLogic',false);
        component.set("v.filters" , []);
        component.set("v.selectedValue" , '');
        component.set("v.selectedField" , '');
        component.set("v.selectedOperator" , '');
        component.set("v.ProductSearchKeyvalue",'');
        helper.setFields(component , event);
    },
    
    search : function(component, event, helper) {
        var cmpEvent = component.getEvent('ApplyFilterSearchEvt');
        cmpEvent.setParams({
            "filters"       : component.get('v.filters') , 
            "filterLogic"   : component.get('v.filterLogic'),
            "quickSearchKey": component.get('v.ProductSearchKeyvalue')});
        cmpEvent.fire();
    },
    
    toggleSection : function(component, event, helper) {
        // dynamically get aura:id name from 'data-auraId' attribute
        var sectionAuraId = event.target.getAttribute("data-auraId");
        // get section Div element using aura:id
        var sectionDiv = component.find(sectionAuraId).getElement();
        /* The search() method searches for 'slds-is-open' class, and returns the position of the match.
         * This method returns -1 if no match is found.
        */
        var sectionState = sectionDiv.getAttribute('class').search('slds-is-close'); 
        
        // -1 if 'slds-is-open' class is missing...then set 'slds-is-open' class else set slds-is-close class to element
        if(sectionState == -1){
            sectionDiv.setAttribute('class' , 'slds-section slds-is-close');
        }else{
            sectionDiv.setAttribute('class' , 'slds-section slds-is-open');
        }
    }
})