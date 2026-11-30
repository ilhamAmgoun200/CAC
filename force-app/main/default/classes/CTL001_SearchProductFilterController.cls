/**
 * CTL001_SearchProductFilterController calss with dynamic functions 
 * to get diferent fields for searching the right product
 * via product code/name or custom filter / logic filter
 */
public without sharing class CTL001_SearchProductFilterController {
    
    public static List<String> exceptionTypes    = new List<String>{
        'DATETIME' ,
            'CURRENCY',
            'DATE',
            'PICKLIST',
            'MULTIPICKLIST',
            'TIME',
            'INTEGER',
            'BOOLEAN',
            'DOUBLE',
            'PERCENT',
            'REFERENCE' 
            };
    public static List<String> numericTypes      = new List<String>{
                        'DATETIME' ,
                        'CURRENCY',
                        'DATE',
                        'TIME',
                        'INTEGER',
                        'PERCENT',
                        'DOUBLE'
                        };
    public static List<String> withoutQuoteTypes = new List<String>{
                                   'DATETIME' ,
                                    'CURRENCY',
                                    'DATE',
                                    'TIME',
                                    'INTEGER',
                                    'PERCENT',
                                    'DOUBLE',
                                    'BOOLEAN'
                                    };
    public static String defaultType = 'STRING';
    public static List<PicklistOption> basicOperators = new List<PicklistOption>{
                                       new PicklistOption('equals' , 'equals'),
                                       new PicklistOption('not equal to' , 'not equal to')
                                       };           
    public static List<PicklistOption> numericOptions = new List<PicklistOption>{
                                         new PicklistOption('less than' , 'less than'),
                                         new PicklistOption('grather than' , 'grather than'),
                                         new PicklistOption('less or equal' , 'less or equal'),
                                         new PicklistOption('grather or equal' , 'grather or equal')
                                         };                       
    public static List<PicklistOption> stringOptions  = new List<PicklistOption>{
                                   new PicklistOption('contains' , 'contains'),
                                    new PicklistOption('does not contain' , 'does not contain'),
                                    new PicklistOption('starts with' , 'starts with')
                                    };
                                        
    @AuraEnabled(cacheable=false)
    public static Map<String,FieldWrapper> getFields(String selectedObject, Boolean isParent , String parentName , String parentLabel){
            Map<String,FieldWrapper>        fields 		   = new Map<String,FieldWrapper>();
            Map<String, Schema.SObjectType> globalDescribe = Schema.getGlobalDescribe(); 
            Schema.SObjectType 				SObjectTypeObj = globalDescribe.get(selectedObject);
            Schema.DescribeSObjectResult    DescribeSObjectResultObj = SObjectTypeObj.getDescribe();
            Map<String, Schema.SObjectField> mapOfField              = DescribeSObjectResultObj.fields.getMap();
            Schema.FieldSet fieldSetObj        = DescribeSObjectResultObj.FieldSets.getMap().get('Stock_SearchFields_VN' );
               

            List<Schema.FieldSetMember> fieldSetMemberList = fieldSetObj.getFields();
            FieldWrapper fieldWrapper;
            for(Schema.FieldSetMember fieldSetMemberObj : fieldSetMemberList) {
                Schema.SObjectField 	   field         = mapOfField.get(fieldSetMemberObj.getFieldPath());
                Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
                System.debug('field : '+fieldDescribe.isFilterable());
                if(isParent && fieldDescribe.isFilterable() && fieldDescribe.isAccessible()){
                    if(fieldDescribe.getType() != schema.displaytype.address){
                        fieldWrapper = setWrapper(fieldDescribe , selectedObject , isParent , parentName , parentLabel);
                        fields.put(fieldWrapper.name , fieldWrapper);
                    }
                }
                else if(fieldDescribe.isFilterable() && fieldDescribe.isAccessible()){
                    if(fieldDescribe.getType() != schema.displaytype.address){
                        fieldWrapper = setWrapper(fieldDescribe , selectedObject , isParent , parentName , parentLabel);
                        fields.put(fieldWrapper.name , fieldWrapper);
                    }
                }
            }
            return fields;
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
    
    public static List<PicklistOption> getOperators(String fieldtype){
        List<PicklistOption> options = new List<PicklistOption>();
        options.addAll(basicOperators);
        if(numericTypes.contains(fieldtype)){
            options.addAll(numericOptions);
        }
        else if(fieldtype != 'BOOLEAN' && fieldtype != 'PICKLIST' && fieldtype !='MULTIPICKLIST'){
            //options.addAll(numericOptions);
            options.addAll(stringOptions);
        }
        return options;
    }
    
    public static FieldWrapper setWrapper(Schema.DescribeFieldResult member , String objName , Boolean isParent , String parentName , String parentLabel){
        String label;
        String name;
        if(isParent){
            label =  parentLabel + ': ' + member.getLabel();
            name  = parentName + '.' + member.getName();
        }
        else{
            label = member.getLabel();
            name  = member.getName();
        }
        String               fieldtype = getType(member.getType());
        List<PicklistOption> options   = new List<PicklistOption>();
        if(fieldtype == 'PICKLIST' || fieldtype == 'MULTIPICKLIST'){
            options = getOptions(member.getSObjectField());
        }
        return new FieldWrapper(label , name , fieldtype , options);
    }
    
    public class FieldWrapper {
        @AuraEnabled
        public String name;
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String fieldtype;
        @AuraEnabled
        public Boolean isWithoutQuotes;
        @AuraEnabled
        public List<PicklistOption> options;
        @AuraEnabled
        public List<PicklistOption> operators;
        
        public fieldWrapper(String label , String name , String fieldtype , List<PicklistOption> options){
            this.name = name;
            this.label = label;
            this.fieldtype = fieldtype;
            system.debug(fieldtype);
            this.isWithoutQuotes = withoutQuoteTypes.contains(fieldtype);
            this.options = options;
            this.operators = getOperators(fieldtype);
        }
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
}