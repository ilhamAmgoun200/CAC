public class SimulatorPreviewer_Table_Controller {

    public Decimal prixVehicule { get; set; }
    public Decimal assuranceAutomobile { get; set; }
    public Boolean showAssurance { get; set; }
    public String title { get; set; }
    public String validityDate { get; set; }
    public String logoUrl { get; set; }
    public String conditions { get; set; }
    public List<LoaTableDTO> loaTableDTO { get; set; }

    public SimulatorPreviewer_Table_Controller() {

        Map<String, String> data = ApexPages.currentPage().getParameters();

        Id subOfferId = data.get('sousOffreId');
        
        title = data.get('title');
        validityDate = data.get('validityDate');

        showAssurance = data.get('showAssurance') == 'true';
        prixVehicule = getDecimalValue(data, 'prixVehicule', 0);
        assuranceAutomobile = getDecimalValue(data, 'assuranceAutomobile', 0);


        List<SimulateurCreditController.CreditLoaResult> calculatedBarems =
            SimulateurCreditController.calculateLoaDG(
                prixVehicule,
                JSON.serialize(SimulateurCreditController.getBaremesBySubOffer(subOfferId)),
                false
            ).lines;

        Map<Decimal, List<SimulateurCreditController.CreditLoaResult>> baremsByApport =
            new Map<Decimal, List<SimulateurCreditController.CreditLoaResult>>();

        for (SimulateurCreditController.CreditLoaResult bareme : calculatedBarems) {

            Decimal apportKey = bareme.apportPourcentage;

            if (!baremsByApport.containsKey(apportKey)) {
                baremsByApport.put(apportKey, new List<SimulateurCreditController.CreditLoaResult>());
            }

            baremsByApport.get(apportKey).add(bareme);
        }

        // System.debug('baremsByApport => ' + JSON.serializePretty(baremsByApport));

        loaTableDTO = new List<LoaTableDTO>();

        List<Decimal> apportKeys = new List<Decimal>(baremsByApport.keySet());
        apportKeys.sort();

        for (Integer i = apportKeys.size() - 1; i >= 0; i--) {
            Decimal apport = apportKeys[i];

            List<SimulateurCreditController.CreditLoaResult> sortedRows =
                sortRowsByDurationAsc(baremsByApport.get(apport));

            LoaTableDTO groupDTO = new LoaTableDTO();
            groupDTO.apport = apport;
            groupDTO.rowSpan = sortedRows.size();
            groupDTO.rows = new List<SimulateurCreditController.CreditLoaResult>();

            for (Integer j = 0; j < sortedRows.size(); j++) {
                SimulateurCreditController.CreditLoaResult row = sortedRows[j];

                row.showApport = (j == 0);

                groupDTO.rows.add(row);
            }

            loaTableDTO.add(groupDTO);
        }

        System.debug('loaTableDTO => ' + JSON.serializePretty(loaTableDTO));

        List<Sous_offre__c> subOffer = [
            SELECT Conditions__c , Offre__r.Simulateur__r.Logo__c
            FROM Sous_offre__c
            WHERE Id = :subOfferId
            LIMIT 1
        ];

        if (!subOffer.isEmpty()) {

            logoUrl = subOffer[0].Offre__r.Simulateur__r?.Logo__c;
            conditions = subOffer[0].Conditions__c ?? '';
        } 
    }

    private List<SimulateurCreditController.CreditLoaResult> sortRowsByDurationAsc(List<SimulateurCreditController.CreditLoaResult> rows) {
        List<DurationSorter> sortableRows = new List<DurationSorter>();

        for (SimulateurCreditController.CreditLoaResult row : rows) {
            sortableRows.add(new DurationSorter(row));
        }

        sortableRows.sort();

        List<SimulateurCreditController.CreditLoaResult> sortedRows =
            new List<SimulateurCreditController.CreditLoaResult>();

        for (DurationSorter sorter : sortableRows) {
            sortedRows.add(sorter.row);
        }

        return sortedRows;
    }

    private class DurationSorter implements Comparable {
        public SimulateurCreditController.CreditLoaResult row { get; set; }

        public DurationSorter(SimulateurCreditController.CreditLoaResult row) {
            this.row = row;
        }

        public Integer compareTo(Object obj) {
            DurationSorter other = (DurationSorter) obj;

            Integer thisDuration = row.durationMonths == null ? 999999 : Integer.valueOf(String.valueOf(row.durationMonths));

            Integer otherDuration = other.row.durationMonths == null ? 999999 : Integer.valueOf(String.valueOf(other.row.durationMonths));

            if (thisDuration == otherDuration) {
                return 0;
            }

            return thisDuration < otherDuration ? -1 : 1;
        }
    }

    private static Decimal getDecimalValue(Map<String, String> data, String key, Decimal defaultValue) {
        String value = data.get(key);
        return String.isBlank(value) ? defaultValue : Decimal.valueOf(value);
    }

    public class LoaTableDTO {
        public Decimal apport { get; set; }
        public Integer rowSpan { get; set; }
        public List<SimulateurCreditController.CreditLoaResult> rows { get; set; }
    }


    public class TableDTORow {
        @AuraEnabled public Decimal prixVehiculeTTC;
        @AuraEnabled public Decimal apportPourcentage;
        @AuraEnabled public Decimal firstLoyer;
        @AuraEnabled public Integer durationMonths;
        @AuraEnabled public Decimal loyerTTC;
        @AuraEnabled public Decimal assuranceDI;
        @AuraEnabled public String typeDG;
        @AuraEnabled public String version;
        @AuraEnabled public Boolean showApport;
        @AuraEnabled public String id;
    }

}