/**
* @File Name : CAC_022_SendWhatsAppMessageController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : March 20, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | March 20, 2025 |   | Initial Version
**/

public class CAC_022_SendWhatsAppMessageController {
	@AuraEnabled
	public static Boolean SendWhatsAppMessage(String phoneNumber, String message){
		
		Http http = new Http();
		HttpRequest req = new HttpRequest();
		req.setEndPoint('https://graph.facebook.com/v22.0/461625830360749/messages');
		req.setHeader('Content-Type' , 'application/json');
		req.setMethod('POST');
		String body = '{ "messaging_product": "whatsapp", "to": "'+phoneNumber+'", "type": "template", "template": { "name": "hello_world", "language": { "code": "en_US" } } }';
		req.setBody(body);
		String apiToken = 'EAAQu7HbRToABO0lBogqfT1kUGzpAwuGrrfwbaYnPDQZAdqzgX749pq8OQLY2RgHZCQcXBXdZByJ0hOQWCjLBEfXixPJqW3Qyp7imWHdIsaYQoiLPZCTFqccFlZAZCSb1cxUW90VjjzZBhCZAVthfkaWKm9jIV7rOTZAi6latJZBzNAqLBJiq0eXbEweGvh7GYGSjDvpHN9rSvpLRbAfSDZCkGwPUxBrCmaZAnqyci80ZD';
		req.setHeader('Authorization','Bearer '+apiToken);
		
		HttpResponse response = http.send(req);
		if(response.getStatusCode()==200){
			return true;
		}
		return false;
	}

	@AuraEnabled
    public static List<ContentDocument> getRelatedFiles(Id recordId) {

		Id objId = Id.valueOf(recordId);
        String objectName = objId.getSObjectType().getDescribe().getName();
		System.debug(objectName);
		if ( objectName=='Devis_sinistre__c'){

			Devis_sinistre__c devis = [SELECT Id, Statut__c, Name FROM Devis_sinistre__c WHERE Id =: recordId LIMIT 1];
			if(devis.Statut__c == 'Valide en interne'){

				//Get all ContentDocumentIds linked to the record
				List<ContentDocumentLink> links = [
					SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :recordId
				];

				// Extract IDs
				List<Id> documentIds = new List<Id>();
				for (ContentDocumentLink link : links) {
					documentIds.add(link.ContentDocumentId);
				}

				// Query ContentDocument only if there are files
				if (!documentIds.isEmpty()) {
					return [
						SELECT Id, Title, FileExtension, LatestPublishedVersionId 
						FROM ContentDocument 
						WHERE Id IN :documentIds AND Title =: devis.Name ORDER BY CreatedDate desc LIMIT 1
					];
				}
				return new List<ContentDocument>();
			}
			else if(devis.Statut__c == 'Visite expert'){

                // Get the ContentDocument ID
                ContentDocument contentDoc = [SELECT Id, Title, FileExtension, LatestPublishedVersionId  FROM ContentDocument WHERE Title = 'Enquête de satisfaction' LIMIT 1];

                return new List<ContentDocument>{contentDoc};

			}
			return null;
		}else if(objectName == 'Case'){
			Case ticket = [SELECT Id, CAC_016_Sous_Type__c FROM Case WHERE Id =: recordId LIMIT 1];
			if(ticket.CAC_016_Sous_Type__c == 'Prise RDV SAV'){
				return null;
			}else if(ticket.CAC_016_Sous_Type__c == 'Demande d\'Information'){
				return null;
			}
		
		}
		return null;

	}
        
}