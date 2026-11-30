import { LightningElement, track, wire, api } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';
import getModeles from '@salesforce/apex/CAC_003_DemandeFacturation.getModeles';
import getProduits from '@salesforce/apex/CAC_003_DemandeFacturation.getProduits';
import getCouleurs from '@salesforce/apex/CAC_003_DemandeFacturation.getCouleurs';
import getGarniture from '@salesforce/apex/CAC_003_DemandeFacturation.getGarnitures';
import rechercher from '@salesforce/apex/CAC_003_DemandeFacturation.rechercher';
import demandefacturation from '@salesforce/apex/CAC_003_DemandeFacturation.demandefacturation';
import selectproduit from '@salesforce/apex/CAC_003_DemandeFacturation.selectproduit';
import getPrixConcessionnaire from '@salesforce/apex/CAC_003_DemandeFacturation.getPrixConcessionnaire';
import canSeeComptantCheckbox from '@salesforce/apex/CAC_003_DemandeFacturation.canSeeComptantCheckbox';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import STOCK_OBJECT from '@salesforce/schema/CAC_003_Stock__c';
import TYPE_FACTURATION_FIELD from '@salesforce/schema/CAC_003_Stock__c.CAC_194_Type_de_Facturation__c';
import NBR_CHEQUES_FIELD from '@salesforce/schema/CAC_003_Stock__c.CAC_196_Nombre_de_Cheques__c';
import MODE_PAIEMENT_FIELD from '@salesforce/schema/CAC_003_Stock__c.CAC_195_Mode_de_paiement__c';
import getFraisTransportHT from '@salesforce/apex/CAC_003_DemandeFacturation.getFraisTransportHT';
import getRemiseReseau from '@salesforce/apex/CAC_003_DemandeFacturation.getRemiseReseau';
import getPrixReseau from '@salesforce/apex/CAC_003_DemandeFacturation.getPrixReseau';
import getModePaiementParRegle from '@salesforce/apex/CAC_003_DemandeFacturation.getModePaiementParRegle';


// Define the columns for the data table
const columns = [
    { label: 'Id', fieldName: 'Name', wrapText:true },
    { label: 'Produit', fieldName: 'ProduitName', wrapText:true },
    { label: 'Couleur Extérieur', fieldName: 'CouleurExterieureName', wrapText:true },
    { label: 'Garniture', fieldName: 'GarnitureName', wrapText:true },
    { label: 'Options supplémentaires', fieldName: 'CAC_144_Options_supplementaires__c' , wrapText:true},
    { label: 'Prix Options supplémentaires', fieldName: 'CAC_155_Prix_options_Supplementaires__c' , wrapText:true},
    { label: 'Localité', fieldName: 'CAC_110_Localisation__c', wrapText:true },
    { label: 'Statut', fieldName: 'CAC_176_Statut__c' , wrapText:true},
    { label: 'Etat', fieldName: 'CAC_097_Etat__c' , wrapText:true},
    { label: 'Prix total concession HT', fieldName: 'Prix_total_concession_HT__c' , wrapText:true},
    { label: 'Prix total concession TTC avec FA', fieldName: 'CAC_Prix_global_concession_TTC_avec_FA__c' , wrapText:true},
    { label: 'Déstockage réseau', fieldName: 'Destockage_Reseau__c', type: 'boolean', wrapText: true },
    { label: 'Prix déstockage réseau TTC', fieldName: 'Prix_Destockage_Reseau__c', wrapText: true },
    { label: 'Immobilisé', fieldName: 'CAC_107_Immobilise__c', type: 'boolean' , wrapText:true},
    { label: 'N° 1er chèque', fieldName: 'CAC_138_N_1er_cheque__c' , wrapText:true},
    { label: 'N° 2ème chèque', fieldName: 'CAC_139_N_2eme_cheque__c', wrapText:true },
];

export default class C_CAC_002_DemandeFacturation extends NavigationMixin(LightningElement) {

    @track filterModele;
    @track filterProduit;
    @track filterCouleur;
    @track filterGarniture;
    @track modeles = [];
    @track produits = [];
    @track couleurs = [];
    @track couleursInterieur = [];
    @track searchResults;
    @track selectedStockId = null;
    @track bRenderThePanel = false;
    @track showprixconcessionnaire = false;
    @track prixconcessionnaire;
    @track appliquerRegleFacturation = false;
    @track isLoading = false;
    @track isModalOpen = false;
    @track normalView = false;
    @track selectedRows = [];
    @track isModePaiementDisabled = false;
    columns = columns;

    // Pagination
    @track stock;
    @track allStock;
    totalStocks = 0;
    pageSize = 10;

    // Remise facturation Réseau
    showComptantCheckbox = false;
    @track recordTypeId;
    @track typeFacturation;
    @track typeFacturationOptions = [];
    @track allTypeFacturationOptions = [];
    @track isTypeFacturationDisabled = false;

    @track nombreCheques;
    @track showCheque2 = false;
    @track isMontantDisabled = false;
    @track nombreChequesOptions = [];
    @track modePaiement;
    @track modePaiementOptions = [];
    @track showNombreCheques = false;
    @track showCheque1 = false;
    @track montantCheque1;
    @track montantCheque2;
    fraisTransport;
    remiseResau;

    selectedStock;

    // Prix réseau configuré pour le produit sélectionné (CAS 2)
    @track prixReseau = null;

    @wire(getPicklistValues, {
        recordTypeId: '$recordTypeId',
        fieldApiName: NBR_CHEQUES_FIELD
    })
    wiredNbrCheques({ data, error }) {
        if (data) {
            this.nombreChequesOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
        } else if (error) {
            console.error('Erreur picklist nombre de chèques', error);
        }
    }

    @wire(getPicklistValues, { 
        recordTypeId: '$recordTypeId', 
        fieldApiName: TYPE_FACTURATION_FIELD 
    })
    wiredPicklist({ data, error }) {
        if (data) {
            this.allTypeFacturationOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
            this.typeFacturationOptions = [...this.allTypeFacturationOptions];
        } else if (error) {
            console.error(error);
        }
    } 
    
    @wire(getPicklistValues, {
        recordTypeId: '$recordTypeId',
        fieldApiName: MODE_PAIEMENT_FIELD
    })
    wiredModePaiement({ data, error }) {
        if (data) {
            this.modePaiementOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
        } else if (error) {
            console.error('Erreur picklist mode paiement', error);
        }
    }

    @wire(getObjectInfo, { objectApiName: STOCK_OBJECT })
    objectInfo({ data, error }) {
        if (data) {
            this.recordTypeId = data.defaultRecordTypeId;
        }
    }

    @wire(CurrentPageReference)
    currentPageReference;

    @wire(canSeeComptantCheckbox)
    wiredAccess({ data, error }) {
        if (data !== undefined) {
            this.showComptantCheckbox = data;
        } else if (error) {
            console.error(error);
        }
    }

    connectedCallback() {
        this.loadModeles();
        this.loadFraisTransport();
        this.loadRemisereseu();
    }

    loadFraisTransport() {
        getFraisTransportHT()
            .then(result => {
                this.fraisTransport = result;
            })
            .catch(error => {
                console.error('Erreur frais transport:', error);
            });
    }

    loadRemisereseu() {
        getRemiseReseau()
            .then(result => {
                this.remiseResau = result;
            })
            .catch(error => {
                console.error('Erreur remise réseau:', error);
            });
    }

    loadModeles() {
        getModeles()
            .then(result => {
                this.modeles = result;
            })
            .catch(error => {
                console.error('Error loading modèles:', error);
            });
    }

    handleModeleChange(event) {
        this.filterModele = event.detail.value;
        this.loadProduits();
        if (this.filterModele == null) {
            this.filterCouleur = null;
            this.filterGarniture = null;
            this.filterProduit = null;
        }
    }

    loadProduits() {
        getProduits({ FilterModele: this.filterModele })
            .then(result => {
                this.produits = result;
            })
            .catch(error => {
                console.error('Error loading produits:', error);
            });
    }

    handleModePaiementChange(event) {
        this.modePaiement = event.detail.value;
        const isCheque = this.modePaiement === 'CHEQUE';
        this.showNombreCheques = isCheque;

        if (!isCheque) {
            this.nombreCheques = null;
            this.showCheque1 = false;
            this.showCheque2 = false;
            this.isMontantDisabled = false;

            const cheque1 = this.template.querySelector('[data-id="cheque1"]');
            const cheque2 = this.template.querySelector('[data-id="cheque2"]');
            if (cheque1) cheque1.value = null;
            if (cheque2) cheque2.value = null;
        }
    }

    handleMontant1(event) {
        this.montantCheque1 = parseFloat(event.target.value || 0);
    }

    handleMontant2(event) {
        this.montantCheque2 = parseFloat(event.target.value || 0);
    }

    handleNbrChequesChange(event) {
        this.nombreCheques = event.detail.value;

        if (this.nombreCheques === '1') {
            this.showCheque1 = true;
            this.showCheque2 = false;
            this.isMontantDisabled = true;
            this.montantCheque1 = this.montantFinal;

            // Reset du 2ème chèque
            this.montantCheque2 = null;
            const cheque2 = this.template.querySelector('[data-id="cheque2"]');
            if (cheque2) cheque2.value = null;

        } else if (this.nombreCheques === '2') {
            this.showCheque1 = true;
            this.showCheque2 = true;
            this.isMontantDisabled = false;
            this.splitMontantsEqually();
        } else {
            this.showCheque1 = false;
            this.showCheque2 = false;
        }
    }

    handleProduitChange(event) {
        this.filterProduit = event.detail.value;
        this.loadCouleurs();
        this.loadGarniture();
    }

    handleCouleurChange(event) {
        this.filterCouleur = event.detail.value;
    }

    handleGarnitureChange(event) {
        this.filterGarniture = event.detail.value;
    }

    loadCouleurs() {
        getCouleurs({ FilterProduit: this.filterProduit })
            .then(result => {
                this.couleurs = result;
            })
            .catch(error => {
                console.error('Error loading couleurs:', error);
            });
    }

    loadGarniture() {
        getGarniture({ FilterProduit: this.filterProduit })
            .then(result => {
                this.couleursInterieur = result;
            })
            .catch(error => {
                console.error('Error loading couleurs intérieurs:', error);
            });
    }

    handleSearch() {
        this.isLoading = true;
        rechercher({ 
            FilterModele: this.filterModele, 
            FilterProduit: this.filterProduit, 
            FilterCouleur: this.filterCouleur, 
            FilterGarniture: this.filterGarniture 
        })
        .then(result => {
            this.searchResults = this.processData(result);
            this.isLoading = false;
            this.totalStocks = result.length;
            this.allStock = this.searchResults;
            this.stock = this.allStock.slice(0, this.pageSize);
        })
        .catch(error => {
            console.error('Error searching stocks:', error);
            this.isLoading = false;
        });
    }

    processData(data) {
        return data.map(item => ({
            Id: item.Id,
            Name: item.Name,
            ProduitName: item.CAC_159_Produit__r?.Name,
            CouleurExterieureName: item.CAC_190_Couleur_exterieure__r?.Name,
            GarnitureName: item.CAC_189_Garniture__r?.Name,
            CAC_144_Options_supplementaires__c: item.CAC_144_Options_supplementaires__c,
            CAC_155_Prix_options_Supplementaires__c: item.CAC_155_Prix_options_Supplementaires__c,
            CAC_110_Localisation__c: item.CAC_110_Localisation__c,
            CAC_176_Statut__c: item.CAC_176_Statut__c,
            CAC_097_Etat__c: item.CAC_097_Etat__c,
            Prix_total_concession_HT__c: item.Prix_total_concession_HT__c,
            CAC_Prix_global_concession_TTC_avec_FA__c: item.CAC_Prix_global_concession_TTC_avec_FA__c,
            CAC_107_Immobilise__c: item.CAC_107_Immobilise__c,
            CAC_138_N_1er_cheque__c: item.CAC_138_N_1er_cheque__c,
            CAC_139_N_2eme_cheque__c: item.CAC_139_N_2eme_cheque__c,
            CAC_098_Etat_concessionnaire_Succursale__c: item.CAC_098_Etat_concessionnaire_Succursale__c,
            CAC_118_Modele__c: item.CAC_159_Produit__r?.CAC_019_Modele__c,
            CAC_002_Prix__c: item.CAC_190_Couleur_exterieure__r?.CAC_002_Prix__c,
            CAC_024_Prix_de_Vente_Reseau_TTC__c: item.CAC_159_Produit__r?.CAC_024_Prix_de_Vente_Reseau_TTC__c,
            Destockage_Reseau__c: item.Destockage_Reseau__c,
            Prix_Destockage_Reseau__c: item.Prix_Destockage_Reseau__c,
            CAC_159_Produit__c: item.CAC_159_Produit__c,
        }));
    }

    getSelectedStockId(event) {
        const selectedRows = event.detail.selectedRows;
        if (selectedRows && selectedRows.length > 0) {
            this.selectedStockId = selectedRows[0].Id;
            this.selectedStock = selectedRows[0];
            this.bRenderThePanel = true;
            this.applyTypeFacturationRules();

            // Chargement du prix réseau configuré (CAS 2)
            this.prixReseau = null;
            if (selectedRows[0].CAC_159_Produit__c) {
                getPrixReseau({ productId: selectedRows[0].CAC_159_Produit__c })
                    .then(result => {
                        this.prixReseau = result;
                    })
                    .catch(() => {
                        // Pas de prix réseau configuré → fallback sur prix produit (CAS 3)
                        this.prixReseau = null;
                    });
            }

            selectproduit()
                .then(result => {
                    this.bRenderThePanel = true;
                    if (result === true && this.bRenderThePanel === true) {
                        this.showprixconcessionnaire = true;
                    }

                    getPrixConcessionnaire({ stockId: this.selectedStockId })
                        .then(wrapper => {
                            this.prixconcessionnaire = wrapper.prixconcessionnaire;
                            this.appliquerRegleFacturation = wrapper.facturer;

                            if (this.appliquerRegleFacturation) {
                                this.isModalOpen = true;
                                this.normalView = false;
                            } else {
                                this.normalView = true;
                                this.isModalOpen = false;
                            }
                        })
                        .catch(error => {
                            console.error('Error prix concessionnaire:', error);
                        });
                })
                .catch(error => {
                    console.error('Error selectproduit:', error);
                });

        } else {
            this.selectedStockId = null;
            this.selectedStock = null;
        }
    }

    handleTypeFacturationChange(event) {
        this.typeFacturation = event.detail.value;
        this.loadModePaiementParRegle(this.typeFacturation);
    }

    applyTypeFacturationRules() {
        const stock = this.selectedStock;
        if (!stock) return;

        const consignationValue = this.getPicklistValueByLabel('Consignation');
        const crafterValue = this.getPicklistValueByLabel('Crafter');

        this.isTypeFacturationDisabled = false;
        this.typeFacturationOptions = [...this.allTypeFacturationOptions];

        if (stock.CAC_098_Etat_concessionnaire_Succursale__c === 'Consigné' || stock.CAC_098_Etat_concessionnaire_Succursale__c === 'A consigner') {
            this.typeFacturation = consignationValue;
            this.isTypeFacturationDisabled = true;
            this.loadModePaiementParRegle(this.typeFacturation);
            return;
        }

        if (stock.CAC_118_Modele__c === 'Crafter') {
            this.typeFacturation = crafterValue;
            this.isTypeFacturationDisabled = true;
            this.loadModePaiementParRegle(this.typeFacturation);
            return;
        }

        this.typeFacturationOptions = this.allTypeFacturationOptions.filter(opt =>
            opt.value !== consignationValue &&
            opt.value !== crafterValue
        );
        this.typeFacturation = null;
        this.modePaiement = null;
        this.isModePaiementDisabled = false;
    }

    getPicklistValueByLabel(label) {
        const found = this.allTypeFacturationOptions.find(opt => opt.label === label);
        return found ? found.value : null;
    }

    navigateToRecordPage(recordId) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                objectApiName: 'CAC_003_Stock__c',
                actionName: 'view'
            }
        });
        this.stock = this.searchResults.filter(stock => stock.Id !== recordId);
        this.allStock = this.searchResults.filter(stock => stock.Id !== recordId);
        this.selectedStockId = null;
        this.isModalOpen = false;
    }

    comptant = false;

    handleComptantChange(event) {
        this.comptant = event.target.checked;

        if (this.nombreCheques === '1') {
            this.montantCheque1 = this.montantFinal;
        }
        else if (this.nombreCheques === '2') {
            this.splitMontantsEqually();
        }
    }

    handledemandefacturation() {
        const allValid = [
            ...this.template.querySelectorAll('lightning-input, lightning-combobox')
        ].reduce((validSoFar, field) => {
            field.reportValidity();
            return validSoFar && field.checkValidity();
        }, true);

        if (!allValid) return;

        const cheque1 = this.template.querySelector('[data-id="cheque1"]')?.value || null;
        const cheque2 = this.template.querySelector('[data-id="cheque2"]')?.value || null;
        const modePaiement = this.template.querySelector('[data-id="modePaiement"]')?.value || null;
        const typeFacturation = this.template.querySelector('[data-id="typeFacturation"]')?.value || null;
        const montantCheque2 = this.montantCheque2 != null ? Number(this.montantCheque2) : null;
        const montantCheque1 = this.montantCheque1 != null ? Number(this.montantCheque1) : null;
        const nbrCheque = this.template.querySelector('[data-id="nbrCheque"]')?.value || null;

        if (this.nombreCheques === '2' && !this.isMontantValid) {
            this.showToast("Erreur", "La somme des montants des chèques doit être égale au montant total", "error");
            return;
        }

        if (this.selectedStockId) {
            demandefacturation({
                stockId: this.selectedStockId,
                cheque1: cheque1,
                cheque2: cheque2,
                comptant: this.comptant,
                modePaiement: modePaiement,
                typeFacturation: typeFacturation,
                nbrCheque: nbrCheque,
                montantCheque1: montantCheque1,
                montantCheque2: montantCheque2,
                prixVente: this.montantFinal
            })
            .then(result => {
                if (result) {
                    this.showToast("Message", "Votre commande Réseau est en cours de traitement", "success");
                    const recordId = this.selectedStockId;
                    this.closeModal();
                    setTimeout(() => {
                        this.navigateToRecordPage(recordId);
                    }, 100);
                } else {
                    this.showToast("Message", "Vous avez rencontrez un erreur lors de la modification du stock", "error");
                }
            })
            .catch(error => {
                console.error('Error during demande de facturation:', error);
            });
        }
    }

    handledemandefacturationWithoutRegle() {
        const cheque1 = '';
        const cheque2 = '';
        const modePaiement = this.template.querySelector('[data-id="modePaiement"]')?.value || null;
        const typeFacturation = this.template.querySelector('[data-id="typeFacturation"]')?.value || null;
        const montantCheque2 = this.montantCheque2 != null ? Number(this.montantCheque2) : null;
        const montantCheque1 = this.montantCheque1 != null ? Number(this.montantCheque1) : null;
        const nbrCheque = this.template.querySelector('[data-id="nbrCheque"]')?.value || null;

        if (this.selectedStockId) {
            demandefacturation({
                stockId: this.selectedStockId,
                cheque1: cheque1,
                cheque2: cheque2,
                comptant: this.comptant,
                modePaiement: modePaiement,
                typeFacturation: typeFacturation,
                nbrCheque: nbrCheque,
                montantCheque1: montantCheque1,
                montantCheque2: montantCheque2,
                prixVente: this.montantFinal
            })
            .then(result => {
                if (result) {
                    this.showToast("Message", "Votre commande Réseau est en cours de traitement", "success");
                    const recordId = this.selectedStockId;
                    this.closeModal();
                    setTimeout(() => {
                        this.navigateToRecordPage(recordId);
                    }, 50);
                } else {
                    this.showToast("Message", "Vous avez rencontrez un erreur lors de la modification du stock", "error");
                }
            })
            .catch(error => {
                console.error('Error during demande de facturation:', error);
            });
        }
    }

    closeModal() {
        this.isModalOpen = false;
        this.modePaiement = null;
        this.nombreCheques = null;
        this.montantCheque1 = null;
        this.montantCheque2 = null;
        this.showCheque1 = false;
        this.showCheque2 = false;
        this.showNombreCheques = false;
        this.comptant = false;
        this.selectedStockId = null;
        this.selectedStock = null;
        this.selectedRows = [];
        this.prixReseau = null;
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({ title, message, variant });
        this.dispatchEvent(event);
    }

    get isProduitsDisabled() {
        return !this.filterModele;
    }

    get isCouleursDisabled() {
        return !this.filterProduit;
    }

    get isCouleursInterieurDisabled() {
        return !this.filterProduit;
    }

    get isConsignationDisabled() {
        return !this.selectedStockId;
    }

    get montantFinal() {
        if (!this.selectedStock) return 0;

        const options = this.selectedStock.CAC_155_Prix_options_Supplementaires__c || 0;
        const couleur = this.selectedStock.CAC_002_Prix__c || 0;

        let prixBase;

        // CAS 1 : Déstockage réseau → prix de déstockage défini sur le stock
        if (this.selectedStock.Destockage_Reseau__c) {
            prixBase = this.selectedStock.Prix_Destockage_Reseau__c || 0;
        }
        // CAS 2 : Prix réseau configuré pour la concession sur ce produit
        else if (this.prixReseau != null) {
            prixBase = this.prixReseau;
        }
        // CAS 3 : Prix de vente réseau de la fiche produit
        else {
            prixBase = this.selectedStock.CAC_024_Prix_de_Vente_Reseau_TTC__c || 0;
        }

        let prixReseauFinal = prixBase + options + couleur + (this.fraisTransport * 1.2);

        if (this.comptant) {
            const base = (prixBase + options + couleur) /1.2;
            prixReseauFinal = ((base - base * (this.remiseResau / 100)) + this.fraisTransport) * 1.2;
        }

        return prixReseauFinal;
    }

    get isMontantValid() {
        const m1 = parseFloat(this.montantCheque1 || 0);
        const m2 = parseFloat(this.montantCheque2 || 0);
        return (m1 + m2) === this.montantFinal;
    }

    get montantFinalFormatted() {
        if (!this.selectedStock) return '0 MAD';
        return new Intl.NumberFormat('fr-FR', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        }).format(this.montantFinal) + ' MAD';
    }

    get montantCheque1Display() {
        if (!this.montantCheque1) return '';

        return new Intl.NumberFormat('fr-FR', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        }).format(this.montantCheque1) + ' MAD';
    }
    get montantCheque2Display() {
        if (!this.montantCheque2) return '';

        return new Intl.NumberFormat('fr-FR', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        }).format(this.montantCheque2) + ' MAD';
    }

    handlePagination(event) {
        const start = (event.detail - 1) * this.pageSize;
        const end = this.pageSize * event.detail;
        this.stock = this.allStock.slice(start, end);
    }

    splitMontantsEqually() {
        const total = this.montantFinal;
        if (!total) return;
        this.montantCheque1 = parseFloat((total / 2).toFixed(2));
        this.montantCheque2 = parseFloat((total - this.montantCheque1).toFixed(2));
    }

    loadModePaiementParRegle(typeFacturation) {
        if (!typeFacturation) {
            this.isModePaiementDisabled = false;
            return;
        }

        getModePaiementParRegle({ typeFacturation })
            .then(result => {
                if (result) {
                    this.modePaiement = result;
                    this.isModePaiementDisabled = true;
                    // on réutilise ta logique existante pour afficher/masquer les chèques
                    this.applyModePaiementSideEffects(result);
                } else {
                    // aucune règle trouvée -> sélection libre
                    this.isModePaiementDisabled = false;
                }
            })
            .catch(error => {
                console.error('Erreur récupération mode de paiement par règle:', error);
                this.isModePaiementDisabled = false;
            });
    }
    handleModePaiementChange(event) {
        this.modePaiement = event.detail.value;
        this.applyModePaiementSideEffects(this.modePaiement);
    }

    applyModePaiementSideEffects(modePaiement) {
        const isCheque = modePaiement === 'CHEQUE';
        this.showNombreCheques = isCheque;

        if (!isCheque) {
            this.nombreCheques = null;
            this.showCheque1 = false;
            this.showCheque2 = false;
            this.isMontantDisabled = false;

            const cheque1 = this.template.querySelector('[data-id="cheque1"]');
            const cheque2 = this.template.querySelector('[data-id="cheque2"]');
            if (cheque1) cheque1.value = null;
            if (cheque2) cheque2.value = null;
        }
    }
}