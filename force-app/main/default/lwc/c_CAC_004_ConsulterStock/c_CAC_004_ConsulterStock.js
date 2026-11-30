import { LightningElement, track, wire, api } from 'lwc';
import getModeles from '@salesforce/apex/CAC_020_ConsulerStockController.getModeles';
import getProduits from '@salesforce/apex/CAC_020_ConsulerStockController.getProduits';
import getCouleurs from '@salesforce/apex/CAC_020_ConsulerStockController.getCouleurs';
import getGarniture from '@salesforce/apex/CAC_020_ConsulerStockController.getGarnitures';
import rechercher from '@salesforce/apex/CAC_020_ConsulerStockController.rechercher';
import { ShowToastEvent } from "lightning/platformShowToastEvent";

// Define the columns for the data table
const columns = [
    { 
        label: 'Id', 
        fieldName: 'recordUrl', // A field containing the URL of the record
        type: 'url', 
        wrapText: true, 
        typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' }  // Name will be displayed as the clickable text
    },
    { label: 'Produit', fieldName: 'ProduitName', wrapText:true },
    { label: 'Couleur Extérieur', fieldName: 'CouleurExterieureName' },
    { label: 'Garniture', fieldName: 'GarnitureName' },
    { label: 'Options supplémentaires', fieldName: 'CAC_144_Options_supplementaires__c' },
    { label: 'Prix Options supplémentaires', fieldName: 'CAC_155_Prix_options_Supplementaires__c' },
    { label: 'Statut', fieldName: 'CAC_176_Statut__c' },
    { label: 'Etat', fieldName: 'CAC_097_Etat__c' },
    { label: 'Immobilisé', fieldName: 'CAC_107_Immobilise__c', type: 'boolean' }
];


export default class C_CAC_004_ConsulterStock extends LightningElement {

    @track filterModele;
    @track filterProduit;
    @track filterCouleur;
    @track filterGarniture;
    @track modeles = [];
    @track produits = [];
    @track couleurs = [];
    @track couleursInterieur = [];
    @track searchResults;
    @track isLoading = false;
    columns = columns;

    // Pagination
    @track stock;
    @track allStock;
    totalStocks = 0;
    pageSize = 10;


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
        this.loadProduits();
        this.filterGarniture = null;
        this.filterProduit = null;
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
        console.log('Modeeele',this.filterModele)
        if(this.filterModele == undefined){

            this.showToast("Message","Merci de choisir le modèle", "error")
            this.isLoading = false;
        }
        else{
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
        
    }

    processData(data) {
        return data.map(item => ({
            Id: item.Id,
            Name: item.Name,
            recordUrl: `/lightning/r/CAC_003_Stock__c/${item.Id}/view`, // Salesforce record URL format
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
            CAC_138_N_1er_cheque__c: item.CAC_138_N_1er_cheque__c,
            CAC_139_N_2eme_cheque__c: item.CAC_139_N_2eme_cheque__c
        }));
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

    handlePagination(event){
        const start = (event.detail-1)*this.pageSize;
        const end = this.pageSize*event.detail;
        this.stock = this.allStock.slice(start, end);
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title,
            message,
            variant,
        });
        this.dispatchEvent(event);
    }

}