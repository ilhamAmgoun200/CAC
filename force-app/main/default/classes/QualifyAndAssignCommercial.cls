public class QualifyAndAssignCommercial {
    
    @InvocableMethod(label='Qualify and Assign Commercial' 
                     description='Update qualification and assign to commercial')
    public static List<Response> qualifyAndAssign(List<Request> requests) {
        
        List<Response> responses = new List<Response>();
        List<Case> casesToUpdate = new List<Case>();
        
        for(Request req : requests) {
            
            Case c = [
                SELECT Id, CAC_002_Nom__c, CAC_003_Prenom__c, 
                       CAC_007_Modele_d_interet__c, CAC_001_Piste__c
                FROM Case 
                WHERE Id = :req.caseId 
                LIMIT 1
            ];
            
            // Mettre à jour qualification
            c.Agent_Qualification__c = req.qualification;
            
            // Stocker modele sur le Case
            if(req.modele != null) {
                c.CAC_007_Modele_d_interet__c = req.modele;
            }
            
            // Stocker date RDV
            if(req.dateRDV != null) {
                c.CAC_021_Date_RDV__c = req.dateRDV;
                c.CAC_022_Statut_RDV__c = 'Confirmé';
            }
            
            // Assigner au commercial si Intéressé
            if(req.qualification == 'Intéressé') {
                List<User> commerciaux = [
                    SELECT Id, Name FROM User 
                    WHERE Profile.Name = 'CAC - Commercial' 
                    AND IsActive = true 
                    LIMIT 1
                ];
                if(!commerciaux.isEmpty()) {
                    c.OwnerId = commerciaux[0].Id;
                }
            }
            
            casesToUpdate.add(c);
            
            // Mettre à jour le Lead lié
            if(c.CAC_001_Piste__c != null) {
                Lead l = [
                    SELECT Id, CAC_018_Modele_d_interet__c,
                           CAC_002_Budget__c,
                           CAC_034_Statut_de_qualification__c
                    FROM Lead 
                    WHERE Id = :c.CAC_001_Piste__c 
                    LIMIT 1
                ];
                
                if(req.modele != null) {
                    l.CAC_018_Modele_d_interet__c = req.modele;
                }
                if(req.budget != null) {
                    l.CAC_002_Budget__c = req.budget;
                }
                
                update l;
            }
            
            Response res = new Response();
            res.confirmationMessage = 'Bonjour ' + c.CAC_003_Prenom__c + 
                ' ' + c.CAC_002_Nom__c + 
                '. Votre intérêt pour la ' + c.CAC_007_Modele_d_interet__c + 
                ' a bien été enregistré. ' +
                (req.dateRDV != null ? 
                    'Votre test drive est confirmé le ' + 
                    String.valueOf(req.dateRDV) + '. ' : '') +
                'Un conseiller commercial vous contactera prochainement.';
            
            responses.add(res);
        }
        
        update casesToUpdate;
        return responses;
    }
    
    public class Request {
        @InvocableVariable(required=true)
        public Id caseId;
        
        @InvocableVariable(required=true)
        public String qualification;
        
        @InvocableVariable(required=false)
        public String modele;
        
        @InvocableVariable(required=false)
        public String budget;
        
        @InvocableVariable(required=false)
        public DateTime dateRDV;
    }
    
    public class Response {
        @InvocableVariable
        public String confirmationMessage;
    }
}