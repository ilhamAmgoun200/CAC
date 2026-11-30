import { LightningElement, api, wire } from 'lwc';

import getModePaiementParRegle from '@salesforce/apex/CAC_003_DemandeFacturation.getModePaiementParRegle';

import STOCK_OBJECT from '@salesforce/schema/CAC_003_Stock__c';
import MODE_PAIEMENT_FIELD from '@salesforce/schema/CAC_003_Stock__c.CAC_195_Mode_de_paiement__c';

import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';

export default class C_CAC_007_ModePaiementFlowSelector extends LightningElement {

    @api typeFacturation;

    @api modePaiement;
    @api isCheque = false;

    isDisabled = false;
    options = [];
    recordTypeId;

    @wire(getObjectInfo, { objectApiName: STOCK_OBJECT })
    objectInfo({ data, error }) {
        if (data) {
            this.recordTypeId = data.defaultRecordTypeId;
        } else if (error) {
            console.error(error);
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: '$recordTypeId',
        fieldApiName: MODE_PAIEMENT_FIELD
    })
    wiredPicklist({ data, error }) {
        if (data) {
            this.options = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
        } else if (error) {
            console.error(error);
        }
    }

    @wire(getModePaiementParRegle, { typeFacturation: '$typeFacturation' })
    wiredMode({ data, error }) {
        if (data) {
            this.modePaiement = data;
            this.isDisabled = true;
            this.updateFlowValues();

        } else if (data === null) {
            this.isDisabled = false;
            this.updateFlowValues();

        } else if (error) {
            console.error(error);
            this.isDisabled = false;
        }
    }

    handleChange(event) {
        this.modePaiement = event.detail.value;
        this.updateFlowValues();
    }

    updateFlowValues() {

        this.isCheque = this.modePaiement === 'CHEQUE';

        this.dispatchEvent(
            new FlowAttributeChangeEvent(
                'modePaiement',
                this.modePaiement
            )
        );

        this.dispatchEvent(
            new FlowAttributeChangeEvent(
                'isCheque',
                this.isCheque
            )
        );
    }

    @api
    validate() {

        if (!this.modePaiement) {
            return {
                isValid: false,
                errorMessage: 'Veuillez sélectionner un mode de paiement.'
            };
        }

        return {
            isValid: true
        };
    }
}