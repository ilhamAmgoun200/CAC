import { LightningElement, track, wire } from 'lwc';
import getAccountDataToExport from '@salesforce/apex/ExportDataController.getAccountDataToExport';
import { loadScript } from 'lightning/platformResourceLoader';
import SHEETJS from '@salesforce/resourceUrl/sheetjs'; // lowercase name

export default class ReportExporter extends LightningElement {

    @track contactData = [];
    xlsxInitialized = false;

    connectedCallback() {
        // Load SheetJS library
        loadScript(this, SHEETJS)
            .then(() => {
                this.xlsxInitialized = true;
                console.log('SheetJS library loaded');
            })
            .catch(error => console.error('Failed to load SheetJS library', error));
    }

    @wire(getAccountDataToExport)
    wiredData({ error, data }) {
        if (data) {
            this.contactData = data;
        } else if (error) {
            console.error(error);
        }
    }

    exportContactData() {
        if (!this.xlsxInitialized || !this.contactData.length) return;

        // SheetJS is available as global variable after loadScript
        const XLSX = window.XLSX;

        // Convert list of objects to worksheet
        const ws = XLSX.utils.json_to_sheet(this.contactData);

        // Create workbook and append the worksheet
        const wb = XLSX.utils.book_new();
        XLSX.utils.book_append_sheet(wb, ws, 'Contacts');

        // Generate Excel file as blob
        const wbout = XLSX.write(wb, { bookType: 'xlsx', type: 'array' });
        const blob = new Blob([wbout], { type: 'application/octet-stream' });

        // Trigger download
        const url = window.URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = 'Contact_Data.xlsx';
        document.body.appendChild(a);
        a.click();
        window.URL.revokeObjectURL(url);
        document.body.removeChild(a);
    }
}