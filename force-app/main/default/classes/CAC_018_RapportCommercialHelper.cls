public with sharing class CAC_018_RapportCommercialHelper {

       
        
    public static Set<Id> AccountsIds(Id userOrSubordinate){
        
        Set<Id> AccIds = new Set<Id>();
        
        List<Opportunity> oppList = [SELECT Id,Name ,ownerId , AccountId, StageName, LastModifiedDate, CAC_003_Modele__c, CAC_137_Modele_Grand_Compte__c, Nombre_de_Test_Drive__c, Description,CreatedDate FROM Opportunity where OwnerId = :userOrSubordinate limit 50000];
        List<Task> taskList = [SELECT Id,ownerId , CreatedDate,AccountId, WhatId, Subject, LastModifiedDate, ActivityDate, Description, CallDisposition, Status FROM Task where OwnerId = :userOrSubordinate limit 50000];
        List<CAC_003_Stock__c> stockList = [SELECT Id , Name,CreatedDate, CAC_032_Compte__c, CAC_097_Etat__c, LastModifiedDate,CAC_031_Commercial__c,CAC_029_Commentaire__c FROM CAC_003_Stock__c where CAC_031_Commercial__c = :userOrSubordinate limit 50000];        
        
    
        for(Opportunity opp : oppList){
            
            if(opp.AccountId != null){
                AccIds.add(opp.AccountId);
            }
        }
        
        for(task ta : taskList){
            
            if(ta.AccountId != null){
                
                AccIds.add(ta.AccountId);
            }
            
        }
        
        for(CAC_003_Stock__c st : stockList){
            
            if(st.CAC_032_Compte__c != null){
                
                AccIds.add(st.CAC_032_Compte__c);
            }
            
        }
        
        
        return AccIds;
    }

       
        
    public static Set<Id> LeadsIds(Id userOrSubordinate){
        
        Set<Id> LeadIds = new Set<Id>();
        
        List<Task> taskList = [SELECT Id, WhatId, Subject, LastModifiedDate,whoId, Description, CallDisposition, ActivityDate,CreatedDate,Status FROM Task where OwnerId = :userOrSubordinate limit 50000];

        for(Task tsk : taskList){
            
            if(tsk.WhoId != null){
                
                String myIdPrefix = String.valueOf(tsk.WhoId).substring(0,3);
                
                
                    if(myIdPrefix == '00Q'){
                    
                    LeadIds.add(tsk.WhoId);
                    
                }

            }
            
        }

        
        return LeadIds;
    }
        
    }