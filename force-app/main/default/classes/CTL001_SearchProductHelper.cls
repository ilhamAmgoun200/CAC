public without sharing class CTL001_SearchProductHelper {
    public static List<String> exceptionTypes = new List<String>{
        'DATETIME' ,
            'CURRENCY',
            'DATE',
            'PICKLIST',
            'MULTIPICKLIST',
            'TIME',
            'INTEGER',
            'BOOLEAN',
            'PERCENT',
            'REFERENCE' 
            };
    public static String       defaultType    = 'STRING';
    
    public static List<Schema.FieldSetMember> getFieldSetMembers(String objectTypeName,String fieldSetName) {
        DescribeSObjectResult[] describes = Schema.describeSObjects(new String[] { objectTypeName});
        if (describes != null && describes.size() > 0) {
            // There should only be the one match for the one object type name
            Schema.FieldSet fs = describes[0].fieldSets.getMap().get(fieldSetName);
            return fs.fields;
        } else {
            return new List<Schema.FieldSetMember>();
        }
    }
    
    public static FieldWrapper setWrapper(Schema.FieldSetMember member , String objName){
        String label      = member.getLabel();
        String name       = member.getFieldPath();
        String fieldtype  = getType(member.getType());
        String lookupName ='';
        List<PicklistOption> options = new List<PicklistOption>();
        if(fieldtype   == 'PICKLIST' || fieldtype == 'MULTIPICKLIST'){
            options    = getOptions(member.getSObjectField());
        }
        if(fieldtype   == 'REFERENCE'){
            label      = setRefrenceLabel(label);
            lookupName = getRelationship(objName, name);
        }
        return new FieldWrapper(label , name , fieldtype , lookupName , options);
    }
    
    public static String setRefrenceLabel(String label){
        return label.split(' ID')[0];
    }
    
    public static String getType(Schema.DisplayType fieldType){
        String typefieldS = fieldType + '';
        if(exceptionTypes.contains(typefieldS)){
            return typefieldS;
        }
        return defaultType;
    }
    
    public static List<PicklistOption> getOptions(Schema.sObjectField field){
        List<PicklistOption>       options     = new List<PicklistOption>();
        Schema.DescribeFieldResult fieldResult = field.getDescribe();
        List<Schema.PicklistEntry> ple         = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            options.add(new PicklistOption(pickListVal.getLabel() , pickListVal.getValue()));
        }     
        return options;
    }
    
    public static Boolean isRange(String fieldtype){
        List<String> types = new List<String>{'DATE' , 'DATETIME' , 'CURRENCY' , 'NUMBER' , 'PERCENT' , 'TIME'};
            return types.contains(fieldtype);
    }
    
    public static String getRelationship(String selectedObject , String selectedField){
        // Get the describe for the object
        DescribeSObjectResult objResult = Schema.getGlobalDescribe().get(selectedObject).getDescribe();
        // Get the field dynamically
        DescribeFieldResult fieldResult = objResult.fields.getMap().get(selectedField).getDescribe();
        return fieldResult.getRelationshipName();
    }
    
    public class PicklistOption {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String value;
        
        public PicklistOption(String label , String value){
            this.label = label;
            this.value = value;
        }
    }
    
    public class FieldWrapper {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String name;
        @AuraEnabled
        public String fieldtype;
        @AuraEnabled
        public Boolean isRange;
        @AuraEnabled
        public String lookupName;
        @AuraEnabled
        public List<PicklistOption> options;
        
        public fieldWrapper(String label , String name , String fieldtype , String lookupName , List<PicklistOption> options){
            this.label = label;
            this.name = name;
            this.fieldtype = fieldtype;
            this.options = options;
            this.isRange = isRange(fieldtype);
            this.lookupName = lookupName;
        }
    }
    
    public class ResultWrapper {
        @AuraEnabled
        public List<SObject> data;
        @AuraEnabled
        public Integer totalSize;
        
        public ResultWrapper(List<SObject> data , Integer totalSize){
            this.data = data;
            this.totalSize = totalSize;
            
        }
    }
}