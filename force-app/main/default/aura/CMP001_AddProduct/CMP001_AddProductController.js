({
    doInit: function(component, event, helper){
        
        var opportunityProduct = component.get("v.oppProduct")
        var oppId = component.get("v.oppId");
        var stockId = component.get("v.stockId");
        var action1 = component.get("c.initOpplineItem");
        component.set("v.spinner",true);
        action1.setParams({ stockId : stockId,OppId:oppId });
        action1.setCallback(this, function(response) {
        var state = response.getState();
        if (state === "SUCCESS") {
            var answer = action1.getReturnValue();
            console.log(answer)
            opportunityProduct=answer;
            var prixVehiculeHT = (opportunityProduct.Product2.CAC_026_Prix_public_TTC__c + opportunityProduct.CAC_042_Couleur_exterieure__r.CAC_002_Prix__c + opportunityProduct.Prix_options__c)/1.2 ;
            console.log(prixVehiculeHT)
            var prixVenteHorsDP = opportunityProduct.CAC_003_Destockage__c ? opportunityProduct.CAC_035_Prix_destockage__c :opportunityProduct.CAC_026_Prix_conseille_cle_main_hors_DP__c;
            opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c = parseFloat(opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c);
            opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c = parseFloat(opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c);
             try{
            var Opportunity = component.get("v.opp");
            var cat1Min=$A.get("$Label.c.DP_Categorie1Min");
            var cat1Max=$A.get("$Label.c.DP_Categorie1Max");
            var cat2Max=$A.get("$Label.c.DP_Categorie2Max");
            var cat3Max=$A.get("$Label.c.DP_Categorie3Max");
            
            var cat1Percent=$A.get("$Label.c.DP_Categorie1Percent");
            var cat2Percent=$A.get("$Label.c.DP_Categorie2Percent");
            var cat3Percent=$A.get("$Label.c.DP_Categorie3Percent");
            var cat4Percent=$A.get("$Label.c.DP_Categorie4Percent");
            
            var prix_vente_HTT = (opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c - opportunityProduct.CAC_009_Frais_d_immatriculation__c - opportunityProduct.CAC_011_Frais_de_mise_en_service_HT__c*1.2) / 1.2;
            var Dp = 0;
            prix_vente_HTT = Number(prix_vente_HTT);
            console.log(prix_vente_HTT)
            var IsTaxeLuxe = opportunityProduct.Product2.CAC_014_Droit_proportionnel_appliquable__c;
            console.log('IsTaxeLuxe'+IsTaxeLuxe)
            if(Opportunity.Exo_DP__c || !IsTaxeLuxe){
                Dp = 0;
            }else{
                if(prix_vente_HTT<cat1Min){// <400 000
                    Dp = 0;
                }else if(prix_vente_HTT>=cat1Min && prix_vente_HTT<cat1Max){//de 400.000 à 600.000 DH
                    Dp = cat1Percent;
                }else if(prix_vente_HTT>=cat1Max && prix_vente_HTT<cat2Max){//de 600.000 à 800.000 DH
                    Dp = cat2Percent;
                }else if(prix_vente_HTT>=cat2Max && prix_vente_HTT<cat3Max){//de 800.000 DH à 1.000.000 DH
                    Dp = cat3Percent;
                }else if(prix_vente_HTT>=cat3Max){//Supérieure à 1.000.000 DH
                    Dp = cat4Percent;
                }
            }
            
            console.log(Dp);
            var prix_Dp = prix_vente_HTT * Dp / 100;
            opportunityProduct.CAC_027_Droit_proportionnel__c =prix_Dp;
           
        }catch(error){
            console.log(error);
        }
            component.set("v.Dp",opportunityProduct.CAC_027_Droit_proportionnel__c);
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
        opportunityProduct.Discount = 0;
        opportunityProduct.CAC_063_Remise_applique_prix_conseill_HT__c = Number(opportunityProduct.CAC_063_Remise_applique_prix_conseill_HT__c);


     
            console.log("inside save");
            var action1 = component.get("c.upsertProduit");
            console.log(JSON.stringify(opportunityProduct));
            var quantity = Number(opportunityProduct.Quantity)
            var opportunityLineItems = [];
            for(var i = 0;i<quantity;i++){
                var oppLineItem = opportunityProduct;
                oppLineItem.Quantity = 1;
                //oppLineItem.CAC_028_Prix_de_vente_cl_en_main__c =Number(oppLineItem.CAC_028_Prix_de_vente_cl_en_main__c).toFixed(2);
                console.log(JSON.stringify(oppLineItem))
                opportunityLineItems.push(oppLineItem);
            }
            console.log(JSON.stringify(opportunityLineItems))
            component.set("v.spinner",true);
            action1.setParams({ items : opportunityLineItems});
            action1.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    component.set("v.spinner",false);
                    $A.get('e.force:refreshView').fire();
                    var dismissActionPanel = $A.get("e.force:closeQuickAction");
                    dismissActionPanel.fire();
    
                    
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
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        },
        handlePrevious: function (component, event, helper) {
            console.log('Navigating to the previous step');
            
            // Use the flow navigation event to move to the previous screen
            var navigate = component.get("v.navigateFlow");
            if (navigate) {
                navigate("BACK");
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