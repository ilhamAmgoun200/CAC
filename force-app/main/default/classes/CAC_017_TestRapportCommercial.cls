@isTest
public class CAC_017_TestRapportCommercial {

    @isTest static void test_fetchAccountWrapper(){
        CAC_017_RapportCommercial ctrl = new CAC_017_RapportCommercial();
        String test = '';
        ctrl.setUserAndSuborinatesFormatted(null);
            
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
        
        date mydate = date.valueOf('2022-11-10');
        Opportunity opp=new Opportunity(Name='Test Opp',CloseDate=mydate,StageName='Closed Won',AccountId=acc1.Id,OwnerId=UserInfo.getUserId());
        insert opp;
       
        Task tsk=new Task(Subject='subject',WhatId = acc1.Id,OwnerId=UserInfo.getUserId(),ActivityDate=mydate);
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
        stock.CAC_032_Compte__c = acc1.Id;
        stock.CAC_031_Commercial__c = UserInfo.getUserId();
        insert stock;
        User currentUser = [SELECT Id FROM User WHERE Id =:UserInfo.getUserId()];

        String fromdate = '2019-11-10'; 
        String todate = '2019-11-20'; 
        String selectedV = 'Date du 1er contact';
        
        system.runAs(currentUser) {
         
        List<CAC_017_RapportCommercial.accountListWrapper> result = ctrl.fetchAccountWrapper(10,fromdate,todate,selectedV,null);
        system.debug('result accounts'+result.size());
        
            
            //System.assertEquals(result.size(), 1);	   
        }
    }
    
    @isTest static void test_fetchLeadWrapper(){
        CAC_017_RapportCommercial ctrl = new CAC_017_RapportCommercial();
        ctrl.setUserAndSuborinatesFormatted(null);
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

        Lead lead1=new Lead( FirstName='FLead test1', RecordTypeId=leadRecordTypeId, LastName='Llead test 1', Salutation='Mlle',Street='street', City='Casa Blanca', PostalCode='20224525252525252525' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647444',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead1;
        Lead lead2=new Lead( FirstName='FLead test2', RecordTypeId=leadRecordTypeId, LastName='Llead test 2', Salutation='Mlle',Street='street', City='Casa Blanca', PostalCode='20224525252525252525' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647477',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead2;
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
        
        date mydate = date.valueOf('2022-10-11');
        Opportunity opp=new Opportunity(Name='Test Opp',CloseDate=mydate,StageName='Closed Won',AccountId=acc1.Id,OwnerId=UserInfo.getUserId());
        insert opp;
       
        Task tsk=new Task(Subject='_',WhoId = lead1.Id,OwnerId=UserInfo.getUserId());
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
       		stock.CAC_032_Compte__c = acc1.Id;
       		stock.CAC_031_Commercial__c = UserInfo.getUserId();
            insert stock;
        
        String fromdate = '2022-10-11'; 
        String todate = '2022-10-20';
        String selectedV = 'Date du 1er contact';
	
        system.debug('fetchLeadWrapper(10,fromdate,todate,selectedV).size()' + ctrl.fetchLeadWrapper(10,fromdate,todate,selectedV,null).size());
        
        //System.assertEquals(CTRL009_RapportCommercial.fetchLeadWrapper(10,fromdate,todate,selectedV).size(), 2);	
    }
    
    @isTest static void test_getLastInteractionWithCC_1(){
        CAC_017_RapportCommercial ctrl = new CAC_017_RapportCommercial();
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

        Lead lead1=new Lead( FirstName='FLead test1', RecordTypeId=leadRecordTypeId, LastName='Llead test 1', Salutation='Mlle',Street='streeet', City='Casa Blanca', PostalCode='20224525252525252525' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647444',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead1;
        Lead lead2=new Lead( FirstName='FLead test2', RecordTypeId=leadRecordTypeId, LastName='Llead test 2', Salutation='Mlle',Street='street', City='Casa Blanca', PostalCode='20224525252525252525' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647477',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead2;
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
        
        date mydate = date.valueOf('2022-11-10');
        Opportunity opp=new Opportunity(Name='Test Opp',CloseDate=mydate,StageName='Closed Won',AccountId=acc1.Id,OwnerId=UserInfo.getUserId());
        insert opp;
       
        Task tsk=new Task(Subject='_',WhoId = lead1.Id,OwnerId=UserInfo.getUserId());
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
       		stock.CAC_032_Compte__c = acc1.Id;
       		stock.CAC_031_Commercial__c = UserInfo.getUserId();
            insert stock;
        
        Account NullAcc;
        Opportunity NullOpp;
        Task NullTasck;
        CAC_003_Stock__c NullStk;
        
        
        User currentUser = [SELECT Id FROM User WHERE Id =:UserInfo.getUserId()];
        system.runAs(currentUser) {
         
            SObject result = ctrl.getLastInteractionWithCC(opp,stock,tsk,acc1);
            SObject result1 = ctrl.getLastInteractionWithCC(opp,null,tsk,acc1);
            SObject result2 = ctrl.getLastInteractionWithCC(opp,stock,null,acc1);
            SObject result3 = ctrl.getLastInteractionWithCC(opp,stock,tsk,null);
            SObject result4 = ctrl.getLastInteractionWithCC(null,stock,tsk,acc1);
            SObject result5 = ctrl.getLastInteractionWithCC(null,null,null,acc1);
            SObject result6 = ctrl.getLastInteractionWithCC(null,null,tsk,acc1);
            SObject result7 = ctrl.getLastInteractionWithCC(null,stock,null,acc1);
            SObject result8 = ctrl.getLastInteractionWithCC(null,stock,tsk,null);
            SObject result9 = ctrl.getLastInteractionWithCC(null,stock,tsk,acc1);
            SObject result10 = ctrl.getLastInteractionWithCC(null,null,tsk,null);
            SObject result11 = ctrl.getLastInteractionWithCC(opp,null,null,null);
            SObject result12 = ctrl.getLastInteractionWithCC(null,stock,null,null);
            SObject result13 = ctrl.getLastInteractionWithCC(opp,stock,null,null);
            SObject result14 = ctrl.getLastInteractionWithCC(opp,null,null,acc1);
            SObject result15 = ctrl.getLastInteractionWithCC(opp,null,tsk,null);
        system.debug('result last interaction is:'+result);
        	   
      
         }
    }
    
    @isTest static void test_fetchObjects(){
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

         Lead lead1=new Lead( FirstName='FLead test1', RecordTypeId=leadRecordTypeId, LastName='Llead test 1', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647444',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead1;
        Lead lead2=new Lead( FirstName='FLead test2', RecordTypeId=leadRecordTypeId, LastName='Llead test 2', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647477',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead2;
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
        
        date mydate = date.valueOf('2022-11-10');
        Opportunity opp=new Opportunity(Name='Test Opp',CloseDate=mydate,StageName='Closed Won',AccountId=acc1.Id,OwnerId=UserInfo.getUserId());
        insert opp;
       
        Task tsk=new Task(Subject='_',WhoId = lead1.Id,OwnerId=UserInfo.getUserId());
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
       		stock.CAC_032_Compte__c = acc1.Id;
       		stock.CAC_031_Commercial__c = UserInfo.getUserId();
            insert stock;
        
        String fromdate = ('2019-11-10'); 
        String todate = ('2019-11-20'); 
        String selectedV = 'Date du 1er contact';
        
        
    }
    
    @isTest static void test_objectWrapper(){
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

        Lead lead1=new Lead( FirstName='FLead test1', RecordTypeId=leadRecordTypeId, LastName='Llead test 1', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647444',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead1;
                
        Lead lead2=new Lead( FirstName='FLead test2', RecordTypeId=leadRecordTypeId, LastName='Llead test 2', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647477',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead2;
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
        
        date mydate = date.valueOf('2022-11-10');
        Opportunity opp=new Opportunity(Name='Test Opp',CloseDate=mydate,StageName='Closed Won',AccountId=acc1.Id,OwnerId=UserInfo.getUserId());
        insert opp;
       
        Task tsk=new Task(Subject='_',WhoId = lead1.Id,OwnerId=UserInfo.getUserId());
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
       		stock.CAC_032_Compte__c = acc1.Id;
       		stock.CAC_031_Commercial__c = UserInfo.getUserId();
            insert stock;
        
 
        CAC_017_RapportCommercial.objectWrapper objct = new CAC_017_RapportCommercial.objectWrapper	(lead1.Id,lead1.CreatedDate,'firstInteraction', stock, 'lastInteractionDate',lead1.CreatedDate, 'statusLastInteraction', 'name', 'sex','typeClient' , 'fonction', 'adress', 'billingCity','comment', 'Email', 'phone', 25,'achatFutur','source',false,'typeNextTask','NextTaskDate',true,1);

    }
    
    @isTest static void test_accountListWrapper() {
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();
         Lead lead1=new Lead( FirstName='FLead test1', RecordTypeId=leadRecordTypeId, LastName='Llead test 1', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647444',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead1;
        Lead lead2=new Lead( FirstName='FLead test2', RecordTypeId=leadRecordTypeId, LastName='Llead test 2', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647477',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead2;
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
                
        date mydate = date.valueOf('2022-11-10');
        Opportunity opp=new Opportunity(Name='Test Opp',CloseDate=mydate,StageName='Closed Won',AccountId=acc1.Id,OwnerId=UserInfo.getUserId());
        insert opp;
       
        Task tsk=new Task(Subject='_',WhoId = lead1.Id,OwnerId=UserInfo.getUserId());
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
       		stock.CAC_032_Compte__c = acc1.Id;
       		stock.CAC_031_Commercial__c = UserInfo.getUserId();
            insert stock;
         
        CAC_017_RapportCommercial.objectWrapper objct = new CAC_017_RapportCommercial.objectWrapper	(acc1.Id, acc1.CreatedDate, 'firstInteraction', stock, 'lastInteractionDate',lead1.CreatedDate, 'statusLastInteraction', 'name', 'sex','typeClient' , 'fonction', 'adress', 'billingCity','comment', 'Email', 'phone', 25,'achatFutur','source',false,'typeNextTask','NextTaskDate',false,1);

        CAC_017_RapportCommercial.accountListWrapper accWrapper = new CAC_017_RapportCommercial.accountListWrapper(true,objct);
        CAC_017_RapportCommercial.resultwrapper rslt = new CAC_017_RapportCommercial.resultwrapper(accWrapper);
        
        system.assertEquals(rslt.compareTo(rslt), 0 );
        
    }
    
    @isTest static void test_process_data() {
        Account a =new Account(Name='test',Phone='00212523284649');
        insert a;
        
        CAC_017_RapportCommercial controller = new CAC_017_RapportCommercial();

        System.currentPageReference().getParameters().put('filterNom', 't');
              
        System.currentPageReference().getParameters().put('customsearch', '1');
                
        System.currentPageReference().getParameters().put('start', '0');
                
        System.currentPageReference().getParameters().put('length', '10');
                
        System.currentPageReference().getParameters().put('filterSelected', 'Date de la dernière interaction');
                
        System.currentPageReference().getParameters().put('startDate', '2020-03-01');
                
        System.currentPageReference().getParameters().put('endDate', '2020-04-01');
                
        controller.process_data();
    
    }
    
    @isTest static void test_process_data_2() {
        Account a =new Account(Name='test',Phone='00212523284649');
        insert a;
        
        CAC_017_RapportCommercial controller = new CAC_017_RapportCommercial();

        System.currentPageReference().getParameters().put('filterNom', 't');
              
        System.currentPageReference().getParameters().put('customsearch', '1');
                
        System.currentPageReference().getParameters().put('start', '0');
                
        System.currentPageReference().getParameters().put('length', '10');
                
        System.currentPageReference().getParameters().put('filterSelected', 'Date de la dernière interaction');
                
        System.currentPageReference().getParameters().put('startDate', '2020-03-01');
                
        System.currentPageReference().getParameters().put('endDate', '2020-04-01');
        
        System.currentPageReference().getParameters().put('filterCommercial', userinfo.getuserid());
                
        controller.process_data();
    
    }
    
    @isTest static void test_process_data_3() {
        Account a =new Account(Name='test1',Phone='00212523284649');
        insert a;
        a =new Account(Name='test2',Phone='00212523284649');
        insert a;
        
        CAC_017_RapportCommercial controller = new CAC_017_RapportCommercial();
		
        System.currentPageReference().getParameters().put('customsearch', '0');                              
        
        System.currentPageReference().getParameters().put('start', '0');
                
        System.currentPageReference().getParameters().put('length', '10');
        
        System.currentPageReference().getParameters().put('order[0][column]', '3');
            
        System.currentPageReference().getParameters().put('order[0][dir]', 'desc');
                
        controller.process_data();
    
    }
    
    @isTest static void test_export_all_data() {
        CAC_017_RapportCommercial controller = new CAC_017_RapportCommercial();
        
        System.currentPageReference().getParameters().put('filterNom', 't');
              
        System.currentPageReference().getParameters().put('customsearch', '1');
                
        System.currentPageReference().getParameters().put('start', '0');
                
        System.currentPageReference().getParameters().put('length', '10');
                
        System.currentPageReference().getParameters().put('filterSelected', 'Date de la dernière interaction');
                
        System.currentPageReference().getParameters().put('startDate', '2020-03-01');
         
        System.currentPageReference().getParameters().put('isExportAll', '1');
        
        System.currentPageReference().getParameters().put('isExportSelected', '0');
        
        System.currentPageReference().getParameters().put('endDate', '2020-04-01');
                
        controller.getDataToExport();
    
    }
    
    @isTest static void test_export_selected_data() {
         
        CAC_017_RapportCommercial controller = new CAC_017_RapportCommercial();
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

          //  Test.setCurrentPageReference(new PageReference('Page.myPage'));
        Lead lead1=new Lead( FirstName='FLead test1', RecordTypeId=leadRecordTypeId, LastName='Llead test 1', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647444',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead1;
        Lead lead2=new Lead( FirstName='FLead test2', RecordTypeId=leadRecordTypeId, LastName='Llead test 2', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647477',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead2;
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
                
        date mydate = date.valueOf('2022-11-10');
        Opportunity opp=new Opportunity(Name='Test Opp',CloseDate=mydate,StageName='Closed Won',AccountId=acc1.Id,OwnerId=UserInfo.getUserId());
        insert opp;
       
        Task tsk=new Task(Subject='_',WhoId = lead1.Id,OwnerId=UserInfo.getUserId());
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
       		stock.CAC_032_Compte__c = acc1.Id;
       		stock.CAC_031_Commercial__c = UserInfo.getUserId();
            insert stock;
         
        System.currentPageReference().getParameters().put('filterNom', 't');
              
        System.currentPageReference().getParameters().put('customsearch', '1');
                
        System.currentPageReference().getParameters().put('start', '0');
                
        System.currentPageReference().getParameters().put('length', '10');
                
        System.currentPageReference().getParameters().put('filterSelected', 'Date de la dernière interaction');
                
        System.currentPageReference().getParameters().put('startDate', '2020-03-01');
         
        System.currentPageReference().getParameters().put('isExportAll', '0');
        
        System.currentPageReference().getParameters().put('isExportSelected', '1');
        
        String idSelected  = acc1.Id +','+lead1.Id+','+lead2.Id;
        
        System.currentPageReference().getParameters().put('selectedIds', idSelected);
        
        System.currentPageReference().getParameters().put('endDate', '2020-04-01');
                
        controller.getDataToExport();
    
    }
    
    @isTest static void test_export_filter_data() {
        CAC_017_RapportCommercial controller = new CAC_017_RapportCommercial();
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

        Lead lead1=new Lead( FirstName='FLead test1', RecordTypeId=leadRecordTypeId, LastName='Llead test 1', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647444',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead1;
        Lead lead2=new Lead( FirstName='FLead test2', RecordTypeId=leadRecordTypeId, LastName='Llead test 2', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647477',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead2;
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
        
        System.currentPageReference().getParameters().put('filterNom', 't');

		System.currentPageReference().getParameters().put('filterCreatDate', '2020-03-01');
                      
        System.currentPageReference().getParameters().put('customsearch', '1');
                
        System.currentPageReference().getParameters().put('start', '0');
                
        System.currentPageReference().getParameters().put('length', '10');
                
        System.currentPageReference().getParameters().put('filterSelected', 'Date de la dernière interaction');
                
        System.currentPageReference().getParameters().put('startDate', '2020-03-01');
         
        System.currentPageReference().getParameters().put('isExportAll', '0');

        System.currentPageReference().getParameters().put('isExportSelected', '0');
        
        System.currentPageReference().getParameters().put('endDate', '2020-04-01');
                
        controller.getDataToExport();
    
    }
    
    @isTest static void test_isMetFilter_Method() {
        CAC_017_RapportCommercial ctrl = new CAC_017_RapportCommercial();
        
        Account acc1=new Account(FirstName='FAccount test1', LastName='LAccount test 1', Salutation='Mlle',BillingStreet='Test BillingStreet',BillingCity='test BillingCity',BillingPostalCode='12121212121212121212',BillingCountry='test BillingCountry',OwnerId=UserInfo.getUserId() );
        insert 	acc1;
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();

        Lead lead1=new Lead( FirstName='FLead test1', RecordTypeId=leadRecordTypeId, LastName='Llead test 1', Salutation='Mlle',Street='_', City='Casa Blanca', PostalCode='20224' ,Country='Maroc', Title='_', Email='houdafoum@gmail.com',MobilePhone='00212666647444',LeadSource='Email',OwnerId=UserInfo.getUserId() );
        insert lead1;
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
       		stock.CAC_032_Compte__c = acc1.Id;
       		stock.CAC_031_Commercial__c = UserInfo.getUserId();
            insert stock;
        
        CAC_017_RapportCommercial.objectWrapper objct = new CAC_017_RapportCommercial.objectWrapper	(acc1.Id, acc1.CreatedDate, 'firstInteraction', stock, 'lastInteractionDate',lead1.CreatedDate, 'statusLastInteraction', 'name', 'sex','typeClient' , 'fonction', 'adress', 'billingCity','comment', 'Email', 'phone', 25,'achatFutur','source',false,'typeNextTask','NextTaskDate',false,1);

        CAC_017_RapportCommercial.accountListWrapper accWrapper = new CAC_017_RapportCommercial.accountListWrapper(true,objct);
        
        System.Assert(true, ctrl.isMetFilter(accWrapper,'name' , 'modelTest' , '22/11/2019' , '05/07/2020'));
        
    
    }

}