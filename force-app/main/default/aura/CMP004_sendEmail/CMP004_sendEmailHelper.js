({
    
    getInitialData: function(component, event){
        var action = component.get("c.emailInfos");
        action.setParams({ 'devisId' : component.get("v.devisId"),
                          'isClient' : component.get("v.isClient")});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                component.set('v.to', storeResponse.toAdresse);
                component.set('v.body', storeResponse.body.split('\r\n').join('<br/>'));
                component.set('v.subject', storeResponse.subject);  
                component.set('v.contentVertionId', storeResponse.attachedFileId);
                if(component.get('v.contentVertionId') != null){
                    var url = '/sfc/servlet.shepherd/version/download/' + component.get('v.contentVertionId');
                	component.set('v.attachedFileUrl', url);
                }
                else{
                    var url = null;
                	component.set('v.attachedFileUrl', url);
                }
                
                component.set('v.whoId', storeResponse.whoId );
            }             
        });
        $A.enqueueAction(action);
        
        
    }, 
    sendHelper: function(component) {
        try
        { 
        // call the server side controller method 	
        var action = component.get("c.sendMailMethod");
        // set the 3 params to sendMailMethod method   
        action.setParams({
            'to': component.get('v.to'),
            'copie': component.get('v.copie'),
            'cci': component.get('v.cci'),
            'contentVertionId': component.get('v.contentVertionId'),
            'subject': component.get('v.subject'),
            'body': component.get('v.body'),
            'devisId': component.get('v.devisId'),
            'whoId': component.get('v.whoId'),
        });
        action.setCallback(this, function(response) {
            var state = response.getState(); 
            console.log(JSON.stringify(response));
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                var to;
                if(component.get("v.isClient")){
                    to = 'au client';
                }
                else{
                    to = "à l\'expert";
                }
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                		title: "Success!",
                        message: "Le devis a bien été envoyé " + to,
                        type: "success"
                    });
               toastEvent.fire();
               $A.get('e.force:refreshView').fire();
                component.set("v.isSendEmailOpen", false);
            }
            else if (state === "ERROR") {
                var errors = response.getError(); 
            }
        });
        $A.enqueueAction(action);
            
        }
        catch(error){
            //(JSON.stringify(error));
        }
        
    },
})