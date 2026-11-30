public class SimulationValidationResult {
    @AuraEnabled public Id simulationId { get; set; }
    @AuraEnabled public Id attachmentId { get; set; }
    @AuraEnabled public String previewUrl { get; set; }
}