import { LightningElement, track } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import SHEETJS from '@salesforce/resourceUrl/sheetjs';
import updateStockDates from '@salesforce/apex/StockBulkDateUpdateController.updateStockDates';

export default class BulkUpdateStockDate extends LightningElement {
    sheetJsInitialized = false;
    isLoading = false;
    fileName = '';
    showResults = false;

    @track previewRows = [];
    @track resultRows = [];

    previewColumns = [
        { label: 'Stock Id', fieldName: 'Id' },
        { label: 'Date', fieldName: 'Date' }
    ];

    resultColumns = [
        { label: 'Stock Id', fieldName: 'recordId' },
        { label: 'Succès', fieldName: 'success', type: 'boolean' },
        { label: 'Message', fieldName: 'message' }
    ];

    renderedCallback() {
        if (this.sheetJsInitialized) {
            return;
        }
        this.sheetJsInitialized = true;
        // Ressource statique "SheetJS" = fichier xlsx.full.min.js uploadé seul (pas un zip)
        // → l'URL générée pointe directement sur le fichier, pas besoin d'y ajouter un chemin
        loadScript(this, SHEETJS).catch(() => {
            this.showToast('Erreur', 'Impossible de charger la librairie SheetJS', 'error');
        });
    }

    handleFileChange(event) {
        const file = event.target.files[0];
        if (!file) {
            return;
        }
        this.fileName = file.name;
        this.showResults = false;
        this.resultRows = [];

        const reader = new FileReader();
        reader.onload = () => {
            try {
                // eslint-disable-next-line no-undef
                const data = new Uint8Array(reader.result);
                // eslint-disable-next-line no-undef
                const workbook = XLSX.read(data, { type: 'array', cellDates: true });
                const firstSheetName = workbook.SheetNames[0];
                const sheet = workbook.Sheets[firstSheetName];
                // eslint-disable-next-line no-undef
                const json = XLSX.utils.sheet_to_json(sheet, { defval: '' });

                this.previewRows = json
                    .map((row) => {
                        const id = (row['Stock Id'] ?? row['Id'] ?? '').toString().trim();
                        const rawDate = row['Date'] ?? row['Date Encaissé'] ?? row['date encaissé'];
                        return { Id: id, Date: this.parseDate(rawDate) };
                    })
                    .filter((row) => row.Id);
            } catch (e) {
                this.showToast('Erreur', "Le fichier n'a pas pu être lu : " + e.message, 'error');
            }
        };
        reader.readAsArrayBuffer(file);
    }

    parseDate(rawDate) {
        if (!rawDate) {
            return '';
        }
        const d = rawDate instanceof Date ? rawDate : new Date(rawDate);
        if (isNaN(d)) {
            return '';
        }
        const yyyy = d.getFullYear();
        const mm = String(d.getMonth() + 1).padStart(2, '0');
        const dd = String(d.getDate()).padStart(2, '0');
        return `${yyyy}-${mm}-${dd}`;
    }

    get hasPreview() {
        return this.previewRows.length > 0;
    }

    get recordCount() {
        return this.previewRows.length;
    }

    async handleUpdate() {
        if (!this.previewRows.length) {
            return;
        }
        this.isLoading = true;
        try {
            const results = await updateStockDates({ rows: this.previewRows });
            this.resultRows = results;
            this.showResults = true;
            const failures = results.filter((r) => !r.success).length;
            if (failures === 0) {
                this.showToast('Succès', `${results.length} enregistrement(s) mis à jour`, 'success');
            } else {
                this.showToast(
                    'Terminé avec erreurs',
                    `${failures} échec(s) sur ${results.length}`,
                    'warning'
                );
            }
        } catch (error) {
            this.showToast('Erreur', error.body?.message ?? error.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}