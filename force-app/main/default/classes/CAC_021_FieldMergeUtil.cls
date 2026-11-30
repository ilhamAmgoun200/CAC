/**
* @File Name : CAC_021_FieldMergeUtil.cls
* @Description : Take a given string with merge fields and replace with values
* @Author : Soukaina el abbasy
* @Last Modified By : Soukaina el abbasy
* @Last Modified On : March 21, 2025
* @Modification Log : March 24, 2025
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | March 21, 2025 |   | Initial Version
**/

public class CAC_021_FieldMergeUtil {

    public static final String DEFAULT_START_PATTERN = '{!';
    public static final String DEFAULT_END_PATTERN = '}';

    // Wrapper class definition with Message and record Id
    public class FieldMergeRequest {
        @InvocableVariable
        public String stringsToMerge;
        
        @InvocableVariable
        public Id recordIds;
    }

    @InvocableMethod(label='Replace Merge Fields' description='Replace merge fields in a string with values from a record')
    public static List<String> replaceMergeFieldsForFlow(List<FieldMergeRequest> requests) {
        List<String> mergedResults = new List<String>();

        if (requests.isEmpty()) {
            return mergedResults;
        }

        // get message and record Id
        for (FieldMergeRequest request : requests) {
            String stringToMerge = request.stringsToMerge;
            Id recordId = request.recordIds;

            if (stringToMerge != null && recordId != null) {
                // Call the method to replace merge fields with values for each request
                String mergedString = replaceMergeFieldsWithValues(DEFAULT_START_PATTERN, DEFAULT_END_PATTERN, stringToMerge, recordId);
                mergedResults.add(mergedString);
            }
        }

        return mergedResults;
    }

    // Method to replace merge fields with values
    public static String replaceMergeFieldsWithValues(String startPattern, String endPattern, String stringToMerge, Id recordId) {
        if (String.isBlank(stringToMerge)) {
            return stringToMerge;
        }

        String objectName = recordId.getSObjectType().getDescribe().getName();
        // Retrieve the record using the recordId
        SObject theRecord = getRecord(startPattern, endPattern, stringToMerge, objectName, recordId);

        return replaceMergeFieldsWithValues(startPattern, endPattern, stringToMerge, theRecord);
    }

    // Method to replace merge fields within the SObject record
    public static String replaceMergeFieldsWithValues(String startPattern, String endPattern, String stringToMerge, SObject theRecord) {
        if (String.isBlank(stringToMerge)) {
            return stringToMerge;
        }

        Matcher theMatcher = thePattern(startPattern, endPattern).matcher(stringToMerge);

        while (theMatcher.find()) {
            String mergeField = theMatcher.group(1).trim();
            List<String> objectsAndField = mergeField.split('\\.');
            SObject theRecordForData = theRecord;

            if (objectsAndField.size() > 1) {
                for (Integer i = 0; i < objectsAndField.size() - 1; i++) {
                    if (theRecordForData != null) {
                        theRecordForData = theRecordForData.getSObject(objectsAndField[i]);
                    }
                }
                objectsAndField = new List<String>{objectsAndField[objectsAndField.size() - 1]};
            }

            String mergeValue = '';

            if (theRecordForData != null) {
                try {
                    mergeValue = String.valueOf(theRecordForData.get(objectsAndField[0]));
                } catch (Exception ex) {
                    System.debug('### Error processing merge field "' + mergeField + '": ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
                }
            }

            mergeValue = mergeValue == null ? '' : mergeValue;

            // Replace the merge field with the merged value
            stringToMerge = stringToMerge.replace(startPattern + mergeField + endPattern, mergeValue);
        }

        return stringToMerge;
    }

    // Regular expression to match the merge field pattern
    private static Pattern thePattern(String startPattern, String endPattern) {
        String theRegex = '';
        for (String character : startPattern.split('')) {
            theRegex += character == ' ' ? '' : '\\' + character;
        }
        theRegex += '([^' + endPattern.trim().left(1) + '}]*)';
        for (String character : endPattern.split('')) {
            theRegex += character == ' ' ? '' : '\\' + character;
        }
        return Pattern.compile(theRegex);
    }

    // Retrieve the SObject record based on the object type and record Id
    public static SObject getRecord(String startPattern, String endPattern, String stringToMerge, String objectName, Id recordId) {
        Set<String> fieldsForQuery = new Set<String>();
        Matcher theMatcher = thePattern(startPattern, endPattern).matcher(stringToMerge);

        while (theMatcher.find()) {
            String mergeField = theMatcher.group(1).trim();
            if (fieldIsValid(objectName, mergeField)) {
                fieldsForQuery.add(mergeField);
            }
        }

        if (fieldsForQuery.isEmpty()) {
            return null;
        }

        String theQuery = 'SELECT ' + String.join(new List<String>(fieldsForQuery), ',') + ' FROM ' + objectName + ' WHERE Id = :recordId';
        return Database.query(theQuery);
    }

    // Validate if the field exists in the object
    public static Boolean fieldIsValid(String objectName, String mergeField) {
        return Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().containsKey(mergeField);
    }
}