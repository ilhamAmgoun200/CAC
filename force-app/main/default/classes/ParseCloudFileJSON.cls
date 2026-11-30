public class ParseCloudFileJSON {
    
    // Méthode Invocable pour être utilisée dans un Flow
    @InvocableMethod(label='Parse CloudFiles JSON' description='Parse JSON from CloudFiles Query Document')
    public static List<Output> parseJSON(List<Input> inputs) {
        List<Output> results = new List<Output>();
        
        for (Input inItem : inputs) {
            Output outItem = new Output();
            try {
                // Désérialiser le texte JSON en Map
                Map<String, Object> data = (Map<String, Object>) JSON.deserializeUntyped(inItem.jsonText);
                String dobText = (String) data.get('DateOfBirth') != null ? ((String) data.get('DateOfBirth')).replace('.', '/') : null; // texte
                Date dobDate;
                
                if(dobText != null) {
                    // 1️⃣ Séparer jour, mois, année
                    List<String> parts = dobText.split('/');
                    
                    if(parts.size() == 3) {
                        Integer day = Integer.valueOf(parts[0]);
                        Integer month = Integer.valueOf(parts[1]);
                        Integer year = Integer.valueOf(parts[2]);
                        
                        // 2️⃣ Créer la date Salesforce
                        dobDate = Date.newInstance(year, month, day);
                    }
                }
                // Extraire les champs
                outItem.LastName = (String) data.get('LastName');
                outItem.FirstName = (String) data.get('FirstName');
                outItem.DateOfBirth = dobDate;
                outItem.DocumentNumber = (String) data.get('DocumentNumber');
                outItem.Ville = (String) data.get('BirthPlace');
                outItem.VilleImmat = (String) data.get('City');
                outItem.Address = (String) data.get('Address');
                
            } catch (Exception e) {
                // En cas d'erreur de parsing, stocker un message
                outItem.Firstname = 'Error parsing JSON';
                outItem.DateOfBirth = null;
                outItem.DocumentNumber = 'Error parsing JSON';
            }
            results.add(outItem);
        }
        return results;
    }
    
    // Classe Input pour le Flow
    public class Input {
        @InvocableVariable(label='JSON Text from CloudFiles')
        public String jsonText;
    }
    
    // Classe Output pour le Flow
    public class Output {
        @InvocableVariable(label='LastName')
        public String LastName;
        @InvocableVariable(label='FirstName')
        public String FirstName;
        @InvocableVariable(label='Date of Birth')
        public Date DateOfBirth;
        @InvocableVariable(label='ville of Birth')
        public String Ville;
        @InvocableVariable(label='Document Number')
        public String DocumentNumber;
        @InvocableVariable(label='Address')
        public String Address;
        @InvocableVariable(label='Ville')
        public String VilleImmat;
    }
}