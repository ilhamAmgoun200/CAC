({
    setFields : function(component , event) {
        component.set('v.spinner' , true);

       
        var action = component.get("c.getFields");
        var selectedObject = component.get("v.selectedObj");
        
        action.setParams({ selectedObject : selectedObject, isParent: false , parentName:''});
        action.setCallback(this, function(response) {
            var state = response.getState(); 
            if (state === "SUCCESS") {
                component.set("v.fieldsMap" , response.getReturnValue());
                var values = Object.values(response.getReturnValue());
                values.splice(0,0,{label:'Select a field'});
                component.set("v.fields" , values);
                component.set('v.spinner' , false);
            }
            else {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                    errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    
    pushNewRow:function(component , event, selectedField, selectedValue, selectedOperator) {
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
    },
    
    setOperators : function(component , event) {
        component.set('v.spinner' , true);
        var fieldsMap     = component.get("v.fieldsMap");
        var selectedField = component.get("v.selectedField");
        
        if(selectedField == 'Select a field'){
            component.set("v.operators" , []);
            component.set('v.selectedValue' , '');
            component.set("v.selectedField",'');
            this.setFields(component , event);
        }
        else{
            var operators     = fieldsMap[selectedField].operators;
            component.set("v.operators" , operators);
            component.set("v.selectedOperator" , operators[0].value);
            component.set('v.selectedValue' , '');
            component.set("v.currentField" , fieldsMap[selectedField]);
            component.set('v.spinner' , false);
        }
        
    },

    //SHOW ERROR/SUCCESS MESSAGE
    showToast : function(type, title, message){
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "type":  type,
            "duration":'5000',
            "message": message
        });
        toastEvent.fire();
        window.scrollTo(0, 0);
    }
})