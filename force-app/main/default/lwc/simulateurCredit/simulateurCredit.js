import { LightningElement, track , api , wire } from 'lwc';

import { CurrentPageReference } from 'lightning/navigation';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import calculateLoaDG from '@salesforce/apex/SimulateurCreditController.calculateLoaDG';
import calculateLoaVR from '@salesforce/apex/SimulateurCreditController.calculateLoaVR';
import calculateClassicCredit from '@salesforce/apex/SimulateurCreditController.calculateClassicCredit';
import calculate2Paliers from '@salesforce/apex/SimulateurCreditController.calculate2Paliers';
import getAvailableSimulators from '@salesforce/apex/SimulateurCreditController.getAvailableSimulators';
import getOffersBySimulatorId from '@salesforce/apex/SimulateurCreditController.getOffersBySimulatorId';
import getOffersBySimulator from '@salesforce/apex/SimulateurCreditController.getOffersBySimulator';
import getBaremesBySubOffer from '@salesforce/apex/SimulateurCreditController.getBaremesBySubOffer';
import getOpportunityDetailsById from '@salesforce/apex/SimulateurCreditController.getOpportunityDetailsById';
import validateSimulation from '@salesforce/apex/SimulationPdfPreviewController.validateSimulation';
import saveStandaloneExport from '@salesforce/apex/SimulateurCreditController.saveStandaloneExport';
import calculatePrimeTotale from '@salesforce/apex/ProductPackController.calculatePrimeTotale';
import getAssuranceModeles from '@salesforce/apex/ProductPackController.getAssuranceModeles';

import { loadStyle } from 'lightning/platformResourceLoader';
import SimulatorCssRessource from '@salesforce/resourceUrl/SimulatorCssRessource';

// static resources
import CAC_LOGO from '@salesforce/resourceUrl/cacLogo';
import DECOR_LEFT from '@salesforce/resourceUrl/decorLeft';
import DECOR_RIGHT from '@salesforce/resourceUrl/decorRight';

export default class SimulateurCredit extends LightningElement {
    matchingInfo = {
    primaryField: { fieldPath: "Name" },
    additionalFields: [{ fieldPath: "ProductCode" }],
    };
  displayInfo = {
    additionalFields: ["ProductCode"],
  };

    cacLogo = CAC_LOGO;
    contextType
    brandLogoUrl = '';
    pdfPreviewUrl = '';
    decorLeft = DECOR_LEFT;
    decorRight = DECOR_RIGHT;
    displayedTitle;
    fraisDossierGratuit = false;
    isDureeOutOfRange = false;
    isApportOutOfRange = false;
    durationAlertMessage = '';
    apportAlertMessage = '';
    simulatorPrincipalTitle = '';
    displayedMode = '';
    matchedBaremeId = '';
    selectedProductId = '';
    usage = '';
    motorisation = '';
    puissanceFiscale;

    screen = 'home';
    previousScreen = 'home';

    offers = [];
    selectedOfferIndex;
    subOffers = [];
    selectedSubOffer = {};
    get prixVehiculeCellClass() {
        return this.selectedSubOffer.prixVehiculeDisabled ? 'cell-right' : 'cell-right editable-cell';
    }

    get dureeCellClass() {
        return this.selectedSubOffer.dureeDisabled || this.isDureeOutOfRange ? 'cell-right' : 'cell-right editable-cell';
    }

    get apportCellClass() {
        return this.isApportOutOfRange ? 'cell-right' : 'cell-right editable-cell';
    }

    get prixVehiculeFinanceCellClass() {
        return this.selectedSubOffer.prixVehiculeDisabled ? 'value-cell full-value' : 'value-cell full-value editable-cell';
    }

    get dureeFinanceCellClass() {
        return this.selectedSubOffer.dureeDisabled ? 'value-cell top-value' : 'value-cell top-value editable-cell';
    }

    get dureeOptions() {
        return this.durees.map(option => ({ ...option, selected: String(option.value) === String(this.duree) }));
    }

    get apportOptions() {
        return this.niveauxApport.map(option => ({ ...option, selected: String(option.value) === String(this.apportClientPercent) }));
    }

    get versionOptions() {
        return this.versions.map(option => ({ ...option, selected: String(option.value) === String(this.version) }));
    }

    get packOptions() {
        return this.packs.map(option => ({ ...option, selected: String(option.value) === String(this.pack) }));
    }
    baremes = [];
    tempBaremes = [];
    packs = [];
    tempPacks = [];
    assuranceAutoMap = {};

    mapGratuit = {}

    @track versions = [];
    niveauxApport = [];
    durees = [];
    durationsPerApport = {};
    pack = '';
    modele = '';

    @track prixVehicule = 0;
    @track apportClient = 0;
    @track fraisDossier = 0;
    @track apportClientPercent = 0;
    @track loyerTTC = 0;
    @track duree = 0;
    @track version = '';
    premierLoyer = 0;
    assuranceDI = 0;
    mensualiteTTC = 0
    assuranceAutomobile = 0;
    crm = 1;

    // @api recordId;
    renderedCallback = false

    @track loaMatrixLines = [];     
    @track loaGrouped = [];          // <— Lignes LOA regroupées
    montantCredit = 0;
    mensualite = 0;
    mensualite2 = 0;
    valeurResiduelle = 0;

    subOfferOpened = false;
    showSpinner = true;
    isLoaVR = false;
    isVehiculePriceOnBareme = false;
    deuxPaliers = false;

    // =============================
    //  GETTERS ÉCRANS
    // =============================

    _recordId;

    @api set recordId(value) {
        if (value === this._recordId) return;
        this._recordId = value;
        if (value) this.loadOpportunitySimulator(value);
    }

    get recordId() {
        return this._recordId;
    }

    availableSimulators = [];
    selectedBrand = '';
    selectedSimulatorId = '';
    simulatorRequest = 0;
    catalogLoaded = false;
    catalogLoading = false;
    catalogError = '';

    get isStandalone() {
        return !this.recordId && this.contextType !== 'standard__quickAction';
    }

    get showSimulatorSelection() {
        return this.isStandalone && this.isHome && !this.selectedSimulatorId;
    }

    get showHeaderActions() {
        return !this.isHome || (this.isStandalone && Boolean(this.selectedSimulatorId));
    }

    get showSimulatorPicker() {
        return this.showSimulatorSelection && Boolean(this.selectedBrand);
    }

    get showSimulatorContent() {
        return !this.isStandalone || Boolean(this.selectedSimulatorId);
    }

    get showHomeOffers() {
        return this.isHome && this.showSimulatorContent;
    }

    get simulatorSelectionClass() {
        return this.selectedBrand
            ? 'simulator-selection'
            : 'simulator-selection simulator-selection-initial';
    }

    get brandOptions() {
        return [...new Set(this.availableSimulators.map(item => item.Marque__c))]
            .sort((a, b) => a.localeCompare(b))
            .map(value => ({ label: value, value }));
    }

    get simulatorOptions() {
        return this.availableSimulators.filter(item => item.Marque__c === this.selectedBrand)
            .map(item => ({ label: item.Titre__c ? `${item.Titre__c} (${item.Name})` : item.Name, value: item.Id }));
    }

    get simulatorSelectionDisabled() {
        return !this.selectedBrand || this.showSpinner;
    }

    get standaloneMessage() {
        if (this.showSpinner) return '';
        if (this.catalogError) return this.catalogError;
        if (!this.availableSimulators.length) return 'Aucun simulateur disponible pour les marques qui vous sont affectées.';
        if (!this.selectedBrand) return 'Sélectionnez une marque';
        if (!this.selectedSimulatorId) return 'Sélectionnez un simulateur.';
        if (!this.offers.length) return 'Aucune offre active et valide pour ce simulateur.';
        return '';
    }

    resetSimulator() {
        this.assuranceMarque = '';
        this.assuranceModeles = [];
        this.assuranceModelesLoaded = false;
        this.offers = [];
        this.subOffers = [];
        this.selectedOfferIndex = undefined;
        this.selectedSubOffer = {};
        this.baremes = [];
        this.tempBaremes = [];
        this.loaMatrixLines = [];
        this.loaGrouped = [];
        this.packs = [];
        this.assuranceAutoMap = {};
        this.pack = '';
        this.versions = [];
        this.version = '';
        this.mapGratuit = {};
        this.niveauxApport = [];
        this.durees = [];
        this.durationsPerApport = {};
        this.modele = '';
        this.matchedBaremeId = '';
        this.selectedProductId = '';
        this.pdfPreviewUrl = '';
        this.brandLogoUrl = '';
        this.displayedMode = '';
        this.displayedTitle = this.simulatorPrincipalTitle = 'SIMULATEUR CRÉDIT';
        this.screen = this.previousScreen = 'home';
        this.subOfferOpened = this.isLoaVR = this.deuxPaliers = this.isVehiculePriceOnBareme = false;
        this.isDureeOutOfRange = this.isApportOutOfRange = this.fraisDossierGratuit = false;
        this.prixVehicule = this.apportClient = this.apportClientPercent = this.duree = 0;
        this.fraisDossier = this.loyerTTC = this.premierLoyer = this.assuranceDI = 0;
        this.mensualiteTTC = this.assuranceAutomobile = this.montantCredit = 0;
        this.mensualite = this.mensualite2 = this.valeurResiduelle = 0;
    }

    applySimulator(result) {
        this.assuranceMarque = result.simulatorProperties?.marque || '';
        this.offers = result.offresResult ?? [];
        this.displayedTitle = this.simulatorPrincipalTitle =
            (result.simulatorProperties?.titre || 'Simulateur Crédit').toUpperCase();
        this.brandLogoUrl = result.simulatorProperties?.logoUrl || '';
    }

    async loadOpportunitySimulator(recordId) {
        const request = ++this.simulatorRequest;
        this.showSpinner = true;
        this.resetSimulator();
        try {
            const opportunities = await getOpportunityDetailsById({ oppId: recordId });
            if (request !== this.simulatorRequest) return;
            if (!opportunities?.length) throw new Error('Opportunité introuvable.');
            const opportunity = opportunities[0];
            const result = await getOffersBySimulator({ marque: opportunity.CAC_004_Marque__c });
            if (request !== this.simulatorRequest) return;
            if (!result) throw new Error('Aucun simulateur trouvé pour la marque de cette opportunité.');
            this.applySimulator(result);
            this.prixVehicule = opportunity.Prix_de_vehicules_TTC__c ?? 0;
            this.modele = opportunity.Modele__c;
        } catch (error) {
            if (request === this.simulatorRequest) {
                this.showToast('Alerte', error.body?.message ?? error.message, 'warning');
            }
        } finally {
            if (request === this.simulatorRequest) this.showSpinner = false;
        }
    }

    async loadSimulatorCatalog() {
        if (!this.isStandalone || this.catalogLoaded || this.catalogLoading) return;
        this.catalogLoading = true;
        this.catalogError = '';
        this.showSpinner = true;
        this.displayedTitle = this.simulatorPrincipalTitle = 'SIMULATEUR CRÉDIT';
        try {
            const simulators = await getAvailableSimulators();
            if (!this.isStandalone) return;
            this.availableSimulators = simulators ?? [];
            this.catalogLoaded = true;
        } catch (error) {
            if (this.isStandalone) {
                this.catalogError = 'Impossible de charger les simulateurs. Rechargez la page pour réessayer.';
                this.showToast('Alerte', error.body?.message ?? error.message, 'warning');
            }
        } finally {
            this.catalogLoading = false;
            if (this.isStandalone) this.showSpinner = false;
        }
    }

    async handleBrandChange(event) {
        if (!this.isStandalone) return;
        ++this.simulatorRequest;
        this.selectedBrand = event.detail.value;
        this.selectedSimulatorId = '';
        this.resetSimulator();
        this.showSpinner = false;
        if (this.simulatorOptions.length === 1) {
            await this.selectSimulator(this.simulatorOptions[0].value);
        }
    }

    async handleSimulatorChange(event) {
        await this.selectSimulator(event.detail.value);
    }

    async selectSimulator(simulatorId) {
        if (!this.isStandalone) return;
        const request = ++this.simulatorRequest;
        this.selectedSimulatorId = simulatorId;
        this.resetSimulator();
        if (!this.simulatorOptions.some(option => option.value === simulatorId)) {
            this.selectedSimulatorId = '';
            this.showSpinner = false;
            return;
        }
        this.showSpinner = true;
        try {
            const result = await getOffersBySimulatorId({ simulatorId });
            if (request !== this.simulatorRequest || !this.isStandalone) return;
            if (!result) throw new Error('Ce simulateur n’est plus disponible.');
            this.applySimulator(result);
        } catch (error) {
            if (request === this.simulatorRequest && this.isStandalone) {
                this.selectedSimulatorId = '';
                this.showToast('Alerte', error.body?.message ?? error.message, 'warning');
            }
        } finally {
            if (request === this.simulatorRequest) this.showSpinner = false;
        }
    }

    get today() {
        return new Date().toLocaleDateString('fr-FR');
    }

    get showPiecesaFournir() { return this.screen === 'pieces'; }
    get isHome() { return this.screen === 'home'; }
    get showSubOffersSection() { return this.screen === 'subOffer'; }
    get isModeTable() { return this.screen === 'table'; }
    get showAssuranceDi() {
        const title = (this.selectedSubOffer?.Name || '').toUpperCase();
        return !this.isModeTable && !this.is2Paliers && !title.includes('LOUEURS');
    }
    get isloaDGunitaire() { return this.screen === 'loaDGunitaire'; }
    get isloaVRUnitaire() { return this.screen === 'loaVR'; }
    get isStandardUnitView() { return this.screen === 'unitStandard'; }
    get isGratuit() { return this.screen === 'Gratuit'; }
    get is2Paliers() { return this.screen === 'deuxPaliers'; }
    get showPdfPreview() { return this.screen === 'pdfPreview'; }
    get exportActionLabel() { return this.recordId ? 'Valider la simulation' : 'Exporter PDF'; }

    get showExportButton() { return this.screen != 'home' &&  this.screen != 'subOffer' && this.screen != 'pdfPreview' && this.screen != 'pieces' }
    get showConditions() { return this.subOfferOpened  && ! this.showPdfPreview }
    get showPackSection() { return false } //! (this.showPdfPreview || this.isHome || this.showSubOffersSection || this.showPiecesaFournir) }
    get showAssurance() { return Boolean(this.modele && this.selectedSubOffer.showAssuranceSection && !this.is2Paliers); }

    get offerValidityDate() {
        const selected = !this.isModeTable && this.matchedBaremeId
            ? this.baremes.filter(bareme => bareme.id === this.matchedBaremeId)
            : this.baremes;
        const dates = (selected || []).map(bareme => bareme.offerValidUntil).filter(Boolean).sort();
        if (!dates.length) return '';
        const [year, month, day] = dates[0].split('-');
        return `${day}/${month}/${year}`;
    }

    get subOfferEndDate() {
        return this.offerValidityDate;
    }

    get subOfferConditions() {
        return this.selectedSubOffer?.conditions || '';
    }

    @wire(CurrentPageReference)
    setPageReference(pageRef) {
        if (!pageRef) return;
        this.contextType = pageRef.type;
        if (this.isStandalone) this.loadSimulatorCatalog();
    }

    connectedCallback() {
        loadStyle(this, SimulatorCssRessource).catch(error => {
            console.error('Error loading custom CSS:', error);
        });
        // Le contexte de navigation distingue l’onglet de l’action Opportunité,
        // dont le recordId peut être fourni après connectedCallback.
        if (this.contextType && this.isStandalone) this.loadSimulatorCatalog();
    }

    toggleSpinner(toggleSpinner = true){

        if(toggleSpinner) {
            this.showSpinner = !this.showSpinner;
        }
    }

    showToast(title, message, variant = 'info') {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }

    pendingCalculation = Promise.resolve();

    setChangedValues(event) {
        // Copier la saisie avant la fin de l’événement et sérialiser les calculs.
        const fieldName = event.currentTarget.dataset.fieldname;
        const value = event.currentTarget.value;
        this.pendingCalculation = this.pendingCalculation.then(() =>
            this.applyChangedValue(fieldName, value));
        return this.pendingCalculation;
    }

    async applyChangedValue(fieldName, value) {

        if(this[fieldName] == Number(value)) 
            return

        this[fieldName] = Number(value);


        if(this.isStandardUnitView) await this.simulateCreditClassique(false);
        
        if(this.isloaVRUnitaire) await this.simulateLoaVR(fieldName , false);
        
        
        if(fieldName == 'prixVehicule'){

            if(this.isloaDGunitaire) await this.simulateLoadDG(false);
            if(this.is2Paliers) await this.simulate2Paliers();
            if(this.isModeTable) await this.simulateLoaTable(false);
            
        }
        
        await this.calculateAssuranceAuto();

    }

    // setCRMField(event){
    //     this.crm = Number(event.currentTarget.value);

    //     this.calculateAssuranceAuto();
    // }

    clearDurationAlert() {
        this.isDureeOutOfRange = false;
    }

    clearApportAlert() {
        this.isApportOutOfRange = false;
    }

    // =============================
    //  SIMULATION CRÉDIT CLASSIQUE
    // =============================
    async simulateCreditClassique(toggleSpinner = true) {
        try {

            const matchingRange = await this.checkLimits('duree' , 'dureeMin' , 'dureeMax' , 'minDuree' , 'maxDuree');

            console.log('matching Range' , matchingRange);

            if(! this.isDureeOutOfRange){

                const payload = {
                    prixTTC: this.prixVehicule,
                    apportClient: this.apportClient,
                    mois: this.duree,
                    tauxAnnuelHT: matchingRange.taux ? matchingRange.taux / 100 : 0,
                    tauxDI : matchingRange.tauxDI ? matchingRange.tauxDI : null,
                    tva: matchingRange.tva ? matchingRange.tva / 100 : 0.10,
                };

                console.log('payload' , payload);
    
                this.toggleSpinner(toggleSpinner);
    
                const result = await calculateClassicCredit({
                    inputJson: JSON.stringify(payload)
                });
    
                this.toggleSpinner(toggleSpinner);
    
                console.log('results ' , result);

                this.assuranceDI = result.assuranceDI;
                this.montantCredit = result.montantCredit;
                this.mensualite = result.mensualite;
                
                // this.calculateMensualiteTTC()
            }


        } catch (err) {
            console.error('Erreur simulation', err);
            this.toggleSpinner();
        }
    }

    async simulate2Paliers(){
            try {

            this.toggleSpinner();

             const result = await calculate2Paliers({
                prixTTC: this.prixVehicule,
                baremesJson: JSON.stringify(this.baremes)
            });

            this.tempBaremes = result;

            this.toggleSpinner();
            
            console.log('resuls from 2 paliers ' , result);

            const apportsMap = await this.buildLoaMap()

            console.log('apports Map ' , apportsMap);

            this.niveauxApport = Object.keys(apportsMap).map(key => ({ label: `${key} %`, value: key }));

            this.durationsPerApport = Object.fromEntries(
            Object.entries(apportsMap).map(([key, list]) => [
            key,
            [...new Set(list.map(item => item.durationMonths))].sort((a, b) => a - b) 
        ]));
        
        this.apportClientPercent = this.niveauxApport[0].value;
    
        this.setValuesForApportPicklistChange();
        
        this.duree = this.durees[0].value;

        this.find2PaliersMensualites();

        } catch (err) {
            console.error('Erreur simulation', err);
            this.toggleSpinner();
        }
    }

    async simulateLoaVR(changedFieldName, toggleSpinner = true) {
        const price = Number(this.prixVehicule) || 0;
        const ranges = this.baremes.map(bareme => ({
            ...bareme,
            apportMinMontant: price * Number(bareme.apportMin ?? 0) / 100,
            apportMaxMontant: price * Number(bareme.apportMax ?? 0) / 100
        }));
        this.isApportOutOfRange = false;
        this.isDureeOutOfRange = false;
        this.apportAlertMessage = '';
        this.durationAlertMessage = '';
        this.matchedBaremeId = null;
        this.premierLoyer = this.loyerTTC = this.assuranceDI = 0;
        if (price <= 0 || ranges.length === 0) return;

        const durationRanges = ranges.filter(bareme =>
            this.duree >= bareme.dureeMin && this.duree <= bareme.dureeMax);
        if (durationRanges.length === 0) {
            this.isDureeOutOfRange = true;
            const min = Math.min(...ranges.map(bareme => Number(bareme.dureeMin)));
            const max = Math.max(...ranges.map(bareme => Number(bareme.dureeMax)));
            this.durationAlertMessage = this.duree < min
                ? `Durée minimale : ${min} mois`
                : this.duree > max
                    ? `Durée maximale : ${max} mois`
                    : `Durées autorisées : ${ranges.map(bareme => `${bareme.dureeMin}–${bareme.dureeMax}`).join(', ')} mois`;
            return;
        }
        const matchingRange = durationRanges.find(bareme =>
            this.apportClient >= bareme.apportMinMontant &&
            this.apportClient <= bareme.apportMaxMontant);
        if (!matchingRange) {
            this.isApportOutOfRange = true;
            const min = Math.min(...durationRanges.map(bareme => bareme.apportMinMontant));
            const max = Math.max(...durationRanges.map(bareme => bareme.apportMaxMontant));
            this.apportAlertMessage = this.apportClient < min
                ? `Apport minimum : ${min} MAD`
                : this.apportClient > max
                    ? `Apport maximum : ${max} MAD`
                    : 'Apport hors des plages autorisées par les barèmes.';
            return;
        }
        matchingRange.apportMontant = this.apportClient;
        matchingRange.duree = this.duree;
        if (toggleSpinner) this.showSpinner = true;
        try {
            const result = await calculateLoaVR({
                prixTTC: price,
                baremesJson: JSON.stringify([matchingRange])
            });
            this.premierLoyer = result.lines[0].firstLoyer;
            this.loyerTTC = result.lines[0].loyerTTC;
            this.assuranceDI = result.lines[0].assuranceDI;
            this.matchedBaremeId = matchingRange.id;
        } catch (err) {
            console.error('Erreur simulation', err);
            this.showToast('Erreur de simulation', 'Le calcul LOA VR a échoué. Veuillez réessayer.', 'error');
        } finally {
            if (toggleSpinner) this.showSpinner = false;
        }
    }

    // =============================
    //  SIMULATION LOA
    // =============================

    async calculateMatrix(toggleSpinner = true){
        try{
            this.toggleSpinner(toggleSpinner);
             const result = await calculateLoaDG({
                prixTTC: this.prixVehicule,
                baremesJson: JSON.stringify(this.baremes),
                isVehiculePriceOnBareme: this.isVehiculePriceOnBareme
            });

            console.log('resuls from matrix ' , result);

            this.toggleSpinner(toggleSpinner);

            this.tempBaremes = result.lines;

        }catch(err){
            console.error('Erreur simulation', err);
            this.toggleSpinner();
        }
    }

    async buildLoaMap(){
        const map = {};

            this.tempBaremes.forEach(bareme => {
            if (!map[bareme.apportPourcentage]) {
                map[bareme.apportPourcentage] = [];
            }

            map[bareme.apportPourcentage].push(bareme);
        });
        return map;
    }

    async simulateLoaTable(toggleSpinner = true){

        try {

            await this.calculateMatrix(toggleSpinner);

            const map = await this.buildLoaMap();

            console.log('map' , JSON.stringify(map)) ;

        // Construire tableau final dans l’ordre décroissant

            this.loaGrouped = Object.keys(map)
    .sort((a, b) => b - a)
    .map(apport => {
        const sortedRows = map[apport].sort((a, b) => a.durationMonths - b.durationMonths);

        return {
            apport: Number(apport),
            rowSpan: sortedRows.length,
            rows: sortedRows.map((row, index) => ({
                ...row,
                showApport: index === 0
            }))
        };
    });
            
            console.log('LOA Grouped' , this.loaGrouped);
            

        } catch (err) {
            console.error('Erreur simulation LOA', err);
            this.toggleSpinner();
        }
    }
    
    async simulateCreditGratuit(toggleSpinner = true){
        await this.calculateMatrix(toggleSpinner);

        this.tempBaremes.forEach(bareme => {

            if (!this.mapGratuit[bareme.version]) {
                this.mapGratuit[bareme.version] = {};
            }

            if (!this.mapGratuit[bareme.version][bareme.apportPourcentage]) {
                this.mapGratuit[bareme.version][bareme.apportPourcentage] = new Set();
            }

            this.mapGratuit[bareme.version][bareme.apportPourcentage].add(bareme.durationMonths);
        });

        // Optional: convert Sets to sorted arrays
        Object.keys(this.mapGratuit).forEach(version => {
            Object.keys(this.mapGratuit[version]).forEach(apport => {
                this.mapGratuit[version][apport] = [...this.mapGratuit[version][apport]].sort((a, b) => a - b);
            });
        });

       console.log('gratuit map ' , this.mapGratuit);

        this.versions = Object.keys(this.mapGratuit).map(value => ({ label: value, value: value }));
        this.version = this.versions[0].value;

        this.setNiveauxApportsAndDurationsForGratuitType();

        this.findLoyerTTC();

    }

    async simulateLoadDG(toggleSpinner = true){

        await this.calculateMatrix(toggleSpinner);
        const apportsMap = await this.buildLoaMap()

        console.log('apports Map ' , apportsMap);

        this.niveauxApport = Object.keys(apportsMap).map(key => ({ label: `${key} %`, value: key }));

        this.durationsPerApport = Object.fromEntries(
            Object.entries(apportsMap).map(([key, list]) => [
            key,
            [...new Set(list.map(item => item.durationMonths))].sort((a, b) => a - b)
        ])
);
        console.log('niveaux apport ' , this.niveauxApport);
        
        this.apportClientPercent = this.niveauxApport[0].value;

        console.log('apportClientPercent' , this.apportClientPercent);
    
        this.setValuesForApportPicklistChange();
        
        this.duree = this.durees[0].value;

        console.log('duree' , this.duree);
        
        this.findLoyerTTC();
               
    }

    // =============================
    //  NAVIGATION
    // =============================
    openOffer(event) {
        this.selectedOfferIndex = event.currentTarget.dataset.index;

        this.subOffers = this.offers[this.selectedOfferIndex].sousOffres;

        this.displayedTitle = this.offers[this.selectedOfferIndex].offre.Name.toUpperCase();
        
        console.log('subOffers', this.subOffers);
        
        this.screen = 'subOffer';
    }
    
   async openSubOffer(event) {
       
        this.displayedMode = event.currentTarget.dataset.mode;
       const subOfferIndex = event.currentTarget.dataset.index;
       
       this.selectedSubOffer = this.subOffers[subOfferIndex];
        console.log('selectedSubOffer', this.selectedSubOffer);


        this.toggleSpinner();
        this.baremes =  await getBaremesBySubOffer({
                sousOffreId: this.selectedSubOffer.id
            });
        this.toggleSpinner();

        if(this.baremes.length == 0){
            this.showToast('Barème(s) introuvable(s) !', 'Aucun barème trouvé pour cette sous-offre, merci d\'assurer une correcte configuration ( Date validité & Activation & Remplissage des champs nécessaires )', 'info');
            return
        }

        this.subOfferOpened = true

        this.displayedTitle = this.subOffers[subOfferIndex].Name.toUpperCase();

        // Set default values
        if (!this.recordId) {
            this.prixVehicule = this.selectedSubOffer.prixVehiculeTTC;
            this.modele = this.selectedSubOffer.modele || '';
        }

        this.duree = this.selectedSubOffer.minDuree;
        this.apportClient = this.selectedSubOffer.maxApportMontant / 2 ; // We set the apport to half of the max apport as default value
        this.montantCredit = this.prixVehicule - this.apportClient;
        this.fraisDossierGratuit = this.selectedSubOffer.fraisDossierTTC == 0;
        this.fraisDossier = this.selectedSubOffer.fraisDossierTTC;


        if(this.selectedSubOffer.typeCredit == 'LOA VR'){
            this.isLoaVR = true;
        } else if(this.selectedSubOffer.typeCredit == 'Gratuit'){
            this.isVehiculePriceOnBareme = true
        } else if(this.selectedSubOffer.typeCredit == '2 Paliers'){
            this.deuxPaliers = true
        }

        console.log('barèmes ' , this.baremes);

        console.log('displayedMode' , this.displayedMode);
        
        if(this.displayedMode == 'Tableau') {
            this.screen = 'table';
            await this.simulateLoaTable();
        } else if(this.displayedMode == 'Unitaire' || this.displayedMode == 'Taux' || this.displayedMode == 'FDD') {
            this.screen = 'loaDGunitaire';
            await this.simulateLoadDG();
        } else if(this.displayedMode == 'Gratuit') {
            this.screen = 'Gratuit'
            await this.simulateCreditGratuit();
        } else {
            if(this.isLoaVR){
                await this.simulateLoaVR()
                this.screen = 'loaVR';

            } else if(this.deuxPaliers){
                await this.simulate2Paliers();
                this.screen = 'deuxPaliers';
            } else {
                this.screen = 'unitStandard';
                await this.simulateCreditClassique();
            }
        }
        await this.calculateAssuranceAuto()
        this.previousScreen = 'subOffer';
    }

    async checkLimits(changedFieldName , minValueFieldName , maxValueFieldName , subOfferMinValue , subOfferMaxValue){ 
        const matchingRange = this.baremes.find(item => this[changedFieldName] >= item[minValueFieldName] && this[changedFieldName] <= item[maxValueFieldName]);

            if(matchingRange == undefined){

                
                if(changedFieldName == 'duree') {
                    this.isDureeOutOfRange = true;
                    this.durationAlertMessage = await this.setAlertMessage(changedFieldName  , subOfferMinValue , subOfferMaxValue);
                } else if(changedFieldName == 'apportClient') {
                    this.isApportOutOfRange = true;
                    this.apportAlertMessage = await this.setAlertMessage(changedFieldName  , subOfferMinValue , subOfferMaxValue);
                }

                return
            }

            this.matchedBaremeId = matchingRange.id;

            return matchingRange;
    }

    async setAlertMessage(changedFieldName , subOfferMinValue , subOfferMaxValue){

        let message = '';
        let prefixMinValue = '';
        let prefixMaxValue = '';
        let suffix = '';

        if(changedFieldName == 'duree'){
            prefixMinValue = 'Durée minimale';
            prefixMaxValue = 'Durée maximale';
            suffix = 'mois';
        } else if(changedFieldName == 'apportClient'){
            prefixMinValue = 'Apport minimum';
            prefixMaxValue = 'Apport maximum';
        }

            if(this[changedFieldName] < this.selectedSubOffer[subOfferMinValue] ){
                    message = `${prefixMinValue} : ${this.selectedSubOffer[subOfferMinValue]} ${suffix}`;
                } else {
                    message = `${prefixMaxValue} : ${this.selectedSubOffer[subOfferMaxValue]} ${suffix}`;
                }

                console.log('message', message);

        return message;
    }

    find2PaliersMensualites(){
        const resultat = this.tempBaremes.find(bareme => bareme.apportPourcentage == this.apportClientPercent && bareme.durationMonths == this.duree)

        console.log('matched result ' , resultat);

        this.matchedBaremeId = resultat ? resultat.id : '';
        this.valeurResiduelle = resultat ? resultat.valeurResiduelle : 0;
        this.mensualite = resultat ? resultat.mensualite1 : 0;
        this.mensualite2 = resultat ? resultat.mensualite2 : 0;
        this.assuranceDI = resultat ? resultat.assuranceDI : 0;
        this.fraisDossier = resultat ? resultat.fraisDossierTTC : this.selectedSubOffer.fraisDossierTTC;
        this.fraisDossierGratuit = this.fraisDossier == 0;
    }

    findLoyerTTC() {
        let resultat;

        if(this.displayedMode == 'Taux' || this.displayedMode == 'FDD'){
            
            resultat = this.tempBaremes.find(bareme => bareme.apportPourcentage == this.apportClientPercent && bareme.durationMonths == this.duree && bareme.typeDG == this.displayedMode);
        } else if(this.displayedMode == 'Gratuit'){
            
            resultat = this.tempBaremes.find(bareme => bareme.apportPourcentage == this.apportClientPercent && bareme.durationMonths == this.duree && bareme.version == this.version);
        } else {
            resultat = this.tempBaremes.find(bareme => bareme.apportPourcentage == this.apportClientPercent && bareme.durationMonths == this.duree);
        }

        console.log('loyer matching range' , resultat)

        this.matchedBaremeId = resultat ? resultat.id : '';
        this.loyerTTC = resultat ? resultat.loyerTTC : 0;
        this.assuranceDI = resultat ? resultat.assuranceDI : 0;
        this.fraisDossier = resultat ? resultat.fraisDossierTTC : this.selectedSubOffer.fraisDossierTTC;
        this.fraisDossierGratuit = this.fraisDossier == 0;

        if(this.displayedMode == 'Gratuit'){
            this.prixVehicule = resultat ? resultat.prixVehiculeTTC : 0;
            this.apportClient = this.prixVehicule * ( Number(this.apportClientPercent) / 100 );
        }

        // this.calculateMensualiteTTC()
    }

    assuranceMarque = '';
    assuranceModeles = [];
    assuranceModelesLoaded = false;

    get showAssuranceModelPicker() {
        return this.subOfferOpened && !this.showPdfPreview && !this.showPiecesaFournir
            && this.selectedSubOffer.showAssuranceSection && !this.is2Paliers;
    }

    get assuranceModelPickerClass() {
        return this.isModeTable
            ? 'simulator-selection assurance-model-picker assurance-model-picker-wide'
            : 'simulator-selection assurance-model-picker';
    }

    get assuranceModeleOptions() {
        const names = new Set(this.assuranceModeles);
        return [...names].sort((a, b) => a.localeCompare(b))
            .map(value => ({ label: value, value }));
    }

    handleAssuranceModeleChange(event) {
        const modele = event.detail.value;
        this.pendingCalculation = this.pendingCalculation.then(async () => {
            this.modele = modele;
            await this.calculateAssuranceAuto();
        });
        return this.pendingCalculation;
    }

    async calculateAssuranceAuto() {
        if (this.selectedSubOffer.showAssuranceSection && !this.is2Paliers && !this.assuranceModelesLoaded) {
            try {
                const marque = this.assuranceMarque;
                const request = this.simulatorRequest;
                const modeles = await getAssuranceModeles({ marque });
                if (request !== this.simulatorRequest || marque !== this.assuranceMarque) return;
                this.assuranceModeles = modeles ?? [];
                this.assuranceModelesLoaded = true;
            } catch (error) {
                this.showToast('Modèles indisponibles', error.body?.message ?? error.message, 'warning');
            }
        }
        if (!this.showAssurance || !this.assuranceModeles.includes(this.modele)) {
            this.assuranceAutoMap = {};
            this.packs = [];
            this.pack = '';
            this.assuranceAutomobile = 0;
            return;
        }
        this.toggleSpinner();
        try {
            this.assuranceAutoMap = await calculatePrimeTotale({
                marque: this.assuranceMarque, modele: this.modele, prixVehiculeTTC: this.prixVehicule
            }) ?? {};
            this.packs = Object.keys(this.assuranceAutoMap).map(name => ({ label: name, value: name }));
            if (!this.packs.some(option => option.value === this.pack)) {
                this.pack = this.packs[0]?.value ?? '';
            }
            this.assuranceAutomobile = this.assuranceAutoMap[this.pack] ?? 0;
        } catch (error) {
            this.assuranceAutoMap = {};
            this.packs = [];
            this.pack = '';
            this.assuranceAutomobile = 0;
            this.showToast('Alerte', error.body?.message ?? error.message ?? 'Calcul assurance indisponible.', 'warning');
        } finally {
            this.toggleSpinner();
        }
    }

    // calculateMensualiteTTC() {
    //     this.mensualiteTTC =  ( this.isStandardUnitView ? this.mensualite : this.loyerTTC ) + this.assuranceAutomobile;
    // }

    setNiveauxApportsAndDurationsForGratuitType(){
         
        this.niveauxApport = Object.keys(this.mapGratuit[this.version]).map(value => ({ label: `${value} %`, value: `${value}` }));
        this.apportClientPercent = this.niveauxApport[0].value

        this.durees = this.mapGratuit[this.version][this.apportClientPercent].map(value => ({ label: `${value} mois`, value: `${value}` }));
        this.duree = this.durees[0].value;
    }

    setValuesForApportPicklistChange(){
        this.apportClient = this.prixVehicule * ( Number(this.apportClientPercent) / 100 );

        let durations = this.displayedMode == 'Gratuit' ? this.mapGratuit[this.version][this.apportClientPercent] : this.durationsPerApport[this.apportClientPercent];
        this.durees = durations.map(duree => ({ label: `${duree} mois`, value: duree.toString() }));

    }
    
    exportInProgress = false;

    async openPreviewMode(){
        if (this.exportInProgress || this.screen === 'pdfPreview') return;

        this.exportInProgress = true;
        try {
            // Lire aussi le champ encore actif (export clavier ou clic sans blur).
            const inputs = this.template?.querySelectorAll('input[data-fieldname][type="number"]') || [];
            for (const input of inputs) {
                if (!input.disabled) {
                    if (input.checkValidity && !input.checkValidity()) {
                        input.reportValidity();
                        this.exportInProgress = false;
                        return;
                    }
                    this.setChangedValues({ currentTarget: input });
                }
            }
            await this.pendingCalculation;
        } catch (error) {
            this.pendingCalculation = Promise.resolve();
            this.exportInProgress = false;
            this.showToast('Calcul impossible', 'Veuillez vérifier les valeurs et relancer le calcul.', 'error');
            return;
        }

        if(this.isDureeOutOfRange || this.isApportOutOfRange){
            this.showToast('Alerte', 'Merci de s\'assurer que les valeurs saisies sont correctes', 'warning');
            this.exportInProgress = false;
            return
        }

        this.exportInProgress = true;
        this.showSpinner = true;
        const params = new URLSearchParams({
            baremeId: this.matchedBaremeId,
            typeCredit: this.selectedSubOffer?.typeCredit,
            isModeTable: String(this.isModeTable),
            screenType: this.screen,
            recordId: this.recordId,
            sousOffreId: this.selectedSubOffer?.id,
            title: this.displayedTitle,
            prixVehicule: this.prixVehicule,
            apportClient: this.apportClient,
            apportClientPercent: this.apportClientPercent,
            duree: this.duree,
            montantCredit: this.montantCredit,
            mensualite: this.mensualite,
            mensualite2: this.mensualite2,
            loyerTTC: this.loyerTTC,
            premierLoyer: this.premierLoyer,
            fraisDossier: this.fraisDossier,
            assuranceDI: this.assuranceDI,
            assuranceAutomobile: this.assuranceAutomobile,
            mensualiteTTC: this.mensualiteTTC,
            valeurResiduelle: this.valeurResiduelle,
            modele: this.modele || this.selectedSubOffer?.modele,
            version: this.version,
            showAssurance: String(this.showAssurance),
            validityDate: this.offerValidityDate,
        });

        
        let previewUrl = `/apex/SimulationPdfPreview?${params.toString()}`;
        try {
            if (this.recordId) {
                const result = await validateSimulation({ inputJson: JSON.stringify(Object.fromEntries(params)) });
                if (!result?.simulationId || !result?.previewUrl) {
                    throw new Error('La validation de la simulation n’a pas été confirmée.');
                }
                previewUrl = result.previewUrl;
                this.showToast('Simulation validée', 'La simulation et son PDF ont été enregistrés sur l’Opportunité.', 'success');
            } else if (this.isStandalone) {
                const inputJson = JSON.stringify({
                    ...Object.fromEntries(params),
                    simulatorId: this.selectedSimulatorId,
                    baremeId: this.isModeTable ? null : (this.matchedBaremeId || null)
                });
                await saveStandaloneExport({ inputJson });
            }
        } catch (error) {
            this.showSpinner = false;
            this.exportInProgress = false;
            this.showToast('Enregistrement impossible', error.body?.message ?? error.message, 'error');
            return;
        }
        this.exportInProgress = false;
        this.pdfPreviewUrl = previewUrl;

        console.log('this.pdfPreviewURL ' , this.pdfPreviewUrl);
        this.previousScreen = this.screen;
        this.screen = 'pdfPreview';
        
    }
    
    showPiecesAFournirPDF(){
        
        this.toggleSpinner(); 
        this.previousScreen = this.screen;
        this.displayedTitle = 'Pièces à Fournir';
        this.screen = 'pieces'
    }

    handleRetourButton() {
        if (this.isStandalone && this.isHome && this.selectedSimulatorId) {
            // Invalider un chargement en cours avant de revenir au choix de marque.
            this.simulatorRequest++;
            this.selectedBrand = '';
            this.selectedSimulatorId = '';
            this.resetSimulator();
            this.showSpinner = false;
            return;
        }
        this.screen = this.previousScreen;

        if(this.previousScreen == 'home') {
            this.displayedTitle = this.simulatorPrincipalTitle;
        } else if(this.previousScreen == 'subOffer') {
            console.log('returned');
            this.subOfferOpened = this.isLoaVR = this.deuxPaliers = this.isVehiculePriceOnBareme = false;
            this.versions = this.mapGratuit = [];
            
            this.apportClientPercent = this.apportClient = this.duree = 0;
            this.previousScreen = 'home';
            this.displayedTitle = this.offers[this.selectedOfferIndex].offre.Name.toUpperCase();
        } else {
            this.previousScreen = 'subOffer';
        }

        
    }

    // async handleProductSelection(event){
    //     console.log('event.detail.recordId' , event.detail.recordId);

    //     this.selectedProductId = event.detail.recordId;
        
    //     this.calculateAssuranceAuto();
    // }

    handlePicklistPack(event){

        this.pack = event.detail?.value ?? event.currentTarget.value;

        this.assuranceAutomobile = this.assuranceAutoMap[this.pack] ?? 0;
    }

    handlePicklistApportClient(event) {
        const newValue = event.detail?.value ?? event.currentTarget.value;

        if (newValue == this.apportClientPercent) {
            return;
        }   

        this.apportClientPercent = newValue;
    
        this.setValuesForApportPicklistChange();

        if(this.is2Paliers){
            this.find2PaliersMensualites();
        } else {
            this.findLoyerTTC();
        }

    }

    handlePicklistDuree(event) {
        const newValue = event.detail?.value ?? event.currentTarget.value;

        if(newValue == this.duree){
            return
        }

        this.duree = newValue;
        
        if(this.is2Paliers){
            this.find2PaliersMensualites();
        } else {
            this.findLoyerTTC();
        }
    }

    async handlePicklistVersions(event){
        const newValue = event.detail?.value ?? event.currentTarget.value;

        if(newValue == this.version){
            return
        }

        this.version = newValue;

        this.setNiveauxApportsAndDurationsForGratuitType();

        this.findLoyerTTC();
        await this.calculateAssuranceAuto();

    }

}