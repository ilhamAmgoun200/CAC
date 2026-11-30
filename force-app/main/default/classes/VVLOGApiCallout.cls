/**
 * ─────────────────────────────────────────────────────────────────────────────
 * Class Name       : VVLOGApiCallout
 * Author           : Soukaina El Abbasy
 * Created Date     : May 13, 2026
 * Description      : Callout VVLOG - Annulation autorisation de sortie
 * ─────────────────────────────────────────────────────────────────────────────
 */

public with sharing class VVLOGApiCallout {

    private static final String ENDPOINT = System.Label.VVLOG_Endpoint;
    
    /**
     * ─────────────────────────────────────────────
     * INVOCABLE FLOW / PROCESS BUILDER
     * ─────────────────────────────────────────────
     */
    @InvocableMethod(label='Annulation autorisation de sortie & Annulation affectation')
    public static List<ResponseOutput> annulerAutorisationDeSortie(List<RequestInput> requests) {

        List<ResponseOutput> responses = new List<ResponseOutput>();
        Http http = new Http();

        for(RequestInput req : requests) {

            ResponseOutput output = new ResponseOutput();

            try {

                HttpRequest request = new HttpRequest();
                request.setEndpoint(ENDPOINT);
                request.setMethod('POST');

                request.setHeader('Authorization', 'Bearer ' + req.token);
                request.setHeader('Content-Type', 'application/json');

                Map<String, Object> body = new Map<String, Object>();
                body.put('event', 'ordre_livraison');
                body.put('eventType', req.eventType);

                Map<String, Object> detail = new Map<String, Object>();
                detail.put('VIN', new List<String>{ req.vin });

                body.put('detail', detail);

                request.setBody(JSON.serialize(body));

                HttpResponse response = http.send(request);

                output.statusCode = response.getStatusCode();
                output.responseBody = response.getBody();

                // ─────────────────────────────────────────────
                // PARSING RESPONSE VVLOG
                // ─────────────────────────────────────────────
                Map<String, Object> responseMap =
                    (Map<String, Object>) JSON.deserializeUntyped(response.getBody());

                if(responseMap.containsKey('result')) {

                    Map<String, Object> resultMap =
                        (Map<String, Object>) responseMap.get('result');

                    String status = (String) resultMap.get('status');

                    if(status != null && status.equalsIgnoreCase('success')) {

                        output.success = true;
                        //output.message = (String) resultMap.get('result'); // "up to date"
                        String result = (String) resultMap.get('result');

                        if ('up to date'.equals(result)) {
                            output.message = 'L’annulation de la sortie a bien été prise en compte côté VVLOG';
                        } else {
                            output.message = result;
                        }

                    } else {

                        output.success = false;
                        output.message = (String) resultMap.get('message');
                    }

                } else {

                    output.success = false;
                    output.message = 'Réponse API invalide';
                }

            } catch(Exception e) {

                output.statusCode = 500;
                output.success = false;
                output.message = e.getMessage();
                output.responseBody = e.getMessage();
            }

            responses.add(output);
        }

        return responses;
    }

    /**
     * ─────────────────────────────────────────────
     * LWC ENTRY POINT
     * ─────────────────────────────────────────────
     */
    @AuraEnabled
    public static ResponseWrapper annulerDepuisLWC(
        String stockId,
        String eventType
    ){
        ResponseWrapper wrapper = new ResponseWrapper();

        try {

            String token = System.Label.Tocken_VVLOG;

            RequestInput req = new RequestInput();
            System.debug('stockId => '+stockId);

            CAC_003_Stock__c currentStock = [ SELECT CAC_136_Numero_de_chassis__c FROM CAC_003_Stock__c WHERE Id = :stockId LIMIT 1];

            req.vin = currentStock.CAC_136_Numero_de_chassis__c;
            System.debug('VIN => '+req.vin);
            
            req.token = token;
            req.eventType = eventType;

            List<RequestInput> requests =
                new List<RequestInput>{ req };

            List<ResponseOutput> results =
                annulerAutorisationDeSortie(requests);

            if(!results.isEmpty()) {

                ResponseOutput result = results[0];

                wrapper.success = result.success;
                wrapper.message = result.message;
                wrapper.statusCode = result.statusCode;

                System.debug('success => '+result.success);
                System.debug('message => '+result.message);

                // ─────────────────────────────
                // UPDATE STOCK SI SUCCESS
                // ─────────────────────────────
                if(result.success) {

                    if(eventType == 'annulation'){

                        CAC_003_Stock__c stock = new CAC_003_Stock__c(
                            Id = stockId,
                            CAC_173_Sortie_autorisee__c = false,
                            CAC_172_Site_Destination__c = null,
                            Date_m_j_sortie_autoris_e__c = null,
                            CAC_177_Statut_pr_paration__c = null,
                            VVLOG_date_reception_affectation__c = null,
                            VVLOG_traitement_affectation__c = false,
                            // new fields
                            VVLOG_date_previsionnelle_sortie_vehicul__c = null,
                            CAC_050_DatePeparationChecklistRenseigne__c = null,
                            VVLOG_date_reception_sortie__c = null,
                            VVLOG_traitemnet_sortie__c = false,
                            CAC_059_Date_de_sortie_du_vehicule__c = null,
                            VVLOG_date_livraison__c = null



                        );

                        update stock;

                    }else if(eventType == 'blocage_sortie'){

                        CAC_003_Stock__c stock = new CAC_003_Stock__c(
                            Id = stockId,
                            CAC_173_Sortie_autorisee__c = false,
                            Date_m_j_sortie_autoris_e__c = null,
                            // new fields
                            VVLOG_date_previsionnelle_sortie_vehicul__c = null,
                            CAC_050_DatePeparationChecklistRenseigne__c = null,
                            CAC_059_Date_de_sortie_du_vehicule__c = null,
                            VVLOG_date_livraison__c = null
                        );

                        update stock;

                    }

                    
                }
            }

        } catch(Exception e) {

            wrapper.success = false;
            wrapper.message = e.getMessage();
            wrapper.statusCode = 500;
        }

        return wrapper;
    }

    // ─────────────────────────────────────────────
    // WRAPPER LWC
    // ─────────────────────────────────────────────
    public class ResponseWrapper {

        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
        @AuraEnabled public Integer statusCode;
    }

    // ─────────────────────────────────────────────
    // INPUT
    // ─────────────────────────────────────────────
    public class RequestInput {

        @InvocableVariable(required=true)
        public String vin;

        @InvocableVariable(required=true)
        public String token;

        @InvocableVariable(required=true)
        public String eventType;
    }

    // ─────────────────────────────────────────────
    // OUTPUT
    // ─────────────────────────────────────────────
    public class ResponseOutput {

        @InvocableVariable public Integer statusCode;
        @InvocableVariable public String responseBody;
        @InvocableVariable public Boolean success;
        @InvocableVariable public String message;
    }
}