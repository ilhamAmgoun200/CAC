public class CreateLeadAction {
    public class LeadInput {
        @InvocableVariable(required=true) public String firstName;
        @InvocableVariable(required=true) public String lastName;
        @InvocableVariable(required=false) public String salutation;
        @InvocableVariable(required=true) public String phone;
        @InvocableVariable(required=false) public String email;
        @InvocableVariable(required=false) public String ville;
        @InvocableVariable(required=false) public String modeleInteret;
    }
    public class LeadOutput {
        @InvocableVariable public String leadId;
        @InvocableVariable public Boolean success;
        @InvocableVariable public String message;
    }
    @InvocableMethod(label='Create Lead Aida' category='Lead')
    public static List<LeadOutput> createLead(List<LeadInput> inputs) {
        List<LeadOutput> outputs = new List<LeadOutput>();

        RecordType rt = [
            SELECT Id FROM RecordType 
            WHERE SObjectType = 'Lead' 
            AND DeveloperName = 'CAC_Particulier' 
            LIMIT 1
        ];

        // Récupérer les zonings Rabat et Casablanca
        Map<String, Id> zoningMap = new Map<String, Id>();
        for (CAC_001_Zoning__c z : [
            SELECT Id, Name 
            FROM CAC_001_Zoning__c 
            WHERE Name IN ('Rabat', 'Casablanca')
        ]) {
            zoningMap.put(z.Name.toLowerCase(), z.Id);
        }

        for (LeadInput i : inputs) {
            LeadOutput out = new LeadOutput();
            try {
                Lead l = new Lead();
                l.RecordTypeId                          = rt.Id;
                l.FirstName                             = i.firstName;
                l.LastName                              = i.lastName;
                l.Salutation                            = i.salutation;
                
                
                String phoneFormatted = i.phone;
                   if (i.phone.startsWith('0')) {
                      phoneFormatted = '00212' + i.phone.substring(1);
                }
                l.Phone = phoneFormatted;
                
                l.Email                                 = i.email;
                l.Company                               = i.firstName + ' ' + i.lastName;
                l.LeadSource                            = 'Téléphone';
                l.CAC_013_From_the_web__c               = true;
                l.CAC_012_Formulaire_de_provenance__c   = 'Agent Aida';
                l.CAC_040_Lead_Record_Type__c           = 'Particulier';
                l.CAC_017_Marque_d_interet__c           = 'Audi';
                l.CAC_042_Statut_de_qualification_CC__c = 'À rappeler';
                l.CAC_016_Marque_actuelle__c            = 'Audi';
                l.CAC_018_Modele_d_interet__c           = i.modeleInteret;

                // Genre basé sur la salutation
                if (i.salutation == 'M.' || i.salutation == 'M') {
                    l.GenderIdentity = 'Homme';
                } else if (i.salutation == 'Mme') {
                    l.GenderIdentity = 'Femme';
                }

                // Ville → Lookup Zoning
                if (String.isNotBlank(i.ville)) {
                    String villeLower = i.ville.toLowerCase().trim();
                    if (zoningMap.containsKey(villeLower)) {
                        // Rabat ou Casablanca → on prend directement
                        l.CAC_021_Ville_d_immatriculation__c = zoningMap.get(villeLower);
                    } else {
                        // Autre ville → on met Casablanca par défaut
                        l.CAC_021_Ville_d_immatriculation__c = zoningMap.get('casablanca');
                    }
                }

                insert l;
                out.leadId  = l.Id;
                out.success = true;
                out.message = 'Lead créé avec succès';
            } catch (Exception e) {
                out.success = false;
                out.message = e.getMessage();
            }
            outputs.add(out);
        }
        return outputs;
    }
}