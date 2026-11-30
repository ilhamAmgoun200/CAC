({
    //SHOW ERROR/SUCCESS MESSAGE
    showToast : function(type, title, message){
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "type":  type,
            "duration":'5000',
            "message": message
        });
        toastEvent.fire();
        window.scrollTo(0, 0);
    },
    
    // Reload Page
    reloadPage : function(component , event){
        component.find('filterResult').resetSelection();
        $A.get("e.force:closeQuickAction").fire();
        window.location.reload();
    },
    onChangeDiscount: function(component, event, helper) {
        var opportunityProduct = component.get("v.oppProduct");
        var prixVenteHorsDP = Number(component.get("v.prixVenteHorsDP"));           
        
        opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c =  (prixVenteHorsDP - opportunityProduct.CAC_009_Frais_d_immatriculation__c - opportunityProduct.CAC_011_Frais_de_mise_en_service_HT__c*1.2) * (1- Number(opportunityProduct.CAC_063_Remise_applique_prix_conseill_HT__c)/ 100) +  opportunityProduct.CAC_009_Frais_d_immatriculation__c + opportunityProduct.CAC_011_Frais_de_mise_en_service_HT__c*1.2;
        var prixRemise= opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c  - opportunityProduct.CAC_009_Frais_d_immatriculation__c - opportunityProduct.CAC_011_Frais_de_mise_en_service_HT__c*1.2;
        var prixPublic= opportunityProduct.CAC_022_Prix_public_cle_en_main_hors_DP__c  - opportunityProduct.CAC_009_Frais_d_immatriculation__c - opportunityProduct.CAC_011_Frais_de_mise_en_service_HT__c*1.2;

        opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c = (1 - prixRemise / prixPublic) * 100;
        opportunityProduct.CAC_024_Prix_option_remise__c = opportunityProduct.Prix_options__c * (1- Number(opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c)/ 100)
        opportunityProduct.Prix_peinture_remis_e__c = opportunityProduct.CAC_025_Prix_peinture__c * (1- Number(opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c)/ 100)
        opportunityProduct.Prix_de_vente_remise__c = opportunityProduct.Prix_de_vente__c * (1- Number(opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c)/ 100)

        console.log(opportunityProduct);
        component.set("v.oppProduct" , opportunityProduct);
        this.calculDPAndPrixVenteTotal(component,event,helper);
        
        
    },
    onChangeUnitPrice:function (component,event,helper){
        
        var opportunityProduct = component.get("v.oppProduct");
        opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c = Number(opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c);
        //opportunityProduct.UnitPrice = Number(opportunityProduct.UnitPrice);
        var prixRemise= opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c  - opportunityProduct.CAC_009_Frais_d_immatriculation__c - opportunityProduct.CAC_011_Frais_de_mise_en_service_HT__c*1.2;
        var prixPublic= opportunityProduct.CAC_022_Prix_public_cle_en_main_hors_DP__c  - opportunityProduct.CAC_009_Frais_d_immatriculation__c - opportunityProduct.CAC_011_Frais_de_mise_en_service_HT__c*1.2;
        var prixVenteHorsDP = component.get("v.prixVenteHorsDP");

        opportunityProduct.CAC_063_Remise_applique_prix_conseill_HT__c =  Number((1 - prixRemise/(prixVenteHorsDP- opportunityProduct.CAC_009_Frais_d_immatriculation__c - opportunityProduct.CAC_011_Frais_de_mise_en_service_HT__c*1.2))*100) ;
        opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c = Number((1 - prixRemise / prixPublic) * 100);
        opportunityProduct.CAC_024_Prix_option_remise__c = opportunityProduct.Prix_options__c * (1- Number(opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c)/ 100)
        opportunityProduct.Prix_peinture_remis_e__c = opportunityProduct.CAC_025_Prix_peinture__c * (1- Number(opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c)/ 100)
        opportunityProduct.Prix_de_vente_remise__c = opportunityProduct.Prix_de_vente__c * (1- Number(opportunityProduct.CAC_054_Remise_appliqu_e_prix_public_HT__c)/ 100)

        component.set("v.oppProduct" , opportunityProduct);
        this.calculDPAndPrixVenteTotal(component,event,helper);
        
        
    },
    calculDPAndPrixVenteTotal:function (component,event,helper){
        try{
            var opportunityProduct = component.get("v.oppProduct");
            var Opportunity = component.get("v.opp");
            var cat1Min=$A.get("$Label.c.DP_Categorie1Min");
            var cat1Max=$A.get("$Label.c.DP_Categorie1Max");
            var cat2Max=$A.get("$Label.c.DP_Categorie2Max");
            var cat3Max=$A.get("$Label.c.DP_Categorie3Max");
            
            var cat1Percent=$A.get("$Label.c.DP_Categorie1Percent");
            var cat2Percent=$A.get("$Label.c.DP_Categorie2Percent");
            var cat3Percent=$A.get("$Label.c.DP_Categorie3Percent");
            var cat4Percent=$A.get("$Label.c.DP_Categorie4Percent");
            
            var prix_vente_HTT = (opportunityProduct.CAC_023_Prix_de_vente_cle_en_main_hor_DP__c - opportunityProduct.CAC_009_Frais_d_immatriculation__c - opportunityProduct.CAC_011_Frais_de_mise_en_service_HT__c*1.2) / 1.2;
            var Dp = 0;
            console.log(prix_vente_HTT)
            var IsTaxeLuxe = opportunityProduct.Product2.CAC_014_Droit_proportionnel_appliquable__c;
            console.log('IsTaxeLuxe'+IsTaxeLuxe)
                if( !IsTaxeLuxe){
                    Dp = 0;
                }else{
                    if(prix_vente_HTT<cat1Min){// <400 000
                        Dp = 0;
                    }else if(prix_vente_HTT>=cat1Min && prix_vente_HTT<cat1Max){//de 400.000 à 600.000 DH
                        Dp = cat1Percent;
                    }else if(prix_vente_HTT>=cat1Max && prix_vente_HTT<cat2Max){//de 600.000 à 800.000 DH
                        Dp = cat2Percent;
                    }else if(prix_vente_HTT>=cat2Max && prix_vente_HTT<cat3Max){//de 800.000 DH à 1.000.000 DH
                        Dp = cat3Percent;
                    }else if(prix_vente_HTT>=cat3Max){//Supérieure à 1.000.000 DH
                        Dp = cat4Percent;
                    }
                }
            
            console.log(Dp);
            var prix_Dp = prix_vente_HTT * Dp / 100;
            opportunityProduct.CAC_027_Droit_proportionnel__c =Math.round((Number(prix_Dp) + Number.EPSILON) * 100) / 100;
            console.log(opportunityProduct);
            component.set("v.oppProduct",opportunityProduct);
        }catch(error){
            console.log(error);
        }
        
    },
    isString : function(value) {
        return typeof value === 'string' || value instanceof String;
    }
    
})