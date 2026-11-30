({
	doInit: function(component, event, helper) {
     
    },   

    //******************** Generation Du PDF ****************************************//
    savePDF: function(component, event, helper) {
        var action = component.get("c.saveDevisPDF");
        action.setParams({ devisId : component.get("v.recordId") });
        action.setCallback(this, function(response) {
            var state = response.getState();
            //alert('###### state ######## ' + state);
            if (state === "SUCCESS") {
                component.set("v.isOpen", false);
				var infoToast = component.get("v.devisfields.Devis_genere__c");
               if(infoToast == true){
					var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Information',
                        message: 'Vous avez généré une nouvelle version du devis !',
                        type: 'info',
                        
                    });
                    toastEvent.fire(); 
                    $A.get('e.force:refreshView').fire();
                    
                }
                else{
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                		title: "Success!",
                        message: "Devis enregirstré avec succès !",
                        type: "success"
                    });
               toastEvent.fire();
               $A.get('e.force:refreshView').fire();
                
                }
            }
            else if (state === "INCOMPLETE") {
                alert('INCOMPLETED ! ');
            }
            else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            console.log("Error message: " + 
                                        errors[0].message);
                        }
                    } else {
                        console.log("Unknown error");
                    }
            }else{
                
                alert('Vous n\'êtes pas autorisé à enregistrer le devis ! ');
            }
        });
        $A.enqueueAction(action);
        
        
    },
    
    openModel: function(component, event, helper) {
        
      component.set("v.isOpen", true);
    },
    
    closeModel: function(component, event, helper) {
      component.set("v.isOpen", false);
   },
    
    //******************** Email -> Client  ****************************************//
   	
    customerEmail: function(component, event, helper) {
      component.set("v.isClient", true);
      component.set("v.isSendEmail", true);
   },
    
    
    //******************** Email -> Expert  ****************************************//
    expertEmail: function(component, event, helper) {
        //set email info
      component.set("v.isClient", false);
      component.set("v.isSendEmail", true);
   },

})