({
    doInit: function(component, event, helper){
        
        var opportunityProduct = component.get("v.oppProduct")
        var oppLineId = component.get("v.oppLineId");
        var action1 = component.get("c.getOpplineItem");
        component.set("v.spinner",true);
        action1.setParams({ oppLineId : oppLineId});
        action1.setCallback(this, function(response) {
        var state = response.getState();
        if (state === "SUCCESS") {
            var answer = action1.getReturnValue();
            console.log(answer)
            opportunityProduct=answer;
            var prixVehiculeHT = (opportunityProduct.Product2.CAC_026_Prix_public_TTC__c + opportunityProduct.CAC_042_Couleur_exterieure__r.CAC_002_Prix__c + opportunityProduct.Prix_options__c)/1.2 ;
            console.log(prixVehiculeHT)
            var Dp = opportunityProduct.CAC_027_Droit_proportionnel__c;
            var prixVenteHorsDP = opportunityProduct.CAC_003_Destockage__c ? opportunityProduct.CAC_035_Prix_destockage__c :opportunityProduct.CAC_026_Prix_conseille_cle_main_hors_DP__c;
            opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c = parseFloat(opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c);
            opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c = parseFloat(opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c);

            component.set("v.Dp",Dp);
            component.set("v.prixVenteHorsDP",prixVenteHorsDP);  
            component.set("v.prixVehiculeHT",prixVehiculeHT);  
            component.set("v.oppProduct",opportunityProduct);
            component.set("v.spinner",false);
           
    }else{
        var errors = response.getError();
        var message = 'Unknown error';
        if(errors && Array.isArray(errors) && errors.length > 0) {
            message = errors[0].message;
        }
        helper.showToast('error', 'ERREUR', message);
    }
    });
    $A.enqueueAction(action1); 
           
    },
    save: function(component, event, helper){
        var opportunityProduct = component.get("v.oppProduct");
        opportunityProduct.CAC_063_Remise_applique_prix_conseill_HT__c = Number(opportunityProduct.CAC_063_Remise_applique_prix_conseill_HT__c);

            console.log("inside save");
            var action1 = component.get("c.upsertProduit");
            console.log(JSON.stringify(opportunityProduct))
            component.set("v.spinner",true);
            var opportunityLineItems = [];
            opportunityLineItems.push(opportunityProduct);
            action1.setParams({ items : opportunityLineItems});
            action1.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    component.set("v.spinner",false);
                    $A.get('e.force:refreshView').fire();
                    var dismissActionPanel = $A.get("e.force:closeQuickAction");
                    dismissActionPanel.fire();
                    var navigate = component.get("v.navigateFlow");
                    navigate("FINISH");
                    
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
            $A.enqueueAction(action1); 

       
               
               
        },
        closePopup: function (component, event, helper) {
            console.log("quitteer");
            var navigate = component.get("v.navigateFlow");
            if (navigate) {
                navigate("FINISH");
            }

        },
        
        closeModel: function(component, event, helper) {
            // for Hide/Close Model,set the "isOpen" attribute to "Fasle"  
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        },
        toggleSection : function(component, event, helper) {
            // dynamically get aura:id name from 'data-auraId' attribute
            var sectionAuraId = event.target.getAttribute("data-auraId");
            
            // get section Div element using aura:id
            var sectionDiv = component.find(sectionAuraId).getElement();
            console.log("section div")
            console.log(sectionDiv)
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
        },
    handleToggleChanged : function(component, event, helper) {
     /*   var checked = component.get("v.checked");
        if(checked){
            component.set("v.calculateDiscount",true);
			component.set("v.calculateUnitPrice",false);
        }else{
            component.set("v.calculateDiscount",false);
			component.set("v.calculateUnitPrice",true);
        }*/
    },
       onChangeUnitPrice: function(component, event, helper) {
    	var run=component.get("v.checked");
        if(run){
            helper.onChangeUnitPrice(component,event,helper)
        } 
} ,
    onChangeDiscount: function(component, event, helper) {
    	var run=component.get("v.checked");
        if(!run){
            helper.onChangeDiscount(component,event,helper)
		}    
    }
})