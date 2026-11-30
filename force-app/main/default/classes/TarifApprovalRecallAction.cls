global with sharing class TarifApprovalRecallAction {
    global class Request {
        @InvocableVariable(required=true)
        public Id recordId;

        @InvocableVariable(required=true)
        public String comments;
    }

    @InvocableMethod(label='Rappeler l’approbation tarifaire')
    global static void recall(List<Request> requests) {
        Set<Id> tarifIds = new Set<Id>();
        for (Request requestItem : requests) tarifIds.add(requestItem.recordId);

        Map<Id, Tarif__c> tarifs = new Map<Id, Tarif__c>([
            SELECT Id, Demandeur__c FROM Tarif__c WHERE Id IN :tarifIds
        ]);
        Map<Id, ProcessInstanceWorkitem> workitemsByTarget = new Map<Id, ProcessInstanceWorkitem>();
        for (ProcessInstanceWorkitem workitem : [
            SELECT Id, ProcessInstance.TargetObjectId
            FROM ProcessInstanceWorkitem
            WHERE ProcessInstance.TargetObjectId IN :tarifIds
        ]) {
            workitemsByTarget.put(workitem.ProcessInstance.TargetObjectId, workitem);
        }

        for (Request requestItem : requests) {
            Tarif__c tarif = tarifs.get(requestItem.recordId);
            if (tarif == null) {
                throw new AuraHandledException('Seul le demandeur peut annuler cette demande.');
            }
            ProcessInstanceWorkitem workitem = workitemsByTarget.get(requestItem.recordId);
            if (workitem == null) {
                throw new AuraHandledException('Aucune approbation active n’a été trouvée pour cette demande.');
            }
            Approval.ProcessWorkitemRequest recallRequest = new Approval.ProcessWorkitemRequest();
            recallRequest.setAction('Removed');
            recallRequest.setComments(requestItem.comments);
            recallRequest.setWorkitemId(workitem.Id);
            Approval.process(recallRequest);
        }
    }
}