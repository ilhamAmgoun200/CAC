import { LightningElement, track, wire, api } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';
import getModeles from '@salesforce/apex/CAC_002_DemandeConsignation.getModeles';
import getProduits from '@salesforce/apex/CAC_002_DemandeConsignation.getProduits';
import getCouleurs from '@salesforce/apex/CAC_002_DemandeConsignation.getCouleurs';
import getGarniture from '@salesforce/apex/CAC_002_DemandeConsignation.getGarniture';
import rechercher from '@salesforce/apex/CAC_002_DemandeConsignation.rechercher';
import demandeConsignation from '@salesforce/apex/CAC_002_DemandeConsignation.demandeconsignation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const columns = [
    { label: 'Id', fieldName: 'Name' },
    { label: 'Produit', fieldName: 'ProduitName', wrapText:true  },
    { label: 'Couleur Extérieur', fieldName: 'CouleurExterieureName' , wrapText:true   },
    { label: 'Garniture', fieldName: 'GarnitureName' , wrapText:true  },
    { label: 'Options supplémentaires', fieldName: 'CAC_144_Options_supplementaires__c' , wrapText:true   },
    { label: 'Prix Options supplémentaires', fieldName: 'CAC_155_Prix_options_Supplementaires__c', wrapText:true   },
    { label: 'Localité', fieldName: 'CAC_110_Localisation__c' , wrapText:true  },
    { label: 'Statut', fieldName: 'CAC_176_Statut__c' , wrapText:true  },
    { label: 'Etat', fieldName: 'CAC_097_Etat__c', wrapText:true   },
    { label: 'Total public TTC hors DP', fieldName: 'CAC_157_Prix_public_cle_en_main_hors_DP__c', wrapText:true   },
    { label: 'Immobilisé', fieldName: 'CAC_107_Immobilise__c', type: 'boolean', wrapText:true   },
    
];


export default class C_CAC_001_DemandeConsignation extends NavigationMixin(LightningElement) {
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
    @track isLoading = false;
    columns = columns;
    // Pagination
    @track stock;
    @track allStock;
    totalStocks = 0;
    pageSize = 10;

    @wire(CurrentPageReference)
    currentPageReference;

    connectedCallback() {
        this.loadModeles();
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
        console.log(this.filterModele)
        this.loadProduits();
        if(this.filterModele == null){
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
                console.log(this.accounts);
                this.stock = this.allStock.slice(0,this.pageSize);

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
            CAC_157_Prix_public_cle_en_main_hors_DP__c: item.CAC_157_Prix_public_cle_en_main_hors_DP__c,
            CAC_107_Immobilise__c: item.CAC_107_Immobilise__c,
        }));
    }

    getSelectedStockId(event) {
        const selectedRows = event.detail.selectedRows;
        if (selectedRows && selectedRows.length > 0) {
            this.selectedStockId = selectedRows[0].Id;
            console.log('Selected stock Id:', this.selectedStockId);
        } else {
            this.selectedStockId = null;
            console.log('No stock selected');
        }
    }

    handleDemandeConsignation() {
        if (this.selectedStockId) {
            console.log('Requesting consignment for stock Id:', this.selectedStockId);
            demandeConsignation({ stockId: this.selectedStockId })
                .then(result => {
                    if (result) {
                        this.showToast('Message', 'Votre demande de consignation est en cours de traitement', 'success');
                        this.navigateToRecordPage(this.selectedStockId);
                        this.selectedStockId = null;
                    } else {
                        this.showToast('Message', 'Vous avez atteint la limite de consignation', 'error');
                        console.log('erroooor ', error)
                    }
                })
                .catch(error => {
                    console.error('Error during demande de consignation:', error);
                });
        } else {
            console.log('No stock Id selected for consignment');
        }
        this.handleSearch();
        this.selectedStockId =null;
    }

    navigateToRecordPage(recordId) {
        console.log('Navigating to record page for Id:', recordId);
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
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title,
            message,
            variant,
        });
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

    handlePagination(event){
        const start = (event.detail-1)*this.pageSize;
        const end = this.pageSize*event.detail;
        this.stock = this.allStock.slice(start, end);
    }


}