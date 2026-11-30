@isTest
public class CAC_018_TestRapportCommercialHelper {

   	@isTest 
    static void getAccountsMap_Test(){
        CAC_017_RapportCommercial ctrl = new CAC_017_RapportCommercial();
        ctrl.setUserAndSuborinatesFormatted(null);
            
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
       
        Account acc2=new Account(FirstName='FAccount test2', LastName='LAccount test 2', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc2;
            
        Account acc3=new Account(FirstName='FAccount test2', LastName='LAccount test 2', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc3;
        
        date mydate = date.valueOf('2022-11-10');
        Opportunity opp=new Opportunity(Name='Test Opp1',CloseDate=mydate,StageName='Closed Won',AccountId=acc1.Id,OwnerId=UserInfo.getUserId());
        insert opp;
            
        opp=new Opportunity(Name='Test Opp2',CloseDate=mydate,StageName='Closed Won',AccountId=acc1.Id,OwnerId=UserInfo.getUserId());
        insert opp;
       
        Task tsk=new Task(Subject='subject1',WhatId = acc1.Id,OwnerId=UserInfo.getUserId(),ActivityDate=mydate);
        insert tsk; 
        
        tsk=new Task(Subject='subject2',WhatId = acc1.Id,OwnerId=UserInfo.getUserId(),ActivityDate=mydate);
        insert tsk; 
            
        tsk=new Task(Subject='subject3',WhatId = acc2.Id,OwnerId=UserInfo.getUserId(),ActivityDate=mydate);
        insert tsk; 
        
        // Create a Garniture
       CAC_006_Garniture__c garniture = new CAC_006_Garniture__c(Name = 'Garniture Test', CAC_003_Code__c = '11J');
       insert garniture;
       
       // Create a Couleur extérieure
       CAC_007_Couleur_exterieure__c couleur = new CAC_007_Couleur_exterieure__c(
           CAC_002_Prix__c = 100,
           Name = 'Test',
           CAC_004_Code__c = 'VVF'
       );
        
       
       // Créer un Stock
            CAC_003_Stock__c stock =new CAC_003_Stock__c();
            stock.CAC_190_Couleur_exterieure__c = couleur.Id;
            stock.CAC_189_Garniture__c = garniture.Id;
            stock.CAC_110_Localisation__c = 'Dépôt central';
            stock.CAC_141_N_commande_achat__c = '1234';
            stock.CAC_104_ID_Externe__c='123456';
            stock.CAC_177_Statut_pr_paration__c='Soumis';
            stock.CAC_172_Site_Destination__c='Tizi Sarl';
            stock.CAC_025_Code_options__c='OP1'; 
            stock.CAC_039_Date_d_enregistrement_Incadea__c = date.newinstance(2025,05,17); 
            stock.CAC_191_Concession__c ='Centrale Automobile Chérifienne';
            stock.CAC_098_Etat_concessionnaire_Succursale__c ='';
            stock.CAC_068_Date_d_entree_en_stock__c =Date.Today();
       		stock.CAC_032_Compte__c = acc2.Id;
       		stock.CAC_031_Commercial__c = UserInfo.getUserId();
            insert stock;    
         
        CAC_003_Stock__c stock1 =new CAC_003_Stock__c();
            stock1.CAC_190_Couleur_exterieure__c = couleur.Id;
            stock1.CAC_189_Garniture__c = garniture.Id;
            stock1.CAC_110_Localisation__c = 'Dépôt central';
            stock1.CAC_141_N_commande_achat__c = '1234';
            stock1.CAC_104_ID_Externe__c='123459';
            stock1.CAC_177_Statut_pr_paration__c='Soumis';
            stock1.CAC_172_Site_Destination__c='Tizi Sarl';
            stock1.CAC_025_Code_options__c='OP1'; 
            stock1.CAC_039_Date_d_enregistrement_Incadea__c = date.newinstance(2025,05,17); 
            stock1.CAC_191_Concession__c ='Centrale Automobile Chérifienne';
            stock1.CAC_098_Etat_concessionnaire_Succursale__c ='';
            stock1.CAC_068_Date_d_entree_en_stock__c =Date.Today();
       		stock1.CAC_032_Compte__c = acc1.Id;
       		stock1.CAC_031_Commercial__c = UserInfo.getUserId();
            insert stock1;
        CAC_003_Stock__c stock2 =new CAC_003_Stock__c();
            stock2.CAC_190_Couleur_exterieure__c = couleur.Id;
            stock2.CAC_189_Garniture__c = garniture.Id;
            stock2.CAC_110_Localisation__c = 'Dépôt central';
            stock2.CAC_141_N_commande_achat__c = '1234';
            stock2.CAC_104_ID_Externe__c='53563';
            stock2.CAC_177_Statut_pr_paration__c='Soumis';
            stock2.CAC_172_Site_Destination__c='Tizi Sarl';
            stock2.CAC_025_Code_options__c='OP1'; 
            stock2.CAC_039_Date_d_enregistrement_Incadea__c = date.newinstance(2025,05,17); 
            stock2.CAC_191_Concession__c ='Centrale Automobile Chérifienne';
            stock2.CAC_098_Etat_concessionnaire_Succursale__c ='';
            stock2.CAC_068_Date_d_entree_en_stock__c =Date.Today();
       		stock2.CAC_032_Compte__c = acc2.Id;
       		stock2.CAC_031_Commercial__c = UserInfo.getUserId();
            insert stock2;
                    
        Set<Id> result = CAC_018_RapportCommercialHelper.AccountsIds(UserInfo.getUserId());
        system.debug('result accounts'+result.size());

    }
    
    @isTest 
    static void getLeadsMap_test(){
        Date mydate = date.valueOf('2022-11-10');
   
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
       
        Account acc2=new Account(FirstName='FAccount test2', LastName='LAccount test 2', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc2;
                
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

        
        Lead piste = new Lead(Salutation='Mme', LastName='admin', RecordTypeId=leadRecordTypeId, Company='wonderland', Status='open',
                         LeadSource='Email', MobilePhone='00212661220099') ; 

        insert piste;
        
        Task tsk=new Task(Subject='subject1',OwnerId=UserInfo.getUserId(),ActivityDate=mydate,whoId=piste.Id);
        insert tsk; 
        
        tsk=new Task(Subject='subject2',OwnerId=UserInfo.getUserId(),ActivityDate=mydate,whoId=piste.Id);
        insert tsk; 
            
        tsk=new Task(Subject='subject3',OwnerId=UserInfo.getUserId(),ActivityDate=mydate,whoId=piste.Id);
        insert tsk; 
          
                    
        Set<Id> result = CAC_018_RapportCommercialHelper.LeadsIds(UserInfo.getUserId());
        system.debug('result accounts'+result.size());

    }


}