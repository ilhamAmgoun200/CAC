public class SimulatorPreviewer_Unit_Controller {

    public String screenType { get; set; }
    public String title { get; set; }
    public String validityDate { get; set; }
    public String logoUrl { get; set; }
    public Boolean showAssurance { get; set; }
    public Decimal prixVehicule { get; set; }
    public Decimal apportClient { get; set; }
    public String apportClientPercent { get; set; }
    public Integer duree { get; set; }
    public Decimal montantCredit { get; set; }
    public Decimal mensualite { get; set; }
    public Decimal mensualite2 { get; set; }
    public Decimal fraisDossier { get; set; }
    public Decimal loyerTTC { get; set; }
    public Decimal premierLoyer { get; set; }
    public Decimal assuranceDI { get; set; }
    public Decimal assuranceAutomobile { get; set; }
    public Decimal mensualiteTTC { get; set; }
    public Decimal valeurResiduelle { get; set; }
    public String modele { get; set; }
    public String version { get; set; }
    public String conditions { get; set; }

    public Boolean isFraisDossierGratuit { get; set; }

    public SimulatorPreviewer_Unit_Controller() {
        Map<String,String> data = ApexPages.currentPage().getParameters();

        Id subOfferId = data.get('sousOffreId');

        screenType = data.get('screenType');
        title = data.get('title');
        validityDate = data.get('validityDate');

        showAssurance = data.get('showAssurance') == 'true';
        modele = data.get('modele');
        version = data.get('version');
        prixVehicule = getDecimalValue(data, 'prixVehicule', 0);
        apportClient = getDecimalValue(data, 'apportClient', 0);
        apportClientPercent = data.get('apportClientPercent') ;
        duree = getIntegerValue(data, 'duree', 0);
        montantCredit = getDecimalValue(data, 'montantCredit', 0);
        mensualite = getDecimalValue(data, 'mensualite', 0);
        mensualite2 = getDecimalValue(data, 'mensualite2', 0);
        fraisDossier = getDecimalValue(data, 'fraisDossier', 0);
        loyerTTC = getDecimalValue(data, 'loyerTTC', 0);
        premierLoyer = getDecimalValue(data, 'premierLoyer', 0);
        assuranceDI = getDecimalValue(data, 'assuranceDI', 0);
        assuranceAutomobile = getDecimalValue(data, 'assuranceAutomobile', 0);
        mensualiteTTC = getDecimalValue(data, 'mensualiteTTC', 0);
        valeurResiduelle = getDecimalValue(data, 'valeurResiduelle', 0);

        isFraisDossierGratuit = fraisDossier == 0;


        List<Sous_offre__c> subOffer = [SELECT Conditions__c , Offre__r.Simulateur__r.Logo__c FROM Sous_offre__c WHERE Id = :subOfferId];

        if(! subOffer.isEmpty()){

            logoUrl = subOffer.get(0).Offre__r.Simulateur__r?.Logo__c;
            conditions = subOffer.get(0).Conditions__c ?? '';
        }

    }

    private static Decimal getDecimalValue(Map<String, String> data, String key, Decimal defaultValue) {
        String value = data.get(key);
        return String.isBlank(value) ? defaultValue : Decimal.valueOf(value);
    }

    private static Integer getIntegerValue(Map<String, String> data, String key, Integer defaultValue) {
        String value = data.get(key);
        return String.isBlank(value) ? defaultValue : Integer.valueOf(value);
    }
}