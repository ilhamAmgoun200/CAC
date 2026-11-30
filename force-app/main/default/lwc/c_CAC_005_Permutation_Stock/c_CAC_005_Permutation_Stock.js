import { LightningElement, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent'; 
import rechercher1 from '@salesforce/apex/CAC_015_PermutationStockController.rechercher1';
import rechercher2 from '@salesforce/apex/CAC_015_PermutationStockController.rechercher2';
import permuter from '@salesforce/apex/CAC_015_PermutationStockController.permuter';

export default class C_CAC_005_Permutation_Stock extends LightningElement {

    @track resultatclient1;
    @track resultatclient2;
    @track selectedProduct1;
    @track selectedProduct2;
    @track accountId1;
    @track accountId2;



    columns = [
        { label: 'Produit', fieldName: 'ProduitName', type: 'text' ,wraptext :true },
        { label: 'Couleur extérieur', fieldName: 'CouleurExterieureName', type: 'text' },
        { label: 'Prix peinture', fieldName: 'CAC_025_Prix_peinture__c', type: 'currency', wrapText:true },
        { label: 'Garniture', fieldName: 'GarnitureName', type: 'text', wrapText:true },
        { label: 'Options', fieldName: 'CAC_041_Options__c', type: 'text', wrapText:true },
        { label: 'Prix options', fieldName: 'Prix_options__c', type: 'currency' , wrapText:true},
        { label: 'Prix vente', fieldName: 'Prix_de_vente_cle_en_main__c', type: 'currency' , wrapText:true},
        { label: 'Frais d\'immatriculation', fieldName: 'CAC_009_Frais_d_immatriculation__c', type: 'currency' , wrapText:true},
        { label: 'Châssis', fieldName: 'CAC_044_Chassis__c', type: 'text' , wrapText:true },
        { label: 'Statut', fieldName: 'ChassisStatus', type: 'text', wrapText:true },
        { label: 'Localisation châssis', fieldName: 'CAC_110_Localisation__c', type: 'text' , wrapText:true}

    ];
    

    handleInputChange1(event) {
        this.accountId1 = event.target.value;
    }
    handleInputChange2(event) {
        this.accountId2 = event.target.value;
    }

    // Handle searching for the first client using the accountId1
    handleRechercher1() {
        console.log('from handleRechercher1')
        if (this.accountId1) {
            rechercher1({ ClientId1: this.accountId1 }) // Pass the accountId1 to the Apex method
                .then(result => {
                    this.resultatclient1 = this.processData(result);
                })
                .catch(error => {
                    console.error('Error in handleRechercher1:', error);
                });
        } else {
            console.warn('accountId1 is not defined');
        }
    }

    handleAnnuler1() {
        this.accountId1 = null;
        this.resultatclient1 = null;
        // Clear the AccountId field in the form
        const inputFields = this.template.querySelectorAll('.input1');
        if (inputFields) {
            inputFields.forEach(field => {
                field.reset();
            });
        }
    }

    // Handle searching for the second client using the accountId2
    handleRechercher2() {
        if (this.accountId2) {
            rechercher2({ ClientId2: this.accountId2 }) // Pass the accountId2 to the Apex method
                .then(result => {
                    this.resultatclient2 = this.processData(result);
                })
                .catch(error => {
                    console.error('Error in handleRechercher2:', error);
                });
        } else {
            console.warn('accountId2 is not defined');
        }
    }

    handleAnnuler2() {
        this.accountId2 = null;
        this.resultatclient2 = null;
       // Clear the AccountId field in the form
        const inputFields = this.template.querySelectorAll('.input2');
        if (inputFields) {
            inputFields.forEach(field => {
                field.reset();
            });
        }
    }

    processData(data) {
        return data.map(item => ({
            Id: item.Id,
            Name: item.Name,
            ProduitName: item.Product2?.Name,
            CouleurExterieureName: item.CAC_042_Couleur_exterieure__r?.Name,
            GarnitureName: item.CAC_043_Garniture__r?.Name,
            CAC_025_Prix_peinture__c: item.CAC_025_Prix_peinture__c,
            CAC_041_Options__c: item.CAC_041_Options__c,
            Prix_options__c: item.Prix_options__c,
            Prix_de_vente_cle_en_main__c: item.Prix_de_vente_cle_en_main__c,
            CAC_009_Frais_d_immatriculation__c: item.CAC_009_Frais_d_immatriculation__c,
            CAC_044_Chassis__c: item.CAC_044_Chassis__r.Name,
            ChassisStatus: item.CAC_044_Chassis__r.CAC_176_Statut__c,
            CAC_138_N_1er_cheque__c: item.CAC_044_Chassis__r.CAC_110_Localisation__c
                    
            }));
    }

    handleRowSelection1(event) {
        const selectedRows = event.detail.selectedRows;
        this.selectedProduct1 = selectedRows.length ? selectedRows[0].Id : null;
    }

    handleRowSelection2(event) {
        const selectedRows = event.detail.selectedRows;
        this.selectedProduct2 = selectedRows.length ? selectedRows[0].Id : null;
    }

    handlePermuter() {
        if (!this.selectedProduct1 || !this.selectedProduct2) {
            this.showToast('Attention', 'Vous devez sélectionner deux clients pour effectuer la permutation.', 'warning');
            return;
        }

        permuter({ idproduit1: this.selectedProduct1, idproduit2: this.selectedProduct2 })
            .then(result => {
                if (result === 200) {
                    this.resultatclient1 = null;
                    this.resultatclient2 = null;
                    this.selectedProduct1 = null;
                    this.selectedProduct2 = null;
                    this.handleAnnuler2();
                    this.handleAnnuler1();
                    this.showToast('Succès', 'La permutation des châssis a été faite avec succès.', 'success');
                } else if (result === 100) {
                    this.showToast('Attention', 'Vous ne pouvez pas permuter le même châssis avec lui-même.', 'warning');
                } else if (result === 300) {
                    this.showToast('Attention', 'Vous devez sélectionner deux clients pour effectuer la permutation.', 'warning');
                } else if (result === 400) {
                    this.showToast('Attention', 'Les châssis sélectionnés ne sont pas identiques, impossible de faire la permutation.', 'warning');
                } else if (result === 450) {
                    this.showToast('Attention', 'Les commerciaux de ces produits n\'appartiennent pas à la même succursale.', 'warning');
                } else {
                    this.showToast('Erreur', 'Une erreur inattendue est survenue lors de la permutation.', 'error');
                }
            })
            .catch(error => {
                this.showToast('Erreur', error.body.message, 'error');
            });
    }

    // Function to show toast notifications
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title,
            message,
            variant,
        });
        this.dispatchEvent(event);
    }
}