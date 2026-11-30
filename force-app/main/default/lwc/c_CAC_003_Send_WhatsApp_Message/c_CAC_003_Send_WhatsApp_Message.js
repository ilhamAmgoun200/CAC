import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { FlowNavigationFinishEvent } from 'lightning/flowSupport';
import getRelatedFiles from '@salesforce/apex/CAC_022_SendWhatsAppMessageController.getRelatedFiles';

export default class C_CAC_003_Send_WhatsApp_Message extends LightningElement {
    @api recordId;
    @api message;
    @track files = [];

    acceptedFormats = ['.pdf', '.png', '.jpg', '.jpeg', '.docx'];

    // Fetch related files when component loads
    connectedCallback() {
        
        console.error('recordId:', this.recordId);

        this.loadFiles();
    }

    // Imperative Apex call
    loadFiles() {
        getRelatedFiles({ recordId: this.recordId })
            .then(data => {
                this.files = data.map(file => ({
                    id: file.Id,
                    title: file.Title,
                    fileType: file.FileExtension,
                    previewUrl: `/sfc/servlet.shepherd/document/download/${file.LatestPublishedVersionId}`
                }));
                console.error('files:', JSON.stringify(this.files));

            })
            .catch(error => {
                console.error('Error retrieving files:', error);
            });
    }

    // Get message content
    handleMessageChange(event) {
        this.message = event.target.value;
    }

    // Handle uploaded files
    handleFileUpload(event) {
        const uploadedFiles = event.detail.files;
        uploadedFiles.forEach(file => {
            this.files = [...this.files, { id: file.documentId, title: file.name,previewUrl: `/sfc/servlet.shepherd/document/download/${file.LatestPublishedVersionId}` }];
        });

        this.showToast('Succès', 'Fichiers ajoutés avec succès.', 'success');
    }

    // Remove a file
    handleRemoveFile(event) {
        const fileId = event.target.dataset.id;
        this.files = this.files.filter(file => file.id !== fileId);

        this.showToast('Info', 'Fichier supprimé.', 'info');
    }

    // Send WhatsApp Message
    handleSendMessage() {
        console.log('Message:', this.message);
        console.log('Pièces jointes:', this.files);

        this.showToast('Succès', 'Message WhatsApp envoyé.', 'success');
        this.dispatchEvent(new FlowNavigationFinishEvent());
    }

    // Show toast messages
    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(evt);
    }
}