({
    doInit : function(component, event, helper) {
        var recordId=component.get("v.recordId");
        console.log(recordId)
        var action = component.get("c.getOpportunity");
        action.setParams({ id : recordId });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
              
                var answer = action.getReturnValue();
                var recordType = answer.RecordType.DeveloperName;
                component.set("v.objectApiName" , "Opportunity");
                component.set("v.opp",answer);
                    component.set("v.searchType" , 'CAC_003_Stock__c');
                    component.set("v.currentObj" , 'CAC_003_Stock__c');
                    component.set("v.filterObj" , 'CAC_003_Stock__c');
                    component.set("v.isstockVN" , recordType == 'CAC_Vente_Normale');
                    component.set("v.isstock" , true);
                    component.set("v.isproduct" ,false);
                    component.set("v.isfilterchanged" , true);
       
                helper.getAllRequestFields(component, event);
            }
            else{
                var errors = response.getError();
                var message = 'Unknown error';
                if(errors && Array.isArray(errors) && errors.length > 0) {
                    message = errors[0].message;
                }
                helper.showToast('error', 'ERREUR', message);
            }
        });
        $A.enqueueAction(action);
        var action1 = component.get("c.getLocalisation");
                action1.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var answer = action1.getReturnValue();
                        console.log(answer);
                        component.set("v.localisation" , answer);

                        
                    }
                    else{
                        var errors = response.getError();
                        console.log(errors)
                        var message = 'Unknown error';
                        if(errors && Array.isArray(errors) && errors.length > 0) {
                            message = errors[0].message;
                        }
                        helper.showToast('error', 'ERREUR', message);
                    }
                });
                $A.enqueueAction(action1);  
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
    
    next :function(component, event, helper) {
        var selectedproducts = component.get("v.selectedRows");
        var isstock = component.get('v.isstock');

        var products         = new Array();
        var productsName         = new Array();
        var stockIds = new Array();
        var IsTaxeLuxes = new Array();
        if(isstock){
            selectedproducts.forEach(function(selectedRow) {
                if(selectedRow != 'undefined' && selectedRow != null && JSON.stringify(selectedRow) != '{}'){
                    products = products.concat(selectedRow[0].Produit__c);
                    productsName = productsName.concat(selectedRow[0]['Produit__r.Name']);
                    IsTaxeLuxes = IsTaxeLuxes.concat(selectedRow[0]['Produit__r.CAC_014_Droit_proportionnel_appliquable__c']);
                    stockIds = stockIds.concat(selectedRow[0].Id);
                }
            });
            if(products.length < 1){
                helper.showToast('error' , 'Erreur!!' , 'Merci de sélectionner un élément.');
            }
            else{
                console.log(products);
                console.log(productsName);
                var objaRecordId  = component.get("v.recordId");
                var objectAPIname = component.get("v.objectApiName");
                var productId     = products;
                var productName   = productsName;
                var stockId = stockIds;
                if(objectAPIname =='Opportunity'){
                    component.set("v.opportunityId" , objaRecordId);
                    component.set("v.stockId" , stockId[0]);
                    component.set("v.productId" , productId[0]);
                    component.set("v.productName" , productName[0]);
                    component.set("v.isVisibleOpp" , true);
                    component.set("v.isVisible" , false);
                    component.set("v.isVisibleQuote" , false);
                    component.set("v.IsTaxeLuxe" , IsTaxeLuxes[0]);
                }
            }        
        }

    }
    
})