public without sharing class SimulateurCloneService {


    public class CloneSubOfferRequest {
        @InvocableVariable(required=true)
        public Id sousOffreId;
        @InvocableVariable(required=true)
        public Id offreId;
    }

    public class CloneSubOfferResult {
        @InvocableVariable
        public Id clonedSousOffreId;
    }

    @InvocableMethod(
        label='Clone Sous Offre With Baremes'
        description='Clones a Sous offre and all related Baremes.'
    )
    public static List<CloneSubOfferResult> cloneSousOffresWithBaremes(List<CloneSubOfferRequest> requests) {

        Set<Id> sourceSousOffreIds = new Set<Id>();
        for (CloneSubOfferRequest request : requests) {
            if (request.sousOffreId != null) {
                sourceSousOffreIds.add(request.sousOffreId);
            }
        }

        if (sourceSousOffreIds.isEmpty()) {
            return new List<CloneSubOfferResult>();
        }

       List<Sous_offre__c> sourceSousOffres = Database.query(
            'SELECT Id, ' + getCloneableFieldList(Sous_offre__c.SObjectType, new Set<String>()) +
            ' FROM Sous_offre__c WHERE Id IN :sourceSousOffreIds'
        );

        Map<Id, Sous_offre__c> sourceSousOffresById = new Map<Id, Sous_offre__c>(sourceSousOffres);

        List<Sous_offre__c> clonedSousOffres = new List<Sous_offre__c>();
        List<Id> sourceSousOffreIdsInInsertOrder = new List<Id>();

        for (CloneSubOfferRequest request : requests) {
            if (request.sousOffreId == null || !sourceSousOffresById.containsKey(request.sousOffreId)) {
                continue;
            }

            Sous_offre__c clonedSousOffre = sourceSousOffresById.get(request.sousOffreId).clone(false, true, false, false);
            clonedSousOffre.Offre__c = request.offreId;
            clonedSousOffres.add(clonedSousOffre);
            sourceSousOffreIdsInInsertOrder.add(request.sousOffreId);
        }

        if (clonedSousOffres.isEmpty()) {
            return new List<CloneSubOfferResult>();
        }

        insert clonedSousOffres;

        Map<Id, Id> sourceToClonedSousOffreIdMap = new Map<Id, Id>();
        for (Integer index = 0; index < sourceSousOffreIdsInInsertOrder.size(); index++) {
            sourceToClonedSousOffreIdMap.put(sourceSousOffreIdsInInsertOrder[index], clonedSousOffres[index].Id);
        }

        List<Bareme__c> sourceBaremes = Database.query(
            'SELECT Id, ' + getCloneableFieldList(Bareme__c.SObjectType, new Set<String>{ 'Sous_offre__c' }) +
            ' FROM Bareme__c WHERE Sous_offre__c IN :sourceSousOffreIds ORDER BY CreatedDate'
        );

        List<Bareme__c> clonedBaremes = new List<Bareme__c>();

        for (Bareme__c sourceBareme : sourceBaremes) {
            Bareme__c clonedBareme = sourceBareme.clone(false, true, false, false);
            clonedBareme.Sous_offre__c = sourceToClonedSousOffreIdMap.get(sourceBareme.Sous_offre__c);
            clonedBaremes.add(clonedBareme);

        }

        if (!clonedBaremes.isEmpty()) {
            insert clonedBaremes;
        }

        List<CloneSubOfferResult> results = new List<CloneSubOfferResult>();
        for (Id sourceSousOffreId : sourceSousOffreIdsInInsertOrder) {
            CloneSubOfferResult result = new CloneSubOfferResult();
            result.clonedSousOffreId = sourceToClonedSousOffreIdMap.get(sourceSousOffreId);
            results.add(result);
        }

        return results;
    }

    private static String getCloneableFieldList(Schema.SObjectType objectType, Set<String> excludedFields) {
        List<String> excludedFieldNames = new List<String>();
        excludedFieldNames.addAll(excludedFields);

        Map<String, Schema.SObjectField> fieldMap = objectType.getDescribe().fields.getMap();

        List<String> fieldNames = new List<String>();

        for (String fieldName : fieldMap.keySet()) {
            if (excludedFields.contains(fieldName)) {
                continue;
            }

            Schema.DescribeFieldResult fieldDescribe = fieldMap.get(fieldName).getDescribe();
            if (fieldDescribe.isCreateable() && ! fieldDescribe.isExternalID() && ! fieldDescribe.isAutoNumber() && ! fieldDescribe.isCalculated()) {
                fieldNames.add(fieldName);
            }
        }

        fieldNames.sort();
        String fieldList = String.join(fieldNames, ', ');

        return fieldList;
    }
}