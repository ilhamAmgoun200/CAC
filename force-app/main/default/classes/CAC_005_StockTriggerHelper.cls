public class CAC_005_StockTriggerHelper {

    // Récupérer Désignation 
    public static void recupererDesignation(List<CAC_003_Stock__c> liststocks)
    {
        
        Map<String,String>  GetDesignationFromCodeOption =new Map<String,String> ();
        List<CAC_004_Option__c> lstoptionsReferentiel=[select Id,CAC_006_Code_option__c,CAC_001_Produit__c,Name,CAC_002_Prix_option__c from CAC_004_Option__c where CAC_003_Option_supplementaire__c=:true];

        for(CAC_004_Option__c op:lstoptionsReferentiel)
        {
            GetDesignationFromCodeOption.put(op.CAC_006_Code_option__c+op.CAC_001_Produit__c,op.Name);
        }
        System.debug('######GetDesignationFromCodeOption'+GetDesignationFromCodeOption);
        for(CAC_003_Stock__c stock:liststocks)
        {
            if(stock.CAC_025_Code_options__c!= null)
            {
                System.debug('######stock.Codeoptions__c'+stock.CAC_025_Code_options__c);
                String ensembleoptions = stock.CAC_025_Code_options__c;
                list <string> lstoptions = ensembleoptions.split(';');
                stock.CAC_144_Options_supplementaires__c = '';

                for(Integer i=0;i<lstoptions.size();i++)
                {   
                    System.debug('######lstoptions'+lstoptions[i]);
                    System.debug('######GetDesignationFromCodeOption.get(lstoptions[i]+stock.Vehicule__c)'+GetDesignationFromCodeOption.get(lstoptions[i]+stock.CAC_159_Produit__c));
                    
                    if(GetDesignationFromCodeOption.get(lstoptions[i]+stock.CAC_159_Produit__c)!=null)
                    {  
                        stock.CAC_144_Options_supplementaires__c+=GetDesignationFromCodeOption.get(lstoptions[i]+stock.CAC_159_Produit__c)+';';
                    }
                }
            }
        }     
    }

    //send an email to cc et cv
    public static void sendEmail(List<CAC_003_Stock__c> liststocks){

        List<List<CAC_003_Stock__c>> listeChassis = new List<List<CAC_003_Stock__c>>();

        for(CAC_003_Stock__c  chassis : liststocks){
            if(chassis.CAC_143_Opportunite__c != null && chassis.CAC_031_Commercial__c != null){
    
                system.debug('in opp != null et commercial != null');  
                if(listeChassis.size()==0){
                    List<CAC_003_Stock__c> firstnewList = new List<CAC_003_Stock__c>();
                    firstnewList.add(chassis);
                    listeChassis.add(firstnewList);
                }else{
                    system.debug('listeChassis0' + listeChassis);
                    Integer exist =0;
                    for(List<CAC_003_Stock__c> listchassis : listeChassis){
                        if(chassis.CAC_031_Commercial__c == listchassis[0].CAC_031_Commercial__c){
                            system.debug('in commercial déjà existant');
                            listchassis.add(chassis);
                            exist =1;
                        }
                    }
                    system.debug('listchassis...'+ listeChassis);
                    if(exist==0){
                        system.debug('nouveau commercial : création d une nouvelle sous liste');
                        List<CAC_003_Stock__c> newList = new List<CAC_003_Stock__c>();
                        newList.add(chassis);
                        listeChassis.add(newList);
                    }
                }
            }   
        }

        system.debug('listeChassis::' + listeChassis);

        for( List<CAC_003_Stock__c>  sousListeChassis: listeChassis){
            system.debug('in souslistechassis');
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();   
            system.debug('premier sousListeChassis:::' + sousListeChassis);
            system.debug('sousListeChassis Commercial__c' + sousListeChassis[0].CAC_031_Commercial__c);
            User commercialUser = [select Id, Name, Email, ManagerId  from User where Id=: sousListeChassis[0].CAC_031_Commercial__c];
            system.debug('commercialUser:::' + commercialUser);
            User responsableCommercial =[select Id, Name , Email from User where Id=: commercialUser.ManagerId];
            system.debug('responsable commercial ::' + responsableCommercial );
            String emailCommercial= commercialUser.Email;
            String emailResponsable = responsableCommercial.Email;
            system.debug('emailCommercial:::' +  emailCommercial);
            system.debug('emailResponsable::::' + emailResponsable);
            String[] toAddresses = new String[] {emailCommercial, emailResponsable};
            mail.setSubject('Annulation de la réservation des châssis supprimés');
            mail.setTargetObjectId(commercialUser.Id);            
            mail.setToAddresses(toAddresses);
            mail.setSaveAsActivity(false);

            String msg ='<html><head><style>table, th, td {border: 1px solid black;border-collapse: collapse;}th, td {padding: 5px;}th {text-align: left;}</style></head><body>';
            msg += 'Bonjour, Les véhicules suivants n\'existent plus :  \n\n';
            if(sousListeChassis.size() != 0){
                msg +='<table style="width:100% "><tr><th>Numéro Stock</th><th>Produit</th><th>Couleur Extérieur</th><th>Garniture</th><th>Opportunité</th></tr>' ;
            }

            for (CAC_003_Stock__c unSeulChassis : sousListeChassis){
                system.debug('Ajout de la liste des chassis dans l email');
                msg += '<tr><td>';
                msg += unSeulChassis.Name;
                msg += '</td><td>';

                if(unSeulChassis.CAC_159_Produit__c != null){
                    Product2 p= [select Id, Name from Product2 where Id =: unSeulChassis.CAC_159_Produit__c];
                    msg += p.Name;
                }
                msg += '</td><td>';
                if(unSeulChassis.CAC_190_Couleur_exterieure__c != null){
                    CAC_007_Couleur_exterieure__c ce= [select Id, Name from CAC_007_Couleur_exterieure__c where Id =: unSeulChassis.CAC_190_Couleur_exterieure__c];
                    msg += ce.Name;
                }
                msg += '</td><td>';
                if(unSeulChassis.CAC_189_Garniture__c != null){
                    CAC_006_Garniture__c ci= [select Id, Name from CAC_006_Garniture__c	 where Id =: unSeulChassis.CAC_189_Garniture__c];
                    msg += ci.Name;
                }
                msg += '</td><td>';
                if(unSeulChassis.CAC_143_Opportunite__c!= null){
                    Opportunity opp= [select Id, Name from Opportunity where Id =: unSeulChassis.CAC_143_Opportunite__c];
                    msg += opp.Name;
                }
                msg += '</td></tr>';
            }

            msg += '</table></body> \n\n Toute réservation contenant ces châssis a été annulée. \n\n Cordialement. </html>'; 

            system.debug('msg a envoyé au commercial et à son manager');
            mail.setHtmlBody(msg);
            mail.setBccSender(false);
            mail.setUseSignature(true);
            system.debug('mail'+ mail);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }
}