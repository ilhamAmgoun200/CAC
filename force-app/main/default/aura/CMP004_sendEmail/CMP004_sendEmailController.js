({
    doInit : function(component, event, helper) {
        //Récupération du Info à partir du devis 
        helper.getInitialData(component, event);
    },
    sendMail: function(component, event, helper) {  
        helper.sendHelper(component); 
    },
    closeModel: function(component, event, helper) {
        component.set("v.isSendEmailOpen", false);
    },
    
    
    
})