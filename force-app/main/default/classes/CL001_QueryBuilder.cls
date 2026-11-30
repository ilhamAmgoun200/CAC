/**
 * CL001_QueryBuilder calss with dynamic functions 
 * to build diferent queries for searching the right product
 * via product code/name or custom filter / logic filter
 */
public without sharing class CL001_QueryBuilder {
    
    public static Map<String,String> operators = new Map<String,String>{
            'equals' => ' = ', 
            'not equal to' => ' != ',
            'less than' => ' < ', 
            'grather than' => ' > ',
            'less or equal' => ' <= ',
            'grather or equal' => ' >= '
            };
     public static Map<String,String> stringComparators = new Map<String,String>{
                    'contains' => ' fieldName LIKE \'%value%\'', 
                    'does not contain' => ' not(fieldName LIKE \'%value%\')',
                    'starts with' => ' fieldName LIKE \'value%\''
                    };                                          
    public static String getSelectClause(String selectedObject , List<FilterWrapper> requestedFields , List<CTL001_SearchProductHelper.FieldWrapper> tableFields){
                                List<String> fields = new List<String>{'Id' , 'Name'};
                                    String query = 'SELECT ';
                                for(FilterWrapper field : requestedFields){
                                    if(!fields.contains(field.fieldName)){
                                        fields.add(field.fieldName);
                                        query += field.fieldName + ' , ';
                                    }
                                }
                                for(CTL001_SearchProductHelper.FieldWrapper field : tableFields){
                                    String fieldName = getSingleSelect(field, selectedObject).split(' , ')[0];
                                    if(!fields.contains(fieldName)){
                                        query += getSingleSelect(field, selectedObject);
                                    }
                                }
                                system.debug(' query is : '+query);
                                return query;
    }
    
    private static String getSingleSelect(CTL001_SearchProductHelper.FieldWrapper field , String selectedObject){
        String toReturn = '';
        if(field.fieldtype == 'REFERENCE' && field.name != 'Name'){
            toReturn = CTL001_SearchProductHelper.getRelationship(selectedObject , field.name)+'.Name , ';
        }
        else if(field.name != 'Name' && field.name != 'Id'){
            toReturn = field.name+' , ';
        }
        return toReturn;
    }
    
    public static String getWhereClause(List<FilterWrapper> filterList , String filterLogic){
        
        String whereClause = '';
        List<String> expressions = new List<String>();
        for(FilterWrapper filter : filterList){
            expressions.add(getExpression(filter));
        }
        if(!String.isEmpty(filterLogic)){
            filterLogic =convertedFilter(filterLogic);
            return whereClause = String.format(filterLogic, expressions);
        }
        else{
            return String.join( expressions , ' AND' );
        }
    }
    
    private static String convertedFilter(String filterLogic){
        Integer i=1;
        do{
            if(i<filterLogic.length()){
                if(filterLogic.contains(String.valueOf(i))){
                    filterLogic = filterLogic.replace(String.valueOf(i),'{'+String.valueOf(i-1)+'}');
                }
            }
            i=i+1;
        }while(i < filterLogic.length());
        System.debug('+************filterLogic****************+'+filterLogic);
        return filterLogic;
    }
    
    private static String getExpression(FilterWrapper filter){
        String expression = '';
        if(operators.keySet().contains(filter.operator) && filter.isWithoutQuotes){
            expression = ' ' + filter.fieldName + operators.get(filter.operator) + String.escapeSingleQuotes(filter.value);  
        }
        else if(operators.keySet().contains(filter.operator) && !filter.isWithoutQuotes){
            if(filter.value == '""') filter.value = '';
            expression = ' ' + filter.fieldName + operators.get(filter.operator) +'\'' + String.escapeSingleQuotes(filter.value) +'\'';  
        }
        else if(stringComparators.keySet().contains(filter.operator)){
            expression = stringComparators.get(filter.operator).replace('fieldName',filter.fieldName);
            expression = expression.replace('value',String.escapeSingleQuotes(filter.value));
        }
        return expression;
    }
    public class FilterWrapper {
        @AuraEnabled
        public String field;
        @AuraEnabled
        public String fieldName;
        @AuraEnabled
        public String operator;
        @AuraEnabled
        public Boolean isWithoutQuotes;
        @AuraEnabled
        public String value;
        
        public FilterWrapper(String field , String fieldName , String operator , String value){
            this.field = field;
            this.fieldName = fieldName;
            this.operator = operator;
            this.value = value;
        }
        
        public FilterWrapper(String field , String fieldName , String operator , String value , Boolean isWithoutQuotes){
            this.field = field;
            this.fieldName = fieldName;
            this.operator = operator;
            this.value = value;
            this.isWithoutQuotes = isWithoutQuotes;
        }
    }
}