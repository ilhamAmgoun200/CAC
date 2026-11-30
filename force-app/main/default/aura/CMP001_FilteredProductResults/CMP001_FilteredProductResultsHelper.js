({
    getColumnAndAction : function(component) {
        var selectedObject = component.get("v.currentObj");
        var isstockVO = component.get("v.isstockVO");

       

        var action = component.get("c.getDatableFields");
        action.setParams({ selectedObj : selectedObject});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var answer = action.getReturnValue();
                this.setColumnsAndActions(component , answer);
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
    },
    
    setColumnsAndActions : function(component , cols){
        var columns = new Array();
        cols.forEach(function(col) {
            if(col.fieldtype == 'REFERENCE'){
                columns.push({label: col.label, fieldName: col.lookupName+".Name" , type: 'text'});
            }

            else if(col.fieldtype == 'CURRENCY'){
                columns.push({label: col.label, fieldName: col.name , type: 'currency', typeAttributes: { currencyCode: { fieldName: 'CurrencyIsoCode' }, currencyDisplayAs: "code" }});
            }else if(col.label == 'Product Name'){
                columns.push({label: col.label, fieldName: col.name , type: col.fieldtype,wrapText: true});
            }else{
                columns.push({label: col.label, fieldName: col.name , type: col.fieldtype});
        }
        });
        var actions = [
            { label: 'Afficher Stock', name: 'view' } ];
        columns.push( { type: 'action', typeAttributes: { rowActions: actions } });
        component.set('v.columns', columns);
        console.log('v.columns' +JSON.stringify(columns));
    },
    
    getData : function(component, helper) {
        component.set('v.spinner' , true);
        var filterValues = component.get("v.filterValues");
        var selectedObject = component.get("v.currentObj");
        var pageSize       = component.get("v.pageSize");
        var pageNumber     = component.get("v.pageNumber");
        var filterLogic    = component.get("v.filterLogic");
        var searchKeyvalue = component.get("v.searchKeyvalue");
        var isTestDrive = component.get('v.isTestDrive');
        var localisation = component.get('v.localisation');
        var Isoffer = component.get("v.Isoffer");       
        var action = component.get("c.getFilterResultsPage");
       
        action.setParams({ filters : JSON.stringify(filterValues) , filterLogic : filterLogic , selectedObject : selectedObject , pageSize : pageSize , pageNumber : pageNumber, quickSearchKey:searchKeyvalue});

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var answer = action.getReturnValue();
                component.set("v.data" , this.flattenData(answer));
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
        
    },
    
    handleOverallSelected : function(component, oldPageNumber, newPageNumber) {
        var currentSelectedRows = component.get("v.currentSelectedRows");
        var overallSelectedRows = component.get("v.overallSelectedRows") || {};
        
        overallSelectedRows[oldPageNumber] = currentSelectedRows;
        
        component.set("v.pageNumber", newPageNumber);
        component.set("v.overallSelectedRows", overallSelectedRows);
        component.set("v.currentSelectedRows", overallSelectedRows[newPageNumber] || []);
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

    flattenData : function(data){
        var toReturn = new Array();
        var flattenObj;
        for(var obj in data){
            flattenObj = this.flattenObject(data[obj]);
            toReturn.push(flattenObj);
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
    }
})