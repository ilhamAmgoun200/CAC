@IsTest
private class TarifApprovalRecallActionTest {

    @IsTest
    static void acceptsAnEmptyRequestCollection() {
        Test.startTest();
        TarifApprovalRecallAction.recall(
            new List<TarifApprovalRecallAction.Request>()
        );
        Test.stopTest();

        System.assert(true);
    }

    @IsTest
    static void rejectsUnknownTarif() {
        TarifApprovalRecallAction.Request requestItem =
            new TarifApprovalRecallAction.Request();

        // A valid Salesforce ID, but not a Tarif__c ID
        requestItem.recordId = UserInfo.getUserId();
        requestItem.comments = 'Test';

        try {
            TarifApprovalRecallAction.recall(
                new List<TarifApprovalRecallAction.Request>{ requestItem }
            );
            System.assert(false, 'An exception was expected.');
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e.getMessage());
        }
    }

    @IsTest
    static void rejectsARequestWithoutAnActiveApproval() {
        Tarif__c tarif = new Tarif__c(
            Demandeur__c = UserInfo.getUserId()
        );
        insert tarif;

        TarifApprovalRecallAction.Request requestItem =
            new TarifApprovalRecallAction.Request();
        requestItem.recordId = tarif.Id;
        requestItem.comments = 'Test recall';

        try {
            TarifApprovalRecallAction.recall(
                new List<TarifApprovalRecallAction.Request>{ requestItem }
            );
            System.assert(false, 'An exception was expected.');
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e.getMessage());
        }
    }

    @IsTest
    static void recallsAnActiveApproval() {
        Product2 product = new Product2(
            Name = 'Test product',
            CAC_030_marque__c = 'Skoda',
            IsActive = true,
            CAC_019_Modele__c = 'Kamiq'
            
        );
        insert product;
    
        Tarif__c tarif = new Tarif__c(
            Demandeur__c = UserInfo.getUserId(),
            Produit__c = product.Id
        );
        insert tarif;
    
        // Re-query so the formula based on Product2 is evaluated.
        tarif = [
            SELECT Id, Demandeur__c, Produit__c
            // Add the Tarif marque formula field here if desired
            FROM Tarif__c
            WHERE Id = :tarif.Id
        ];
    
        Approval.ProcessSubmitRequest submitRequest =
            new Approval.ProcessSubmitRequest();
    
        submitRequest.setObjectId(tarif.Id);
        submitRequest.setComments('Submission from test');
        submitRequest.setProcessDefinitionNameOrId(
            'Demande_de_modification_tarifaire_v2'
        );
    
        // Keep this only if you intentionally want to bypass entry criteria.
        submitRequest.setSkipEntryCriteria(true);
    
        Approval.ProcessResult submitResult =
            Approval.process(submitRequest);
    
        System.assertEquals(
            true,
            submitResult.isSuccess(),
            'Submission failed: ' + submitResult.getErrors()
        );
    
        System.assert(
            !submitResult.getNewWorkitemIds().isEmpty(),
            'No pending approval work item was created.'
        );
    
        TarifApprovalRecallAction.Request requestItem =
            new TarifApprovalRecallAction.Request();
        requestItem.recordId = tarif.Id;
        requestItem.comments = 'Recall from unit test';
    
        Test.startTest();
        TarifApprovalRecallAction.recall(
            new List<TarifApprovalRecallAction.Request>{ requestItem }
        );
        Test.stopTest();
    
        ProcessInstance recalledInstance = [
            SELECT Status
            FROM ProcessInstance
            WHERE TargetObjectId = :tarif.Id
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
    
        System.assertEquals(
            'Removed',
            recalledInstance.Status,
            'The approval request should have been recalled.'
        );
    }
}