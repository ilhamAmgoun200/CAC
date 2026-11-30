({
    getAllRequestFields : function(component , event) {
        component.set("v.spinner" , true);
        var action = component.get("c.getRequestFields");
        var selectedObject = component.get("v.currentObj");
        var Opportunity = component.get("v.opp");
        console.log(Opportunity);
        action.setParams({ selectedObj : selectedObject});
        action.setCallback(this, function(response) {
            var state = response.getState();
            component.set("v.spinner" , false);
            if (state === "SUCCESS") {
                var answer = action.getReturnValue();
                component.set("v.requestFields" , answer);
                component.set("v.data" , []);
                component.set("v.dataNotAvailbale" , []);
            }
            else{
                var errors = response.getError();
                var message = 'Unknown error';
                if(errors && Array.isArray(errors) && errors.length > 0) {
                    message = errors[0].message;
                }
                helper.showToast('error', 'Error', message);
            }
        });
        $A.enqueueAction(action); 
    },
    
    search : function(component , event){
        component.set("v.spinner" , true);
        var filters = event.getParam("filters");
        var filterLogic = event.getParam("filterLogic");
        var quickSearchKey = event.getParam("quickSearchKey");
        if(filterLogic === 'undefined') filterLogic='';
        var selectedObject = component.get("v.filterObj");
        var pageSize = component.get("v.pageSize");
        var action = component.get("c.getFilterResults");
        var localisation = component.get('v.localisation');
        var Opportunity = component.get('v.opp');
        var recordType = Opportunity.RecordType.DeveloperName;
      
        action.setParams({ filters : JSON.stringify(filters) , filterLogic : filterLogic , selectedObject : selectedObject , pageSize : pageSize , pageNumber : 1, quickSearchKey:quickSearchKey});
        action.setCallback(this, function(response) {
            var state = response.getState();
            component.set("v.spinner" , false);
            if (state === "SUCCESS") {
                var answer = action.getReturnValue();
                console.log('data');
                console.log(answer.data);
                component.set("v.currentObj" , selectedObject); 
                component.set("v.filterValues" , filters);
                component.set("v.filterLogic" , filterLogic);
                component.set("v.searchKeyvalue", quickSearchKey);
                component.set("v.pageNumber" , 1);
                component.set("v.pageNumber" , 1);
				var resultData = resultData = answer.data;
                component.set("v.data" , this.flattenData(resultData));
                component.set("v.allDataSize" , answer.totalSize);
                component.set("v.selectedRows" , {});
                
            }
            else{
                this.showToast('error', 'Error', "An unexpected error has occurred. Please check your filter logic");
            }
        });
        $A.enqueueAction(action);

        
    },
    
    
    flattenData : function(data){
        var toReturn = new Array();
        var flattenObj;
        for(var obj in data){
            flattenObj = this.flattenObject(data[obj]);
            toReturn.push(flattenObj);
        }
        return toReturn;
    },
    
    flattenObject : function(ob){
        var toReturn = {};
        for (var i in ob) {
            if (!ob.hasOwnProperty(i)) continue;
            
            if ((typeof ob[i]) == 'object') {
                var flatObject = this.flattenObject(ob[i]);
                for (var x in flatObject) {
                    if (!flatObject.hasOwnProperty(x)) continue;
                    
                    toReturn[i + '.' + x] = flatObject[x];
                }
            } else {
                toReturn[i] = ob[i];
            }
        }
        return toReturn;  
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
    },
    
    // Reload Page
    reloadPage : function(component , event){
        component.find('filterResult').resetSelection();
        $A.get("e.force:closeQuickAction").fire();
        window.location.reload();
    }
    
})