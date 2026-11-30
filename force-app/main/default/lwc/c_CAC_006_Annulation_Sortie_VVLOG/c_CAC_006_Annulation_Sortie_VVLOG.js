import { LightningElement, api, track } from 'lwc';
import annulerDepuisLWC from '@salesforce/apex/VVLOGApiCallout.annulerDepuisLWC';


export default class C_CAC_006_Annulation_Sortie_VVLOG extends LightningElement {

    _recordId;

    @track loading = false;
    @track message;
    @track isSuccess;
    @track hasExecuted = false;

    @api
    get recordId() {
        return this._recordId;
    }
    get alertClass() {
        return this.isSuccess
            ? 'alert success'
            : 'alert error';
    }

    set recordId(value) {
        this._recordId = value;
        if (value && !this.hasExecuted) {
            this.executeCallout();
        }
    }

    get isDisabled() {
        return this.loading;
    }

    get variant() {
        if (this.isSuccess === true) return 'success';
        if (this.isSuccess === false) return 'error';
        return 'neutral';
    }

    get iconName() {
        if (this.isSuccess === true) return 'utility:success';
        if (this.isSuccess === false) return 'utility:error';
        return 'utility:info';
    }

    get cardTitle() {
        if (this.loading) return 'Traitement en cours...';
        if (this.message) return 'Résultat du traitement';
        return 'Lancement du traitement VVLOG';
    }

    async executeCallout() {
        this.hasExecuted = true;
        this.loading = true;
        this.message = null;

        try {
            const result = await annulerDepuisLWC({
                stockId: this._recordId,
                eventType: 'blocage_sortie'
            });

            this.isSuccess = result.success;

            // Messages génériques
            this.message = result.success
                ? 'L’opération a été effectuée avec succès.'
                : 'Une erreur est survenue lors du traitement de votre demande.';

        } catch (error) {
            this.isSuccess = false;

            // Message générique en cas d'exception
            this.message = 'Une erreur technique est survenue. Veuillez réessayer ultérieurement.';
        } finally {
            this.loading = false;
        }
    }

    handleExecute() {
        this.executeCallout();
    }

    disconnectedCallback() {

        // refresh uniquement si traitement OK
        if (this.isSuccess) {

            setTimeout(() => {
                window.location.reload();
            }, 300);
        }
    }
}