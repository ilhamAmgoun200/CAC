public class CreateCaseAction {

    public class CaseInput {
        @InvocableVariable(required=true) public String leadId;
        @InvocableVariable(required=false) public String dateRdv;
        @InvocableVariable(required=false) public String description;
        @InvocableVariable(required=false) public String salutation;
        @InvocableVariable(required=false) public String genre;
        @InvocableVariable(required=false) public String firstName;
        @InvocableVariable(required=false) public String lastName;
        @InvocableVariable(required=false) public String ville;
    }

    public class CaseOutput {
        @InvocableVariable public String caseId;
        @InvocableVariable public String caseNumber;
        @InvocableVariable public Boolean success;
        @InvocableVariable public String message;
    }

    @InvocableMethod(label='Create Case Aida' category='Case')
    public static List<CaseOutput> createCase(List<CaseInput> inputs) {

        List<CaseOutput> outputs = new List<CaseOutput>();

        // Récupérer les zonings Rabat et Casablanca
        Map<String, Id> zoningMap = new Map<String, Id>();
        for (CAC_001_Zoning__c z : [
            SELECT Id, Name
            FROM CAC_001_Zoning__c
            WHERE Name IN ('Rabat', 'Casablanca')
        ]) {
            zoningMap.put(z.Name.toLowerCase(), z.Id);
        }

        for (CaseInput i : inputs) {
            CaseOutput out = new CaseOutput();
            try {
                // Récupérer le lead pour ses infos
                Lead lead = [
                    SELECT Id, FirstName, LastName, Salutation,
                           GenderIdentity, Phone, Email,
                           CAC_021_Ville_d_immatriculation__c,
                           CAC_018_Modele_d_interet__c,
                           CAC_017_Marque_d_interet__c
                    FROM Lead
                    WHERE Id = :i.leadId
                    LIMIT 1
                ];

                Case c = new Case();

                // Champs obligatoires
                c.Type                          = 'SAV';
                c.CAC_016_Sous_Type__c          = 'Prise RDV SAV';
                c.Agent_Qualification__c = 'Intéressé';
                c.CAC_032_Disponibilite_RDV__c  = 'souhait client';
                c.Origin                        = 'Reseaux sociaux';
                c.Status                        = 'New';
                c.Priority                      = 'Medium';

                // Date RDV
                if (String.isNotBlank(i.dateRdv)) {
                    c.CAC_021_Date_RDV__c = DateTime.valueOfGmt(i.dateRdv);
                }

                // Description
                c.Description = i.description;
                c.Subject     = 'Test Drive Audi ' + 
                                lead.CAC_018_Modele_d_interet__c;

                // Infos depuis le lead
                c.CAC_004_Salutation__c = lead.Salutation;
                c.CAC_039_Sexe__c       = lead.GenderIdentity;
                c.CAC_002_Nom__c        = lead.LastName;
                c.CAC_003_Prenom__c     = lead.FirstName;
                c.SuppliedPhone         = lead.Phone;
                c.SuppliedEmail         = lead.Email;
                c.CAC_006_Marque_d_interet__c = lead.CAC_017_Marque_d_interet__c;
                c.CAC_007_Modele_d_interet__c = lead.CAC_018_Modele_d_interet__c;

                // Lien vers le lead
                c.CAC_001_Piste__c = lead.Id;

                // Région → même logique que le lead
                if (lead.CAC_021_Ville_d_immatriculation__c != null) {
                    c.CAC_008_Zoning__c = lead.CAC_021_Ville_d_immatriculation__c;
                } else {
                    c.CAC_008_Zoning__c = zoningMap.get('casablanca');
                }
                // Récupérer l'ID du commercial Amine
User amine = [
    SELECT Id 
    FROM User 
    WHERE Username = 'amine.chraibi@audi.ma.dms' 
    AND IsActive = true 
    LIMIT 1
];

// Assigner le case à Amine
c.OwnerId = amine.Id;

                insert c;
                // Assigner le lead à Amine également
Lead leadToUpdate = new Lead();
leadToUpdate.Id = lead.Id;
leadToUpdate.OwnerId = amine.Id;
leadToUpdate.Rating = 'Hot';
update leadToUpdate;
                
               
// Task liée au Lead
Task tLead = new Task();
tLead.Subject = 'Historique conversation Agent Aida';
tLead.Description = i.description;
tLead.Status = 'Completed';
tLead.Priority = 'Normal';
tLead.WhoId = lead.Id;
tLead.ActivityDate = Date.today();
tLead.OwnerId = amine.Id;
insert tLead;

// Task liée au Case
Task tCase = new Task();
tCase.Subject = 'Historique conversation Agent Aida';
tCase.Description = i.description;
tCase.Status = 'Completed';
tCase.Priority = 'Normal';
tCase.WhatId = c.Id;
tCase.ActivityDate = Date.today();
tCase.OwnerId = amine.Id;
insert tCase;


                // Re-requêter pour récupérer le CaseNumber auto-généré
               Case insertedCase = [SELECT CaseNumber FROM Case WHERE Id = :c.Id LIMIT 1];

                out.caseId     = c.Id;
                out.caseNumber = insertedCase.CaseNumber;
                out.success    = true;
                out.message = 'Votre rendez-vous test drive a bien été enregistré. ' +
             'Numéro de dossier : ' + insertedCase.CaseNumber + '. ' +
             'Un commercial Amine Chraibi vous contactera prochainement ' +
             'au ' + lead.Phone + ' pour confirmer les détails de votre test drive. ' +
             'À très bientôt chez Audi !';

            } catch (Exception e) {
                out.success = false;
                out.message = e.getMessage();
            }
            outputs.add(out);
        }
        return outputs;
    }
}