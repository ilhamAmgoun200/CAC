public class SimulationPdfPreviewController {

    public Boolean isModeTable { get; set; }
    public Boolean launchedFromRecord { get; set; }
    public String sousOffreId { get; set; }
    public String baremeId { get; set; }
    public String screenType { get; set; }
    public String prixVehicule { get; set; }
    public String apportClient { get; set; }
    public String apportClientPercent { get; set; }
    public String duree { get; set; }
    public String recordId { get; set; }
    public String redirectRecordUrl { get; set; }
    public String createdSimulationId { get; set; }
    public String typeCredit { get; set; }
    public String validityDate { get; set; }
    public Boolean successMessage { get; set; }
    public Boolean errorMessage { get; set; }
    public String previewUrl { get; set; }
    Map<String, String> data = ApexPages.currentPage().getParameters();


    public SimulationPdfPreviewController() {

        isModeTable = data.get('isModeTable') == 'true';
        typeCredit = data.get('typeCredit');
        recordId = data.get('recordId');
        launchedFromRecord = String.isNotBlank(recordId) && recordId != 'undefined' && recordId != 'null';
        redirectRecordUrl = '';
        sousOffreId = data.get('sousOffreId');
        baremeId = data.get('baremeId');
        screenType = data.get('screenType');
        prixVehicule = data.get('prixVehicule') ;
        apportClient = data.get('apportClient') ;
        apportClientPercent = data.get('apportClientPercent') ;
        duree =  data.get('duree') ;

        successMessage = errorMessage = false;
        
        previewUrl = prepareQueryParams().getUrl();
    }

    @AuraEnabled
    public static SimulationValidationResult validateSimulation(String inputJson) {
        Map<String, String> values;
        try {
            values = (Map<String, String>) JSON.deserialize(inputJson, Map<String, String>.class);
        } catch (Exception e) {
            throw new AuraHandledException('Les paramètres de la simulation sont invalides.');
        }
        if (values == null) throw new AuraHandledException('Les paramètres de la simulation sont manquants.');
        Id opportunityId = requiredSimulationId(values.get('recordId'));
        Id subOfferId = requiredSimulationId(values.get('sousOffreId'));
        List<UserRecordAccess> access = [SELECT RecordId, HasEditAccess FROM UserRecordAccess
            WHERE UserId = :UserInfo.getUserId() AND RecordId = :opportunityId];
        if (access.isEmpty() || !access[0].HasEditAccess) {
            throw new AuraHandledException('Vous ne pouvez pas valider une simulation sur cette Opportunité.');
        }
        List<Opportunity> opportunities = [SELECT CAC_004_Marque__c FROM Opportunity WHERE Id = :opportunityId];
        List<Sous_offre__c> subOffers = [SELECT Type__c, Offre__r.Simulateur__r.Marque__c
            FROM Sous_offre__c WHERE Id = :subOfferId];
        if (opportunities.isEmpty() || subOffers.isEmpty()
            || opportunities[0].CAC_004_Marque__c != subOffers[0].Offre__r.Simulateur__r.Marque__c) {
            throw new AuraHandledException('La sous-offre ne correspond pas à la marque de l’Opportunité.');
        }
        Boolean tableMode = values.get('isModeTable') == 'true';
        Set<String> modes = new Set<String>{'table', 'unitStandard', 'loaDGunitaire', 'loaVR', 'Gratuit', 'deuxPaliers'};
        if (!modes.contains(values.get('screenType')) || tableMode != (values.get('screenType') == 'table')) {
            throw new AuraHandledException('Le mode de simulation est invalide.');
        }
        Id selectedBareme;
        if (!tableMode && String.isNotBlank(values.get('baremeId'))) {
            selectedBareme = requiredSimulationId(values.get('baremeId'));
            if ([SELECT COUNT() FROM Bareme__c WHERE Id = :selectedBareme AND Sous_offre__c = :subOfferId] == 0) {
                throw new AuraHandledException('Le barème ne correspond pas à la sous-offre.');
            }
        }
        String formula = 'Standard';
        try {
            Decimal price = Decimal.valueOf(values.get('prixVehicule'));
            if (price <= 0) throw new IllegalArgumentException();
            if (!tableMode) {
                Decimal apport = Decimal.valueOf(values.get('apportClient'));
                Decimal duration = Decimal.valueOf(values.get('duree'));
                if (apport < 0 || apport > price || duration <= 0 || duration != duration.setScale(0)) {
                    throw new IllegalArgumentException();
                }
                Decimal apportPercent = String.isBlank(values.get('apportClientPercent')) ? 0 : Decimal.valueOf(values.get('apportClientPercent'));
                if (apportPercent == 0) apportPercent = Math.round(apport / price * 100 / 5) * 5;
                if (apportPercent < 0 || apportPercent > 100) throw new IllegalArgumentException();
                Set<String> extraMonthTypes = new Set<String>{'Préférentiel', 'LOA VIP', 'Gratuit'};
                if (extraMonthTypes.contains(subOffers[0].Type__c)) duration++;
                formula = String.valueOf(apportPercent) + '% ' + String.valueOf(duration.setScale(0)) + ' mois';
            }
        } catch (Exception e) {
            throw new AuraHandledException('Le prix, la durée ou l’apport de la simulation est invalide.');
        }
        PageReference pdfPage = buildPdfPage(values);
        Blob pdf;
        try {
            // getContentAsPDF est un callout : le générer avant toute écriture ou savepoint.
            pdf = Test.isRunningTest() ? Blob.valueOf('PDF simulation test') : pdfPage.getContentAsPDF();
            if (pdf == null || pdf.size() == 0) throw new IllegalArgumentException();
        } catch (Exception e) {
            throw new AuraHandledException('La génération du PDF a échoué. Aucune simulation n’a été enregistrée.');
        }
        Savepoint checkpoint = Database.setSavepoint();
        try {
            Id savedSimulation = SimulateurCreditController.createSimulationWithDetails(
                opportunityId, subOfferId, selectedBareme, values.get('prixVehicule'), formula, values);
            Attachment document = new Attachment(
                ParentId = savedSimulation, Name = 'Simulation - ' + values.get('screenType') + ' - ' + Datetime.now().format() + '.pdf',
                Body = pdf, ContentType = 'application/pdf', IsPrivate = false
            );
            insert document;
            SimulationValidationResult result = new SimulationValidationResult();
            result.simulationId = savedSimulation;
            result.attachmentId = document.Id;
            result.previewUrl = pdfPage.getUrl();
            return result;
        } catch (Exception e) {
            Database.rollback(checkpoint);
            throw new AuraHandledException('La validation et l’enregistrement du PDF ont échoué : ' + e.getMessage());
        }
    }

    private static Id requiredSimulationId(String value) {
        try {
            if (String.isBlank(value)) throw new IllegalArgumentException();
            return Id.valueOf(value);
        } catch (Exception e) { throw new AuraHandledException('Un identifiant de la simulation est invalide.'); }
    }

    private static PageReference buildPdfPage(Map<String, String> values) {
        PageReference pageRef = values.get('isModeTable') == 'true' ? Page.SimulatorPreviewer_Table : Page.SimulatorPreviewer_Unit;
        for (String key : new List<String>{'screenType', 'apportClient', 'apportClientPercent', 'duree',
            'montantCredit', 'mensualite', 'mensualite2', 'fraisDossier', 'loyerTTC', 'premierLoyer',
            'assuranceDI', 'valeurResiduelle', 'modele', 'version', 'sousOffreId', 'validityDate',
            'prixVehicule', 'title', 'showAssurance', 'assuranceAutomobile', 'mensualiteTTC'}) {
            if (values.get(key) != null) pageRef.getParameters().put(key, values.get(key));
        }
        return pageRef;
    }

    public PageReference savepdf() {
        try {

            PageReference pageRef = prepareQueryParams();


            if(String.isNotBlank(recordId) && recordId != 'undefined' && recordId != 'null'){

                String formuleCredit = '';

                if(isModeTable){
                    formuleCredit = 'Standard';
                } else {

                    if(apportClientPercent == '0'){
                        apportClientPercent = String.valueOf(Decimal.valueOf(apportClient) / Decimal.valueOf(prixVehicule) * 100);
                        apportClientPercent = String.valueOf(Math.round(Decimal.valueOf(apportClientPercent) / 5) * 5);
                    }
    
                    if(typeCredit == 'Préférentiel' || typeCredit == 'LOA VIP' || typeCredit == 'Gratuit'){
                        duree = String.valueOf(Integer.valueOf(duree) + 1);
                    }
                
                    formuleCredit = apportClientPercent + '% ' + duree + ' mois' ;
                }


                createdSimulationId = SimulateurCreditController.createSimulationWithDetails(recordId, sousOffreId, baremeId, prixVehicule, formuleCredit, data);
            }


            Blob body = !Test.isRunningTest() ? pageRef.getContentAsPdf() : Blob.valueOf('dummy text');
            Attachment attachment = new Attachment();
            
            attachment.ParentId = createdSimulationId != null ? createdSimulationId : recordId;
            attachment.Name = 'Simulation - ' + screenType + ' - ' + Datetime.now().format() ;
            attachment.IsPrivate = false;
            attachment.Body = body;
            attachment.ContentType = 'application/pdf';
    
            Database.SaveResult saveResult = Database.insert(attachment);
      
            if(saveResult.isSuccess()){
                successMessage = true;
                redirectRecordUrl = launchedFromRecord ? '/' + createdSimulationId : '';
            } else {
                errorMessage = true;
            }

            
            launchedFromRecord = false;
            
        } catch (Exception e) {
            System.debug('Exception: ' + e + ' get Line Number : ' + e.getLineNumber() + ' get Stack Trace : ' + e.getStackTraceString());
            errorMessage = true;
        }

        return null;
    }

    private PageReference prepareQueryParams(){
        PageReference pa ;
        if(isModeTable) {
                pa = Page.SimulatorPreviewer_Table;
                baremeId = null;

            }else {
                pa = Page.SimulatorPreviewer_Unit;

                pa.getParameters().put('screenType', screenType);
                pa.getParameters().put('apportClient', apportClient);
                pa.getParameters().put('apportClientPercent', apportClientPercent);
                pa.getParameters().put('duree', duree);
                pa.getParameters().put('montantCredit', data.get('montantCredit'));
                pa.getParameters().put('mensualite', data.get('mensualite'));
                pa.getParameters().put('mensualite2', data.get('mensualite2'));
                pa.getParameters().put('fraisDossier', data.get('fraisDossier'));
                pa.getParameters().put('loyerTTC', data.get('loyerTTC'));
                pa.getParameters().put('premierLoyer', data.get('premierLoyer'));
                pa.getParameters().put('assuranceDI', data.get('assuranceDI'));
                pa.getParameters().put('valeurResiduelle', data.get('valeurResiduelle'));
                pa.getParameters().put('modele', data.get('modele'));
                pa.getParameters().put('version', data.get('version'));
            }
            
            pa.getParameters().put('sousOffreId', sousOffreId);
            pa.getParameters().put('validityDate', data.get('validityDate'));
            pa.getParameters().put('prixVehicule', prixVehicule);
            pa.getParameters().put('title', data.get('title'));
            pa.getParameters().put('showAssurance', data.get('showAssurance'));
            pa.getParameters().put('assuranceAutomobile', data.get('assuranceAutomobile'));
            pa.getParameters().put('mensualiteTTC', data.get('mensualiteTTC'));

            return pa;
    }


}