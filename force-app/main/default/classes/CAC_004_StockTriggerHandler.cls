public class CAC_004_StockTriggerHandler extends TriggerHandler{
    
    public CAC_004_StockTriggerHandler(){}

     // Before insert 
    public override void beforeInsert() {

        List<CAC_003_Stock__c>lststockAtraiter=new List<CAC_003_Stock__c>();
       
        for(CAC_003_Stock__c stock:(List<CAC_003_Stock__c>) Trigger.New)
        {
            if(stock.CAC_025_Code_options__c!= null)
            {
                lststockAtraiter.add(stock);    
            }   
        }
        
        if(lststockAtraiter.size()>0)
        {
            CAC_005_StockTriggerHelper.recupererDesignation(lststockAtraiter);
        }
    }

    // Before update
    public override void beforeUpdate(){

        id profileId = userinfo.getProfileId();
        
        Profile profile = [select Name from profile where id = :profileId limit 1];
        User currentUser = [SELECT id,CAC_007_TechMarque__c,CAC_005_Type__c,CAC_008_Succursale__c
                                FROM User
                                WHERE id=: UserInfo.getUserId()];

        
        List<CAC_003_Stock__c>lststockAtraiter = new List<CAC_003_Stock__c>();
        
        for (CAC_003_Stock__c stock : (List<CAC_003_Stock__c>) Trigger.new) {
            
            Integer i = 0;
            CAC_003_Stock__c oldStock = (CAC_003_Stock__c)Trigger.oldMap.get(stock.ID);
            // Si la date incadea est supprimé
            system.debug('### profile.Name ' + profile.Name);
            if (!profile.Name.containsIgnoreCase('Administrator') &&
                !profile.Name.containsIgnoreCase('Administrateur') &&
                !profile.Name.containsIgnoreCase('CAC - ADV')&&
                oldStock.CAC_039_Date_d_enregistrement_Incadea__c != null &&
                stock.CAC_039_Date_d_enregistrement_Incadea__c == null) {
                    stock.addError('Vous ne pouvez pas modifier une date incadea déja défini');
                }
            
            if (!profile.Name.containsIgnoreCase('Administrator') &&
                !profile.Name.containsIgnoreCase('Administrateur') &&
                !profile.Name.containsIgnoreCase('CAC - ADV') &&
                currentUser.CAC_005_Type__c != 'Concessionnaire' &&
                !profile.Name.containsIgnoreCase('livraison') &&
                !profile.Name.containsIgnoreCase('incadea api') &&
                oldStock.CAC_039_Date_d_enregistrement_Incadea__c != null &&
                (
                    oldStock.CAC_097_Etat__c != stock.CAC_097_Etat__c ||
                    oldStock.CAC_032_Compte__c != stock.CAC_032_Compte__c ||
                    oldStock.CAC_058_Date_de_reservation__c != stock.CAC_058_Date_de_reservation__c ||
                    oldStock.CAC_143_Opportunite__c != stock.CAC_143_Opportunite__c ||
                    oldStock.CAC_031_Commercial__c != stock.CAC_031_Commercial__c
                )) {
                    stock.addError('Vous ne pouvez pas modifier un châssis avec une date incadea définie');
                }
            
            if (stock.CAC_025_Code_options__c != null) {
                lststockAtraiter.add(stock);  
            }
            i++;
        }
        
        if (lststockAtraiter.size() > 0) {
            CAC_005_StockTriggerHelper.recupererDesignation(lststockAtraiter);            
        }
        
    }

    // After delete
    public override void afterDelete(){
        List<CAC_003_Stock__c>lststockAtraiter=new List<CAC_003_Stock__c>();
    
        for(CAC_003_Stock__c stock:(List<CAC_003_Stock__c>) Trigger.Old)
        {
            if (stock.CAC_097_Etat__c == 'Disponible'){
                lststockAtraiter.add(stock); 
            }
            else
            {
                stock.addError('Vous ne pouvez pas supprimer un Stock '+ stock.CAC_097_Etat__c);
            }
        }
        
        if(lststockAtraiter.size()>0)
        {
            CAC_005_StockTriggerHelper.sendEmail(lststockAtraiter);
        }
    }
    
}