public without sharing class SimulateurCreditController {
    
    @AuraEnabled
    public static List<Opportunity> getOpportunityDetailsById(Id oppId){
        return [SELECT Id , Prix_de_vehicules_TTC__c , CAC_004_Marque__c , Modele__c FROM Opportunity WHERE Id = :oppId];
    }
    
    
    @AuraEnabled
    public static String createSimulationByOpportunityId(Id oppId , Id sousOffreId , Id baremeId , String prixVehicule , String formuleCredit ){
        
        
        Simulation__c simulation = buildSimulation(oppId, sousOffreId, baremeId, prixVehicule, formuleCredit);
        insert simulation;
        return simulation.Id;
    }

    public static Id createSimulationWithDetails(Id opportunityId, Id subOfferId, Id baremeId,
        String price, String formula, Map<String, String> displayedValues) {
        Simulation__c simulation = buildSimulation(opportunityId, subOfferId, baremeId, price, formula);
        applyDisplayedValues(simulation, displayedValues);
        insert simulation;
        return simulation.Id;
    }

    private static void applyDisplayedValues(Simulation__c simulation, Map<String, String> values) {
        if (values == null || values.get('isModeTable') == 'true' || values.get('screenType') == 'table') return;
        String version = values.get('version');
        if (String.isNotBlank(version) && version != 'undefined' && version != 'null') {
            simulation.Version_simulee__c = version;
        }
        simulation.Montant_apport__c = displayedNumber(values, 'apportClient');
        Decimal apport = displayedNumber(values, 'apportClientPercent');
        if ((apport == null || apport == 0) && simulation.Prix_vehicule_TTC__c > 0 && simulation.Montant_apport__c != null) {
            apport = simulation.Montant_apport__c / simulation.Prix_vehicule_TTC__c * 100;
        }
        simulation.Niveau_apport_simule__c = apport;
        simulation.Duree_remboursement_simulee__c = displayedNumber(values, 'duree');
        // Le crédit classique et les deux paliers affichent une mensualité, les LOA un loyer.
        String paymentKey = values.get('screenType') == 'unitStandard' || values.get('screenType') == 'deuxPaliers'
            ? 'mensualite' : 'loyerTTC';
        simulation.Loyer_TTC__c = displayedNumber(values, paymentKey);
        simulation.Assurance_auto_mensuelle__c = values.get('showAssurance') == 'true'
            ? displayedNumber(values, 'assuranceAutomobile') : 0;
    }

    private static Decimal displayedNumber(Map<String, String> values, String key) {
        String value = values.get(key);
        if (String.isBlank(value) || value == 'undefined' || value == 'null') return null;
        return Decimal.valueOf(value);
    }

    private static Simulation__c buildSimulation(Id oppId, Id sousOffreId, Id baremeId, String prixVehicule, String formuleCredit) {
        Simulation__c simulation = new Simulation__c();
                simulation.Opportunity__c = oppId;
                simulation.Sous_offre__c = sousOffreId;
                simulation.Formule_de_credit__c = formuleCredit;
                simulation.Prix_vehicule_TTC__c = Decimal.valueOf(prixVehicule);

        if(baremeId != null){

            Bareme__c bareme = [SELECT Prix_vehicule_TTC__c , Type_DG__c, Taux__c , Taux_2_HT__c , Taux_de_ballon__c, Taux_DI_percent__c , VR__c , Considered_Frais_Dossier__c ,
             Duree_minimale__c , Duree_maximale__c , Minimum_Apport__c, Maximum_Apport__c , Duree__c , Depot_de_garantie_DG__c , Apport_PLM__c ,
              TVA__c , Id_unique__c , Label__c , Produit__c , Produit__r.Name, Sous_offre__c FROM Bareme__c WHERE Id = :baremeId];
    
            simulation.Type_DG__c = bareme.Type_DG__c;
            simulation.Taux__c = bareme.Taux__c;
            simulation.Taux_2_HT__c = bareme.Taux_2_HT__c;
            simulation.Taux_de_ballon__c = bareme.Taux_de_ballon__c;
            simulation.Taux_DI_percent__c = bareme.Taux_DI_percent__c;
            simulation.VR__c = bareme.VR__c;
            simulation.Frais_dossier_TTC__c = bareme.Considered_Frais_Dossier__c;
            simulation.Duree_minimale__c = bareme.Duree_minimale__c;
            simulation.Duree_maximale__c = bareme.Duree_maximale__c;
            simulation.Minimum_Apport__c = bareme.Minimum_Apport__c;
            simulation.Maximum_Apport__c = bareme.Maximum_Apport__c;
            simulation.Duree__c = bareme.Duree__c;
            simulation.Depot_de_garantie_DG__c = bareme.Depot_de_garantie_DG__c;
            simulation.Apport_PLM__c = bareme.Apport_PLM__c;
            simulation.TVA__c = bareme.TVA__c;
            simulation.Id_unique__c = bareme.Id_unique__c;
            simulation.Label__c = bareme.Label__c;
            simulation.Produit__c = bareme.Produit__c;
            simulation.Version_simulee__c = bareme.Produit__r?.Name;
        }        

        return simulation;
    }    

    @AuraEnabled
    public static Id saveStandaloneExport(String inputJson) {
        if (String.isBlank(inputJson) || inputJson.length() > 131072) {
            throw new AuraHandledException('Les paramètres de la simulation sont incomplets ou trop volumineux.');
        }
        Map<String, Object> data;
        try { data = (Map<String, Object>) JSON.deserializeUntyped(inputJson); }
        catch (Exception e) { throw new AuraHandledException('Les paramètres de la simulation sont invalides.'); }
        if (data == null) throw new AuraHandledException('La simulation est vide.');
        Id simulatorId = exportId(data, 'simulatorId');
        Id subOfferId = exportId(data, 'sousOffreId');
        Set<String> brands = getCurrentUserBrands();
        List<Sous_offre__c> subOffers = [SELECT Id, Type__c FROM Sous_offre__c
            WHERE Id = :subOfferId AND Offre__r.Simulateur__c = :simulatorId
            AND Offre__r.Simulateur__r.Marque__c IN :brands LIMIT 1];
        if (subOffers.isEmpty()) throw new AuraHandledException('Cette sous-offre ne correspond pas à un simulateur de vos marques.');
        String mode = (String) data.get('screenType');
        Set<String> modes = new Set<String>{'table', 'unitStandard', 'loaDGunitaire', 'loaVR', 'Gratuit', 'deuxPaliers'};
        if (!modes.contains(mode)) throw new AuraHandledException('Le mode de simulation est invalide.');
        Boolean tableMode = mode == 'table';
        Id baremeId = tableMode ? null : exportId(data, 'baremeId');
        if (baremeId != null && [SELECT COUNT() FROM Bareme__c WHERE Id = :baremeId AND Sous_offre__c = :subOfferId] == 0) {
            throw new AuraHandledException('Le barème ne correspond pas à la sous-offre.');
        }
        Decimal price = exportNumber(data, 'prixVehicule');
        if (price == null || price <= 0) throw new AuraHandledException('Le prix du véhicule doit être strictement positif.');
        Decimal duration;
        Decimal apportPercent;
        String formule = 'Standard';
        if (!tableMode) {
            duration = exportNumber(data, 'duree');
            Decimal apport = exportNumber(data, 'apportClient');
            if (duration == null || duration <= 0 || duration != duration.setScale(0) || apport == null || apport < 0 || apport > price) {
                throw new AuraHandledException('La durée ou l’apport de la simulation est invalide.');
            }
            apportPercent = exportNumber(data, 'apportClientPercent');
            if (apportPercent == null || apportPercent == 0) apportPercent = apport / price * 100;
            if (apportPercent < 0 || apportPercent > 100) throw new AuraHandledException('Le pourcentage d’apport est invalide.');
            Decimal formulaDuration = duration;
            Set<String> extraMonthTypes = new Set<String>{'Préférentiel', 'LOA VIP', 'Gratuit'};
            if (extraMonthTypes.contains(subOffers[0].Type__c)) formulaDuration++;
            formule = String.valueOf(apportPercent.setScale(2)) + '% ' + String.valueOf(formulaDuration.setScale(0)) + ' mois';
        }
        Simulation__c simulation = buildSimulation(null, subOfferId, baremeId, String.valueOf(price), formule);
        if (!tableMode) {
            simulation.Duree__c = duration;
            simulation.Apport_PLM__c = apportPercent;
            simulation.Frais_dossier_TTC__c = exportNumber(data, 'fraisDossier');
        }
        Map<String, String> displayedValues = new Map<String, String>();
        for (String key : data.keySet()) {
            if (data.get(key) != null) displayedValues.put(key, String.valueOf(data.get(key)));
        }
        applyDisplayedValues(simulation, displayedValues);
        insert simulation;
        return simulation.Id;
    }

    private static Id exportId(Map<String, Object> data, String key) {
        try {
            String value = (String) data.get(key);
            return String.isBlank(value) ? null : Id.valueOf(value);
        } catch (Exception e) { throw new AuraHandledException('Identifiant invalide : ' + key); }
    }

    private static Decimal exportNumber(Map<String, Object> data, String key) {
        try {
            Object value = data.get(key);
            return value == null ? null : Decimal.valueOf(String.valueOf(value));
        } catch (Exception e) { throw new AuraHandledException('Valeur numérique invalide : ' + key); }
    }

    @AuraEnabled(cacheable=true)
    public static List<Simulateur__c> getAvailableSimulators() {
        Set<String> marques = getCurrentUserBrands();
        return [SELECT Id, Name, Marque__c, Titre__c FROM Simulateur__c
                WHERE Marque__c IN :marques ORDER BY Marque__c, Titre__c, Name, Id];
    }

    @AuraEnabled
    public static MainResult getOffersBySimulator(String marque) {
        return buildSimulatorResult([
            SELECT Id, Marque__c, Titre__c, Logo__c FROM Simulateur__c
            WHERE Marque__c = :marque ORDER BY CreatedDate, Id LIMIT 1
        ]);
    }

    @AuraEnabled
    public static MainResult getOffersBySimulatorId(Id simulatorId) {
        Set<String> marques = getCurrentUserBrands();
        return buildSimulatorResult([
            SELECT Id, Marque__c, Titre__c, Logo__c FROM Simulateur__c
            WHERE Id = :simulatorId AND Marque__c IN :marques LIMIT 1
        ]);
    }

    private static Set<String> getCurrentUserBrands() {
        User currentUser = [SELECT CAC_006_Marque__c FROM User WHERE Id = :UserInfo.getUserId()];
        Set<String> marques = new Set<String>();
        if (String.isNotBlank(currentUser.CAC_006_Marque__c)) {
            for (String marque : currentUser.CAC_006_Marque__c.split(';')) {
                if (String.isNotBlank(marque)) marques.add(marque.trim());
            }
        }
        return marques;
    }

    private static MainResult buildSimulatorResult(List<Simulateur__c> simulateur) {
        if (simulateur.isEmpty()) return null;

        SimulatorProperties simulatorAttributes = new SimulatorProperties();
        simulatorAttributes.id = simulateur.get(0).Id;
        simulatorAttributes.marque = simulateur.get(0)?.Marque__c;
        simulatorAttributes.titre = simulateur.get(0)?.Titre__c;
        simulatorAttributes.logoUrl = simulateur.get(0)?.Logo__c;

        
        List<Offre__c> offers = 
        [SELECT Id, Name, Ordre_affichage__c, Couleur__c ,
            (SELECT Id, Name ,Modele__c, Mode_affichage__c , Ordre_affichage__c , Afficher_Assurance__c , Prix_vehicule_TTC__c , Type__c ,
            Conditions__c , Couleur__c , Duree_editable__c , Prix_vehicule_editable__c , Max_duree__c ,
            Min_duree__c , Min_apport__c , Max_apport__c , Considered_Frais_Dossier__c , Apport_libre__c , Date_fin_de_validite__c FROM Sous_offres__r WHERE Active__c = true AND TECH_valid_offer__c = true ORDER BY Ordre_affichage__c) 

        FROM Offre__c WHERE Simulateur__c = :simulatorAttributes.id AND Active__c = true AND TECH_valid_offer__c = true ORDER BY Ordre_affichage__c];


         List<OffreResult> offresResult = new List<OffreResult>();
         for (Offre__c offre : offers) {
            OffreResult offreResult = new OffreResult();
            Offre offreWrapper = new Offre();

            offreWrapper.id = offre.Id;
            offreWrapper.Name = offre.Name;
            offreWrapper.backgroundColor = 'background: #' + (offre.Couleur__c ?? '2f4f6f') + ';';

            if(offre.Sous_offres__r != null){

                List<SousOffre> sousOffresWrapper = new List<SousOffre>();

                for (Sous_offre__c sousOffre : offre.Sous_offres__r) {

                sousOffre sousOffreWrp = new SousOffre();
                sousOffreWrp.id = sousOffre.Id;
                sousOffreWrp.Name = sousOffre.Name;
                sousOffreWrp.modele = sousOffre?.Modele__c;
                sousOffreWrp.endDate = sousOffre?.Date_fin_de_validite__c?.format();
                sousOffreWrp.conditions = sousOffre?.Conditions__c;
                sousOffreWrp.backgroundColor = 'background: #' + (sousOffre.Couleur__c ?? '2f4f6f') + ';';
                sousOffreWrp.prixVehiculeTTC = sousOffre.Prix_vehicule_TTC__c ?? 0;
                sousOffreWrp.prixVehiculeDisabled = ! sousOffre.Prix_vehicule_editable__c;
                sousOffreWrp.dureeDisabled = ! sousOffre.Duree_editable__c;
                sousOffreWrp.showAssuranceSection = sousOffre.Afficher_Assurance__c;
                sousOffreWrp.apportLibre = sousOffre.Apport_libre__c;
                sousOffreWrp.minDuree = sousOffre.Min_duree__c != null ? Integer.valueOf(String.valueOf(sousOffre.Min_duree__c)) : 0;
                sousOffreWrp.maxDuree = sousOffre.Max_duree__c != null ? Integer.valueOf(String.valueOf(sousOffre.Max_duree__c)) : 0;
                sousOffreWrp.minApportMontant = sousOffre.Min_apport__c != null ? sousOffreWrp.prixVehiculeTTC * (sousOffre.Min_apport__c / 100 )  : 0;
                sousOffreWrp.maxApportMontant = sousOffre.Max_apport__c != null ? sousOffreWrp.prixVehiculeTTC * (sousOffre.Max_apport__c / 100 )  : 0;
                sousOffreWrp.fraisDossierTTC = sousOffre.Considered_Frais_Dossier__c;
                sousOffreWrp.typeCredit = sousOffre.Type__c ?? '';

                if(sousOffre.Mode_affichage__c == null || ! sousOffre.Mode_affichage__c.contains(';')) {
                    sousOffreWrp.isOnlyOneDisplayMode = true;
                } else {
                    sousOffreWrp.isOnlyOneDisplayMode = false;

                    List<String> displayModes = new List<String>();
                    for (String mode : sousOffre.Mode_affichage__c.split(';')) {
                        
                        displayModes.add(mode);
                    }

                    sousOffreWrp.displayModes = displayModes;
                }

                sousOffresWrapper.add(sousOffreWrp);
                
            }
                offreResult.sousOffres = sousOffresWrapper;

            } else {
                offreResult.sousOffres = new List<SousOffre>();
            }

            
            offreResult.sousOffresEmpty = offreResult.sousOffres.isEmpty();
            offreResult.offre = offreWrapper;

            offresResult.add(offreResult);
         }

        
        MainResult mainResult = new MainResult();
        mainResult.offresResult = offresResult;
        mainResult.simulatorProperties = simulatorAttributes;

        return mainResult;
    }

    @AuraEnabled
    public static List<Bareme> getBaremesBySubOffer(Id sousOffreId) {
        List<Bareme> baremesWrapper = new List<Bareme>();
        
        for (Bareme__c bareme : [ SELECT Id, Date_fin_de_validite__c ,Type_DG__c, Taux__c , Taux_2_HT__c , Taux_de_ballon__c , Taux_DI_percent__c , VR__c ,Frais_dossier_percent__c, Considered_Frais_Dossier__c ,
         Duree_minimale__c , Duree_maximale__c , Minimum_Apport__c, Maximum_Apport__c , Duree__c , Niveau_d_apport__c , Duree_de_remboursement__c ,
          Depot_de_garantie_DG__c , Apport_PLM__c , TVA__c , Sous_offre__r.Prix_vehicule_TTC__c , Produit__r.Name ,Produit__r.Prix_credit_gratuit__c, Prix_vehicule_TTC__c , Sous_offre__r.Type__c
           FROM Bareme__c WHERE Sous_offre__c = :sousOffreId AND Active__c = true AND TECH_valid_offer__c = true ]) {
                Bareme baremeWrp = new Bareme();
                baremeWrp.id = bareme.Id;
                Date limitDate = Date.today().addDays(30);
                baremeWrp.offerValidUntil = bareme.Date_fin_de_validite__c != null && bareme.Date_fin_de_validite__c < limitDate
                    ? bareme.Date_fin_de_validite__c : limitDate;

                baremeWrp.typeDG = bareme?.Type_DG__c;
                baremeWrp.prixVehiculeTTC = bareme.Sous_offre__r.Type__c == 'Gratuit' ? (bareme.Produit__r.Prix_credit_gratuit__c ?? 0) : (bareme.Prix_vehicule_TTC__c ?? 0);
                baremeWrp.taux = bareme?.Taux__c;
                baremeWrp.taux2 = bareme?.Taux_2_HT__c;
                baremeWrp.tauxBallon = bareme?.Taux_de_ballon__c;
                baremeWrp.tva = bareme?.TVA__c;
                baremeWrp.tauxDI = bareme?.Taux_DI_percent__c;
                baremeWrp.VR = bareme.VR__c ?? 0;

                baremeWrp.version = bareme?.Produit__r.Name;

                baremeWrp.fraisDossierTTC = bareme.Considered_Frais_Dossier__c;
                baremeWrp.fraisDossierPercent = bareme?.Frais_dossier_percent__c;

                baremeWrp.dureeMin = bareme.Duree_minimale__c != null ? Integer.valueOf(String.valueOf(bareme.Duree_minimale__c)) : null;
                baremeWrp.dureeMax = bareme.Duree_maximale__c != null ? Integer.valueOf(String.valueOf(bareme.Duree_maximale__c)) : null;

                baremeWrp.apportMin = bareme.Minimum_Apport__c != null ? Integer.valueOf(String.valueOf(bareme.Minimum_Apport__c)) : null;
                baremeWrp.apportMax = bareme.Maximum_Apport__c != null ? Integer.valueOf(String.valueOf(bareme.Maximum_Apport__c)) : null;

                baremeWrp.apportMinMontant = bareme.Sous_offre__r.Prix_vehicule_TTC__c != null ? bareme.Sous_offre__r.Prix_vehicule_TTC__c * (baremeWrp.apportMin != null ? baremeWrp.apportMin / 100 : 0 ) : null;
                baremeWrp.apportMaxMontant = bareme.Sous_offre__r.Prix_vehicule_TTC__c != null ? bareme.Sous_offre__r.Prix_vehicule_TTC__c * (baremeWrp.apportMax != null ? baremeWrp.apportMax / 100 : 0 ) : null;

                baremeWrp.duree = bareme.Duree__c != null ? Integer.valueOf(String.valueOf(bareme.Duree__c)) : 0;
                        
                baremeWrp.depotDeGarantieDG = bareme?.Depot_de_garantie_DG__c;
                baremeWrp.apportPLM = bareme?.Apport_PLM__c; 
    
                baremesWrapper.add(baremeWrp);
        }

        return baremesWrapper;
    }

    @AuraEnabled
    public static CreditClassicResult calculateClassicCredit(String inputJson) {
        CreditClassicInput input = (CreditClassicInput) JSON.deserialize(inputJson, CreditClassicInput.class);

        CreditClassicResult res = new CreditClassicResult();

        Decimal prixVehiculeTTC = input.prixTTC;
        Decimal apportClient = input.apportClient;
        Integer mois = input.mois;
        Decimal tauxAnnuelHT = input.tauxAnnuelHT;
        Decimal tva = input.tva;

        
        Decimal montantCredit = prixVehiculeTTC - apportClient;
        Decimal mensualite = vpm(tauxAnnuelHT/12 * ( 1+tva ), mois, -montantCredit, 0, 0);

        res.montantCredit = montantCredit;
        res.mensualite = scale(mensualite);
        res.assuranceDI = input.tauxDI != null ? (montantCredit * (input.tauxDI / 100)) : 0;
        return res;
    }

    @AuraEnabled
    public static List<Credit2PaliersResult> calculate2Paliers(Decimal prixTTC , String baremesJson ){


        List<Credit2PaliersResult> results = new List<Credit2PaliersResult>();
        for(Bareme bareme : (List<Bareme>) JSON.deserialize(baremesJson, List<Bareme>.class)){

            Decimal TVA = bareme.tva != null ? bareme.tva / 100 : 0.10;

            Decimal valeurResiduelle = prixTTC * (bareme.tauxBallon / 100) ;
            system.debug('prixTTC '+prixTTC);
            system.debug('bareme.tauxBallon '+bareme.tauxBallon);
            system.debug('valeurResiduelle '+valeurResiduelle);
            Decimal va = scale(valeurResiduelle / (1 + (bareme.taux2 / 100 / 12) * (1 + TVA) ) );
            system.debug('va '+va);
            Decimal montantCredit = prixTTC - ( prixTTC * bareme.apportPLM / 100 );

            Credit2PaliersResult res = new Credit2PaliersResult();
            res.prixVehiculeTTC = prixTTC;
            res.apportClientMontant = scale(prixTTC * bareme.apportPLM / 100);
            res.apportPourcentage = bareme.apportPLM;
            res.durationMonths = bareme.duree;
            res.mensualite1 = scale(vpm( ( bareme.taux / 100 / 12 ) * (1 + TVA), bareme.duree, - montantCredit, va, 0));
            res.mensualite2 = scale(vpm( ( bareme.taux2 / 100 / 12 ) * (1 + TVA), 24, - va, 0, 0));
           
            system.debug('mensualite1 '+res.mensualite1);
            system.debug('mensualite2 '+res.mensualite2);

            res.valeurResiduelle = valeurResiduelle;
            res.assuranceDI = bareme.tauxDI != null ? scale(montantCredit * (bareme.tauxDI / 100)) : 0;
            res.fraisDossierTTC = bareme.fraisDossierTTC;
            res.id = bareme.id;

            results.add(res);

        }
        return results;

    }

    @AuraEnabled
    public static LoaMatrixResult calculateLoaDG(Decimal prixTTC , String baremesJson , Boolean isVehiculePriceOnBareme) {

        LoaMatrixResult matrix = new LoaMatrixResult();
        matrix.lines = new List<CreditLoaResult>();
        
        
        for(Bareme bareme : (List<Bareme>) JSON.deserialize(baremesJson, List<Bareme>.class)){

            Decimal Prix_Vehicule_TTC = isVehiculePriceOnBareme ? bareme.prixVehiculeTTC : prixTTC;

            Decimal TVA = bareme.tva != null ? bareme.tva / 100 : 0.20;
            
            // Prix_HT
            Decimal Prix_HT = Prix_Vehicule_TTC / (1 + TVA);
            system.debug('Prix_HT '+Prix_HT.format());

            // PLM_HT
            Decimal PLM_HT = Prix_HT * (bareme.apportPLM / 100);
            system.debug('PLM_HT '+PLM_HT.format());
              
            // Taux mensuel
            Decimal tauxMensuel = bareme.taux != null ? (bareme.taux / 100) / 12 : 0;
            system.debug('tauxMensuel '+tauxMensuel.format());
            // Production Brute
            Decimal Production_Brute = (Prix_HT - PLM_HT) * (1 + tauxMensuel);
            system.debug('Production_Brute '+Production_Brute.format());
            // DG = Tx_DG * PrixTTC
            Decimal DG = Prix_Vehicule_TTC * (bareme.depotDeGarantieDG / 100);
            system.debug('DG '+DG.format());
            // VR_HT
            Decimal VR_HT = DG / (1 + TVA);
            system.debug('VR_HT '+VR_HT.format());
            // Mensualité HT avec VPM

            Decimal Loyer_HT = scale(vpm(tauxMensuel, bareme.duree-1, -Production_Brute, VR_HT, 1));
            system.debug('Loyer_HT '+Loyer_HT.format());
            
            // Loyer TTC
            Decimal Loyer_TTC = scale(Loyer_HT * (1 + TVA));
            system.debug('Loyer_TTC '+Loyer_TTC.format() + ' DG '+bareme.depotDeGarantieDG+' duree '+ (bareme.duree -1));

            Decimal fraisDossierPercentTTC = bareme.fraisDossierPercent != null ? scale(Prix_Vehicule_TTC * (bareme.fraisDossierPercent / 100)) : 0;
           
            CreditLoaResult line = new CreditLoaResult();
            line.prixVehiculeTTC = Prix_Vehicule_TTC;
            line.fraisDossierTTC = bareme.fraisDossierTTC > fraisDossierPercentTTC ? bareme.fraisDossierTTC : fraisDossierPercentTTC ;
            line.apportPourcentage =  ( bareme.depotDeGarantieDG != null && bareme.apportPLM != null ) ? bareme.depotDeGarantieDG + bareme.apportPLM : null;
            line.durationMonths = bareme.duree - 1;
            line.loyerTTC = Loyer_TTC;
            line.firstLoyer = scale(Prix_Vehicule_TTC * (line.apportPourcentage / 100)) + line.fraisDossierTTC;
            line.assuranceDI = bareme.tauxDI != null ? scale((Prix_HT-PLM_HT-DG) * (bareme.tauxDI / 100)) : 0;
            line.typeDG = bareme.typeDG;
            line.version = bareme.version;
            line.id = bareme.id;
            
            matrix.lines.add(line);
            
        }
        
        return matrix;
    }
    
    @AuraEnabled
    public static LoaMatrixResult calculateLoaVR(Decimal prixTTC , String baremesJson) {

        LoaMatrixResult matrix = new LoaMatrixResult();
        matrix.lines = new List<CreditLoaResult>();
        
        
        for(Bareme bareme : (List<Bareme>) JSON.deserialize(baremesJson, List<Bareme>.class)){

            Decimal TVA = 0.20;
            
            // Prix_HT
            Decimal Prix_HT = prixTTC / (1 + TVA);
            system.debug('Prix_HT '+Prix_HT.format());

            // PLM_HT
            Decimal PLM_HT = bareme.apportMontant / 1.2 ;

            system.debug('PLM_HT '+PLM_HT.format());
              
            // Taux mensuel
            Decimal tauxMensuel = bareme.taux != null ? (bareme.taux / 100) / 12 : 0;
            system.debug('tauxMensuel '+tauxMensuel.format());

            Decimal montant_Financie = Prix_HT - PLM_HT;
            system.debug('montant_Financie '+montant_Financie.format());
            // Production Brute
            Decimal Production_Brute = bareme.apportMontant == 0 ? Prix_HT: montant_Financie + (montant_Financie * tauxMensuel);
            system.debug('Production_Brute '+Production_Brute.format());

            // VR_HT
            Decimal VR_HT =  Prix_HT * (bareme.VR / 100) ;
            system.debug('VR_HT '+VR_HT.format());
            // Mensualité HT avec VPM

            Decimal Loyer_HT = scale(vpm(tauxMensuel, bareme.duree, -Production_Brute , VR_HT, 1));
            system.debug('Loyer_HT '+Loyer_HT.format());
            
            // Loyer TTC
            Decimal Loyer_TTC = scale(Loyer_HT * (1 + TVA));
            system.debug('Loyer_TTC '+Loyer_TTC.format() );

            Decimal fraisDossierPercentTTC = bareme.fraisDossierPercent != null ? scale(prixTTC * (bareme.fraisDossierPercent / 100)) : 0;
            
            CreditLoaResult line = new CreditLoaResult();
            line.prixVehiculeTTC = prixTTC;
            line.fraisDossierTTC = bareme.fraisDossierTTC > fraisDossierPercentTTC ? bareme.fraisDossierTTC : fraisDossierPercentTTC ;
            line.loyerTTC = Loyer_TTC;
            line.firstLoyer = bareme.apportMontant != 0 ? bareme.apportMontant : Loyer_TTC;
            line.assuranceDI = bareme.tauxDI != null ? scale((Prix_HT-line.firstLoyer) * (bareme.tauxDI / 100)) : 0;
            system.debug('tauxDI '+bareme.tauxDI );
            line.typeDG = bareme.typeDG;
            line.id = bareme.id;
            
            matrix.lines.add(line);
            
        }
        
        return matrix;
    }

    public static Decimal vpm(Decimal taux, Integer npm, Decimal va, Decimal vc, Integer type){
        System.debug('taux '+taux.format() + ' npm '+npm + ' va '+va.format() + ' vc '+vc.format() + ' type '+type);
        
        Double r = Double.valueOf(String.valueOf(taux));
        Double vaD = Double.valueOf(String.valueOf(va));
        Double vcD = Double.valueOf(String.valueOf(vc));
        Double result;
        if(taux != 0){
            Double factor = Math.pow(1 + r, npm);
        	Double numerator = r * (vcD + vaD * factor);
        	Double denominator = (1 + r * type) * (1 - factor);
            result = denominator != 0 ?  numerator / denominator : 0;  
        }else{
             result = -(vaD + vcD) /npm;  
        }
       
        
        return Decimal.valueOf(String.valueOf(result));
    }

    private static Decimal scale(Decimal value){

        return value.setScale(0, RoundingMode.HALF_EVEN);
    }


    public class CreditClassicInput {
        @AuraEnabled public Decimal prixTTC;
        @AuraEnabled public Decimal apportClient;
        @AuraEnabled public Integer mois;
        @AuraEnabled public Decimal tauxAnnuelHT;
        @AuraEnabled public Decimal tauxDI;
        @AuraEnabled public Decimal tva;
    }
    
    public class CreditClassicResult {
        @AuraEnabled public Decimal montantCredit;
        @AuraEnabled public Decimal mensualite;
        @AuraEnabled public Decimal assuranceDI;
    }
    
    public class CreditLoaInput {
        @AuraEnabled public Integer prixVehiculeTTC;
        @AuraEnabled public Decimal taux;
        @AuraEnabled public Integer duree;
        @AuraEnabled public Decimal niveauApport;
    }

    public class CreditLoaResult {
        @AuraEnabled public Decimal prixVehiculeTTC;
        @AuraEnabled public Decimal fraisDossierTTC;
        @AuraEnabled public Decimal apportPourcentage {get; set;}
        @AuraEnabled public Decimal firstLoyer {get; set;}
        @AuraEnabled public Integer durationMonths {get; set;}
        @AuraEnabled public Decimal loyerTTC {get; set;}
        @AuraEnabled public Decimal assuranceDI {get; set;}
        @AuraEnabled public String typeDG;
        @AuraEnabled public String version;
        @AuraEnabled public Boolean showApport {get; set;}
        @AuraEnabled public String id;
    }
    public class Credit2PaliersResult {
        @AuraEnabled public Decimal prixVehiculeTTC;
        @AuraEnabled public Decimal apportClientMontant;
        @AuraEnabled public Decimal fraisDossierTTC;
        @AuraEnabled public Decimal apportPourcentage {get; set;}
        @AuraEnabled public Integer durationMonths {get; set;}
        @AuraEnabled public Decimal mensualite1 {get; set;}
        @AuraEnabled public Decimal mensualite2 {get; set;}
        @AuraEnabled public Decimal valeurResiduelle {get; set;}
        @AuraEnabled public Decimal assuranceDI {get; set;}
        @AuraEnabled public String id;
    }
     
    public class LoaMatrixResult {
        @AuraEnabled public List<CreditLoaResult> lines;
    }
    
    public class FullResult {
        @AuraEnabled public CreditClassicResult creditClassic;
        @AuraEnabled public LoaMatrixResult loaMatrix;
    }

    public class SimulatorProperties {
        @AuraEnabled public String id;
        @AuraEnabled public String marque;
        @AuraEnabled public String logoUrl;
        @AuraEnabled public String titre;
    }

    public class MainResult {
        @AuraEnabled public SimulatorProperties simulatorProperties;
        @AuraEnabled public List<OffreResult> offresResult;
    }
    public class OffreResult {
        @AuraEnabled public Offre offre;
        @AuraEnabled public List<SousOffre> sousOffres;
        @AuraEnabled public Boolean sousOffresEmpty;
    }

    public class Offre {
        @AuraEnabled public Id id;
        @AuraEnabled public String Name;
        @AuraEnabled public String backgroundColor;
        @AuraEnabled public String styleClass;
    }
    public class SousOffre {
        @AuraEnabled public Id id;
        @AuraEnabled public String Name;
        @AuraEnabled public String modele = '';
        @AuraEnabled public String endDate;
        @AuraEnabled public String startDate;
        @AuraEnabled public String conditions;
        @AuraEnabled public List<String> displayModes;
        @AuraEnabled public Boolean isOnlyOneDisplayMode;
        @AuraEnabled public Boolean showAssuranceSection;
        @AuraEnabled public String backgroundColor;
        @AuraEnabled public String styleClass;
        @AuraEnabled public Decimal prixVehiculeTTC;
        @AuraEnabled public Boolean prixVehiculeDisabled;
        @AuraEnabled public Boolean apportLibre;
        @AuraEnabled public Decimal fraisDossierTTC = 0;
        @AuraEnabled public Boolean dureeDisabled;
        @AuraEnabled public Integer maxDuree = null;
        @AuraEnabled public Integer minDuree = null;
        @AuraEnabled public Decimal minApportMontant = null;
        @AuraEnabled public Decimal maxApportMontant = null;
        @AuraEnabled public String typeCredit;

        
    }

        public class Bareme {
        @AuraEnabled public Date offerValidUntil;
        @AuraEnabled public Id id;
        @AuraEnabled public String typeDG = null;
        @AuraEnabled public Decimal prixVehiculeTTC = 0;
        @AuraEnabled public Decimal taux;
        @AuraEnabled public Decimal taux2;
        @AuraEnabled public Decimal tauxBallon;
        @AuraEnabled public Decimal tva;
        @AuraEnabled public Decimal tauxDI;
        @AuraEnabled public Decimal VR;
        @AuraEnabled public String version = '';
        @AuraEnabled public Decimal fraisDossierTTC = 0;
        @AuraEnabled public Decimal fraisDossierPercent = 0;
        @AuraEnabled public Integer dureeMin = null;
        @AuraEnabled public Integer dureeMax = null;
        @AuraEnabled public Decimal apportMin = null;
        @AuraEnabled public Decimal apportMax = null;
        @AuraEnabled public Decimal apportMinMontant = null;
        @AuraEnabled public Decimal apportMaxMontant = null;
        @AuraEnabled public Integer duree = 0;
        @AuraEnabled public Decimal apportMontant = 0;
        @AuraEnabled public Decimal depotDeGarantieDG;
        @AuraEnabled public Decimal apportPLM;
    }


}