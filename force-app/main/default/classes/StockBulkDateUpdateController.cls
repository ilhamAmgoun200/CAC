/**
 * Contrôleur pour la mise à jour en masse de CAC_003_Stock__c
 * (champ CAC_039_Date_d_enregistrement_Incadea__c) à partir d'un fichier Excel
 * uploadé côté LWC.
 */
public with sharing class StockBulkDateUpdateController {

    public class UpdateResult {
        @AuraEnabled public String recordId;
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
    }

    /**
     * @param rows Liste de Map avec les clés 'Id' (Record Id 18 car.) et 'Date' (format YYYY-MM-DD)
     */
    @AuraEnabled
    public static List<UpdateResult> updateStockDates(List<Map<String, Object>> rows) {
        List<CAC_003_Stock__c> toUpdate = new List<CAC_003_Stock__c>();
        List<String> orderedIds = new List<String>();
        List<UpdateResult> results = new List<UpdateResult>();

        for (Map<String, Object> row : rows) {
            String recId = (String) row.get('Id');
            String dateStr = (String) row.get('Date');

            if (String.isBlank(recId)) {
                continue;
            }

            CAC_003_Stock__c s = new CAC_003_Stock__c(Id = recId);

            if (String.isNotBlank(dateStr)) {
                try {
                    s.CAC_039_Date_d_enregistrement_Incadea__c = Date.valueOf(dateStr);
                } catch (Exception e) {
                    UpdateResult ur = new UpdateResult();
                    ur.recordId = recId;
                    ur.success = false;
                    ur.message = 'Format de date invalide : ' + dateStr;
                    results.add(ur);
                    continue;
                }
            }

            toUpdate.add(s);
            orderedIds.add(recId);
        }

        if (!toUpdate.isEmpty()) {
            // Vérification des droits FLS avant l'écriture
            SObjectAccessDecision decision = Security.stripInaccessible(
                AccessType.UPDATABLE,
                toUpdate
            );
            List<Database.SaveResult> saveResults = Database.update(decision.getRecords(), false);

            for (Integer i = 0; i < saveResults.size(); i++) {
                Database.SaveResult sr = saveResults[i];
                UpdateResult ur = new UpdateResult();
                ur.recordId = orderedIds[i];
                ur.success = sr.isSuccess();

                if (!sr.isSuccess()) {
                    List<String> errs = new List<String>();
                    for (Database.Error e : sr.getErrors()) {
                        errs.add(e.getMessage());
                    }
                    ur.message = String.join(errs, '; ');
                } else {
                    ur.message = 'OK';
                }
                results.add(ur);
            }
        }

        return results;
    }
}