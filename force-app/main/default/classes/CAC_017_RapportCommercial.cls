public with sharing class CAC_017_RapportCommercial {

    public string dataTableJson {get;set;}
    public List<accountListWrapper> allData;
    public List<accountListWrapper> filtredData {get; set;}
    public List<accountListWrapper> dataToDownload {get; set;}
    public List<SelectOption> subordinatesOptions {get; set;}

    //To caculate Total rows
    @TestVisible
    private Integer totalAcc {get; set;}
    @TestVisible
    private Integer totalLeads {get; set;}
    @TestVisible
    private Id userOrSubordinates {get; set;}

    public CAC_017_RapportCommercial(){  
    }

    public void getDataToExport(){
        try{
            //-------------- Getting Params ----------------------------------------------------------//
            //Export
            Integer isExportAll = Integer.valueOf(ApexPages.currentPage().getParameters().get('isExportAll'));
            Integer isExportSelected = Integer.valueOf(ApexPages.currentPage().getParameters().get('isExportSelected'));
            
            //Filter
            String filterSelected = ApexPages.currentPage().getParameters().get('filterSelected');
            String startDate = ApexPages.currentPage().getParameters().get('startDate');
            String endDate = ApexPages.currentPage().getParameters().get('endDate');
            Integer customsearch = Integer.valueOf(ApexPages.currentPage().getParameters().get('customsearch'));
            String filterNom = ApexPages.currentPage().getParameters().get('filterNom');
            String filterModel = ApexPages.currentPage().getParameters().get('filterModel');
            String filterCreatDate = changeDateFormat(ApexPages.currentPage().getParameters().get('filterCreatDate'));
            String filterLastInter = changeDateFormat(ApexPages.currentPage().getParameters().get('filterLastInter'));
            String filterCommercial = ApexPages.currentPage().getParameters().get('filterCommercial');
            
            system.debug('*** getDataToExport->filterCommercial: ' + filterCommercial);
            
            //------------- Set User And subordinates ----------------------------------------------------------//
            setUserAndSuborinatesFormatted(filterCommercial);

            //------------- Getting rows according to export params ----------------------------------------------------------//
            if(isExportAll == 1){ 
                dataToDownload = fetchObjects(null, null,null,true); 
            }
            else if(isExportSelected == 1) { 
                dataToDownload = exportSelectedData(); 
            }
            //Export with filter
            else {
                if(customsearch== null || customsearch == 0){
                    allData = fetchObjects(null, null,null,true); 
                }
                else {

                    allData = fetchObjects(startDate, endDate,filterSelected,true); 
                }
                filtredData = new List<accountListWrapper>();
                //filter all data depending on filters if there is only one filter set
                if((filterNom == null || String.isEmpty(filterNom)) &&
                    (filterModel == null || String.isEmpty(filterModel)) && 
                    (filterCreatDate == null || String.isEmpty(filterCreatDate)) && 
                    (filterLastInter == null || String.isEmpty(filterLastInter))
                    ){
                        filtredData = allData;
                    }
                else{
                    for(Integer i = 0 ; i < allData.size() ; i++){ 
                        accountListWrapper element = allData.get(i);
                        if(isMetFilter(allData.get(i) , filterNom , filterModel , filterCreatDate , filterLastInter )) {
                            filtredData.add(element);
                        }    
                    }
                }
                dataToDownload = filtredData;
            }  
        }catch(Exception ex){ System.debug('Null Argument'); allData = fetchObjects(null, null,null,false);  }
    }
        
    public void process_data(){
        //-------------- Getting Params ----------------------------------------------------------//
        //Paging
        Integer start= Integer.valueOf(ApexPages.currentPage().getParameters().get('start'));
        Integer pagesize = Integer.valueOf(ApexPages.currentPage().getParameters().get('length'));
        
        //Filter
        String filterNom = ApexPages.currentPage().getParameters().get('filterNom');
        String filterModel = ApexPages.currentPage().getParameters().get('filterModel');
        String filterCreatDate = changeDateFormat(ApexPages.currentPage().getParameters().get('filterCreatDate'));
        String filterLastInter = changeDateFormat(ApexPages.currentPage().getParameters().get('filterLastInter'));
        String filterSelected = ApexPages.currentPage().getParameters().get('filterSelected');
        String startDate = ApexPages.currentPage().getParameters().get('startDate');
        String endDate = ApexPages.currentPage().getParameters().get('endDate');
        Integer customsearch = Integer.valueOf(ApexPages.currentPage().getParameters().get('customsearch'));
        String filterCommercial = ApexPages.currentPage().getParameters().get('filterCommercial');
        
        system.debug('*** process_data->filterCommercial: ' + filterCommercial);
        
        //Sorting
        String columnOrder = ApexPages.currentPage().getParameters().get('order[0][column]');
        String dirOrder = ApexPages.currentPage().getParameters().get('order[0][dir]');
        String OrderBy = 'createdDate';
        if(columnOrder == '2') OrderBy = 'name'; else if(columnOrder == '4') OrderBy = 'lastInterDate';
        
        //------------- Set User And subordinates ----------------------------------------------------------//
        setUserAndSuborinatesFormatted(filterCommercial);

        //-------------- Calculating All data related to currentUser----------------------------------------------------------//
        if(allData == null) {
            if(customsearch == 0){ startDate = null; endDate=null; filterSelected=null; }
            allData = fetchObjectsByCriteria(startDate, endDate,filterSelected,filterCommercial,false,OrderBy,dirOrder); 
        }
        else{
            System.debug('Here is your data ' + allData);
        }
        //-------------- Filtring All Data ----------------------------------------------------------//
        filtredData = new List<accountListWrapper>();
        //If no filter applied return all data 
        if((filterNom == null || String.isEmpty(filterNom)) &&
            (filterModel == null || String.isEmpty(filterModel)) && 
            (filterCreatDate == null || String.isEmpty(filterCreatDate)) && 
            (filterLastInter == null || String.isEmpty(filterLastInter))
            ){
            filtredData = allData;
        }
        else{
            for(Integer i = 0 ; i < allData.size() ; i++){ 
                accountListWrapper element = allData.get(i);
                if(isMetFilter(allData.get(i) , filterNom , filterModel , filterCreatDate , filterLastInter )) {
                    filtredData.add(element);
                }    
            }
        }
        
        //-------------- Return requested records according to paging params ----------------------------------------------------------// 
        List<accountListWrapper> dataToReturn = new List<accountListWrapper>();
        Integer lastIndex = (start + pagesize > filtredData.size()) ? filtredData.size() : start + pagesize;
        for(Integer i = start ; i < lastIndex ; i++){
            dataToReturn.add(filtredData.get(i));
        }
        
        //here we use dataTabWrapper as wrapper that ajax can understand 
        //totalAcc and totalLeads are static vars that are set when calling fetchObjectsByName
        dataTabWrapper result = new dataTabWrapper(dataToReturn , totalAcc+totalLeads , filtredData.size());
        
        //print results
        dataTableJson = JSON.serialize(result);
    }
    
    //Get list of current user + his subordinates
    public void getSubordinates(){
        List<User> subordinatesList = [Select Id, name , IsActive from User where ManagerId = :userinfo.getuserid() OR Id = :userinfo.getuserid()];
        List<SelectOption> options = new List<SelectOption>();
        for(User user : subordinatesList){
            if(! user.IsActive){
                options.add(new SelectOption(user.Id,user.Name +'  '+ Label.RC_Inactif));
            }
            else if(user.Id == userinfo.getuserid()){
                options.add(new SelectOption(user.Id,user.Name +'  '+ Label.RC_Moi));
            }
            else{
                options.add(new SelectOption(user.Id,user.Name));
            }
        }
        subordinatesOptions = options;
    }

    //Set List of current user and his subordinates Ids
    @TestVisible
    private void setUserAndSuborinatesFormatted(String filterCommercial){
        if(String.isEmpty(filterCommercial)){
            userOrSubordinates = userinfo.getuserid();
        }
        else{
            userOrSubordinates = (Id) filterCommercial;
        }
    }

    
    private static List<Id> getFormattedIds(List<SObject> objs){
        List<Id> ids = new List<Id>();
        for(SObject obj : objs){
            ids.add(obj.Id);
        }
        return ids;
    }

    //Filtring accountListWrapper element met any of selected filter = contains string value ignoring cases
    @TestVisible
    private Boolean isMetFilter(accountListWrapper element , String filterNom , String filterModel ,  String filterCreatDate , String filterLastInter ){
        Boolean isfilterName = false; Boolean isfilterModel = false; Boolean isfilterCreatDate = false; Boolean isfilterLastInter = false;
        if(!String.isEmpty(filterNom)){if(element.objAccount.name.containsIgnoreCase(filterNom)) isfilterName=true;} else{isfilterName=true;}
        if(!String.isEmpty(filterModel)){if(element.objAccount.futurModelSS.containsIgnoreCase(filterModel)) isfilterModel=true;} else{isfilterModel=true;}
        if(!String.isEmpty(filterCreatDate)){if(element.objAccount.firstInteractionSS.containsIgnoreCase(filterCreatDate)) isfilterCreatDate=true;} else{isfilterCreatDate=true;}
        if(!String.isEmpty(filterLastInter)){if(element.objAccount.lastInterDateSS.containsIgnoreCase(filterLastInter)) isfilterLastInter=true;} else{isfilterLastInter=true;}
        return isfilterName & isfilterModel & isfilterCreatDate & isfilterLastInter;
    }

    //Changing string date from yyyy-mm-dd to dd/mm/yyyyy so that we can compare string to object values using String.Contains used in isMetFilter Method
    @TestVisible
    private String changeDateFormat(String dateToConvert){
        if(String.isEmpty(dateToConvert)) return '';
        else{
            Date dateConverted = Date.valueOf(dateToConvert);
            System.debug('>>>> ' + dateConverted.format());
            return dateConverted.format();
        }
    }
    
    //Getting selectedIds param that contains selected ids comma seperated , converting to List and calling getSelectedRows
    @TestVisible
    private List<accountListWrapper> exportSelectedData(){
        String IdString = ApexPages.currentPage().getParameters().get('selectedIds');
        system.debug('exportSelectedData: '+IdString);
        List<String> Ids = IdString.split(',');
        
        List<accountListWrapper> selectedRows = getSelectedRows(Ids);
        return selectedRows;
    }

    //Getting ids passed in param list of records 
    @TestVisible
    private List<accountListWrapper> getSelectedRows(List<String> ids){
        Integer ps = Integer.valueOf(Label.RC_ForExport)/2;
        List<accountListWrapper> finalList = new List<accountListWrapper>();
        List<resultwrapper> rsltList = new List <resultwrapper>();
        //getting accout and lead rows
        List<accountListWrapper> lstobjectListWrapper = fetchAccountWrapper(ps, null,  null,null, ids);
        List<accountListWrapper> lstobjectListLead = fetchLeadWrapper(ps, null,  null,null, ids);
        lstobjectListWrapper.addAll(lstobjectListLead);
        return lstobjectListWrapper;
    }

    //Getting list of records account and leads considering some filter values and sorting settings
    @TestVisible
    private List<accountListWrapper> fetchObjectsByCriteria(String fromdate, String todate,String selectedV,String filterCommercial , Boolean forExp,String sortBy, String sortDir) {            Integer ps = forExp == false ? Integer.valueOf(Label.RC_page_size)/2 : Integer.valueOf(Label.RC_ForExport)/2; //used to limit query returned rows        
        List<accountListWrapper> finalList = new List<accountListWrapper>();
        List<resultwrapperWithOrderOption> rsltList = new List <resultwrapperWithOrderOption>();
        //getting account and lead rows
        List<accountListWrapper> lstobjectListWrapper = fetchAccountWrapper(ps, fromdate,  todate,selectedV,null);
        List<accountListWrapper> lstobjectListLead = fetchLeadWrapper(ps, fromdate,  todate,selectedV,null);    
        lstobjectListWrapper.addAll(lstobjectListLead);
        //Using resultwrapperWithOrderOption to sort
        for(accountListWrapper acc : lstobjectListWrapper){
            rsltList.add( new resultwrapperWithOrderOption (acc , sortBy , sortDir ));
        }      
        rsltList.sort();
        //return sorted results
        for(resultwrapperWithOrderOption rslt : rsltList){
            finalList.add(rslt.objAccountlist);
        }              
        return finalList;
    }

    //FROM LAST VERSION
    @TestVisible
    private List<accountListWrapper> fetchObjects(String fromdate, String todate,String selectedV,Boolean forExp) {            
        Integer ps = forExp == false ? Integer.valueOf(Label.RC_page_size)/2 : Integer.valueOf(Label.RC_ForExport)/2;
        List<accountListWrapper> finalList = new List<accountListWrapper>();
        List<resultwrapper> rsltList = new List <resultwrapper>();
        List<accountListWrapper> lstobjectListWrapper = fetchAccountWrapper(ps, fromdate,  todate,selectedV ,null);
        List<accountListWrapper> lstobjectListLead = fetchLeadWrapper(ps, fromdate,  todate,selectedV,null);
        lstobjectListWrapper.addAll(lstobjectListLead);
        for(accountListWrapper acc : lstobjectListWrapper){
            rsltList.add( new resultwrapper (acc));
        }      
        rsltList.sort();
        for(resultwrapper rslt : rsltList){
            finalList.add(rslt.objAccountlist);
        }              
        return finalList;
    }

    //FROM LAST VERSION    
    @TestVisible
    private List<accountListWrapper> fetchAccountWrapper(Integer ps, String fromdate, String todate,String selectedV , List<String> selectedIds) {
        
        List<accountListWrapper> lstobjectListWrapper = new List<accountListWrapper>();
        String statusLastInteraction = '-';
        String name;
        String phone;
        String Email;
        Integer nbrChassis = 0;
        Integer nbrChassReserve = 0;
        String achatFutur;
        Opportunity lastOpp;
        CAC_003_Stock__c lastStock;
        Task lastTask;
        Datetime lastInteractionDate;
        Datetime firstInteractionDate;
        //String lastInteractionName;
        Datetime nextTask;
        String typeNextTask;
        Boolean essai = false; 
        String description;
        String sex;
        String adress = '';
        String fonction = '';
        String source = '';
        String BillingCity = '';
        
        
        List<Account> accounts;
        if(selectedIds != null) { 
            accounts = [SELECT Id,Name, CreatedDate, LastModifiedDate, CAC_010_Modele_d_interet__c, FirstName, LastName, Salutation, RecordType.Name,BillingAddress, BillingStreet, BillingCity,IsPersonAccount, BillingPostalCode, BillingCountry, PersonTitle, PersonEmail,CAC_030_Email__c,Phone, PersonMobilePhone, Description, PersonLeadSource,
                                    (SELECT Id,Name, AccountId, StageName, LastModifiedDate, CAC_004_Marque__c, CAC_138_Marque__c, Nombre_de_Test_Drive__c, Description,CreatedDate FROM Opportunities WHERE OwnerId = :userOrSubordinates Order By LastModifiedDate DESC),
                                    (SELECT Id,Name,CreatedDate, CAC_032_Compte__c, CAC_097_Etat__c, LastModifiedDate,CAC_031_Commercial__c,CAC_029_Commentaire__c FROM Stock__r WHERE CAC_031_Commercial__c = :userOrSubordinates Order By LastModifiedDate DESC),
                                    (SELECT Id,CreatedDate, WhatId, Subject, LastModifiedDate, ActivityDate, Description, CallDisposition, Status FROM Tasks WHERE OwnerId = :userOrSubordinates Order By LastModifiedDate DESC)
                                    FROM Account
                                    WHERE (Id in :selectedIds)
                                    LIMIT :ps];
            
            System.debug('account size '+accounts.size());
        
        }
        else{
            // get current user accounts 
            Set<Id> accIds = CAC_018_RapportCommercialHelper.AccountsIds(userOrSubordinates);
            Set<Id> accIdss = new Set<Id>();
            
            //NO LIMIT
            List<Account> accList = [SELECT Id,Name, CreatedDate, LastModifiedDate, CAC_010_Modele_d_interet__c, FirstName, LastName, Salutation, RecordType.Name,BillingAddress, BillingStreet, BillingCity,IsPersonAccount, BillingPostalCode, BillingCountry, PersonTitle, PersonEmail,CAC_030_Email__c,Phone, PersonMobilePhone, Description, PersonLeadSource from Account WHERE OwnerId = :userOrSubordinates  limit 50000 ];
            for(Account acc : accList){
                
                accIdss.add(acc.Id);
            }
                    
            accounts = [SELECT Id,Name, CreatedDate, LastModifiedDate, CAC_010_Modele_d_interet__c, FirstName, LastName, Salutation, RecordType.Name,BillingAddress, BillingStreet, BillingCity,IsPersonAccount, BillingPostalCode, BillingCountry, PersonTitle, PersonEmail,CAC_030_Email__c,Phone, PersonMobilePhone, Description, PersonLeadSource,owner.name,
                                        (SELECT Id,Name, AccountId, StageName, LastModifiedDate, CAC_004_Marque__c, CAC_138_Marque__c, Nombre_de_Test_Drive__c, Description,CreatedDate FROM Opportunities WHERE OwnerId = :userOrSubordinates Order By LastModifiedDate DESC),
                                        (SELECT Id,Name,CreatedDate, CAC_032_Compte__c, CAC_097_Etat__c, LastModifiedDate,CAC_031_Commercial__c,CAC_029_Commentaire__c FROM Stock__r WHERE CAC_031_Commercial__c = :userOrSubordinates Order By LastModifiedDate DESC),
                                        (SELECT Id,CreatedDate, WhatId, Subject, LastModifiedDate, ActivityDate, Description, CallDisposition, Status FROM Tasks WHERE OwnerId = :userOrSubordinates Order By LastModifiedDate DESC)
                                        FROM Account
                                        WHERE (Id in :accIds OR Id in :accIdss)
                                        LIMIT :ps];
            totalAcc = accounts.size(); 
        }
        
        Set<Id> OppStockIds = new Set<Id>();

        Date StartD = (fromdate != null && fromdate.trim() != '') ? Date.valueOf(fromdate.trim()) : null;
        Date EndD = (todate != null && todate.trim() != '') ?  Date.valueOf(todate.trim()).addDays(1) : null;

            
        if(accounts.size() > 0) { 
            
            for(Account acc : accounts ){
                if(!(acc.Opportunities).isEmpty()) {
                    
                    for(Opportunity opp : acc.Opportunities){
                        
                        OppStockIds.add(opp.id);
                        
                    }
                }
                
                    if(!(acc.Stock__r).isEmpty()){
                    
                    for(CAC_003_Stock__c stock : acc.Stock__r){
                        
                        OppStockIds.add(stock.id);
                        
                    }
                    }
                
            }
            //NO LIMIT
            List<Task> restTasks = [SELECT Id, WhatId, Subject, LastModifiedDate, Description, CallDisposition, ActivityDate,CreatedDate,Status FROM Task where WhatId in :OppStockIds Order By LastModifiedDate DESC  limit 50000];
            Map<id, Task> TasksByWhatId = new Map<Id, Task>();
            
            for(Task task : restTasks){
                TasksByWhatId.put(task.WhatId, task );
                system.debug('task : ' + task.id );
            }
            
            List<Task> accountTasks;
            for(Account acc : accounts) {
                
                system.debug('ICI acc : ' + acc);
                lastOpp = null;
                lastStock = null ;
                lastTask = (acc.Tasks != null && acc.Tasks.size() > 0)  ? acc.Tasks[0] : null; 
                description = '';
                //statusLastInteraction = '-';
                nbrChassis = 0;
                nbrChassReserve = 0;
                typeNextTask = '';
                nextTask = null;
                essai = false; 
                adress = '';
                
                if((acc.RecordType.Name).contains('Particulier')){
                    
                    if(acc.FirstName == null) acc.FirstName = '';
                    if(acc.LastName == null) acc.LastName = '';
                    name = acc.FirstName+' '+acc.LastName;
                    if(acc.PersonEmail != null){Email = acc.PersonEmail;} else{Email = '';}
                    phone = ''; sex = '';
                    if(acc.PersonMobilePhone != null )  phone = acc.PersonMobilePhone;
                    if(acc.Salutation != null) sex = acc.Salutation;
                    if(acc.PersonLeadSource != null)source = acc.PersonLeadSource;
                    if(acc.PersonTitle != null){fonction = acc.PersonTitle;} else {fonction = '';}
                    
                } 
                else if((acc.RecordType.Name).contains('Professionnel')) {
                    
                    name = acc.Name;
                    if(acc.CAC_030_Email__c != null){Email = acc.CAC_030_Email__c;} else{Email = '';}
                    if(acc.Phone != null){phone = acc.Phone;} else {phone = '';}
                    sex = '';   
                    fonction = '';
                    source = '';
                }
                if(acc.BillingStreet != NULL) adress += acc.BillingStreet +' ';
                if(acc.BillingCity != NULL) adress += acc.BillingCity +' ';
                if(acc.BillingPostalCode != NULL) adress += acc.BillingPostalCode +' ';
                if(acc.BillingCountry != NULL) adress += acc.BillingCountry;
                
                    accountTasks = acc.Tasks != null ? acc.Tasks : new List<Task>();
                
                // GET LAST MODIFIED RECORD : ESSAI & next interaction 
                system.debug('SIZE BEFORE : ' + acc.id +' : ' + acc.Tasks.size());
                if(!(acc.Opportunities).isEmpty()) {
                    
                    lastOpp = acc.Opportunities[0];   
                    system.debug('lastOpp : ' + lastOpp);
                    if(acc.Opportunities[0].Nombre_de_Test_Drive__c != 0 && acc.Opportunities[0].Nombre_de_Test_Drive__c != NULL) essai = true;
                    
                    for(Opportunity opp : acc.Opportunities){
                        system.debug('asksByWhatId : ' + TasksByWhatId.containsKey(opp.id) + ' IDS : ' + TasksByWhatId.get(opp.id));
                        if(TasksByWhatId.containsKey(opp.id)){
                            accountTasks.add(TasksByWhatId.get(opp.id)); 
                        } 
                    }
                }
                if(!(acc.Stock__r).isEmpty()){
                    
                    lastStock = acc.Stock__r[0];
                    system.debug('lastStock : ' + lastStock);
                    for(CAC_003_Stock__c stock : acc.Stock__r){
                        if(TasksByWhatId.containsKey(stock.id)) accountTasks.add(TasksByWhatId.get(stock.id));
                    }
                    
                } 
                system.debug('SIZE After : ' + acc.id +' : ' + acc.Tasks.size());
                                
                if(!accountTasks.isEmpty()) {
                    //system.debug('SIZE AFTER : ' + acc.Tasks);
                        system.debug('SIZE After : ' + acc.id +' : ' + acc.Tasks.size());
                    
    
                    Task nextT;
                    for(Task tache : accountTasks){
                        
                        system.debug('tache account subject' + tache.Subject + 'tache ActivityDate ' + tache.ActivityDate + 'tache status ' + tache.Status);
                        
                        if(tache.Status != 'Effectuée' && tache.ActivityDate >= system.today() && tache.ActivityDate != null && nextT == NULL) nextT = tache;
                        else if(tache.Status != 'Effectuée' && tache.ActivityDate >= system.today() && tache.ActivityDate != null && nextT != NULL && tache.ActivityDate > nextT.ActivityDate) nextT = tache;
                        else nextT = null;
                        system.debug('NextT in account **** ' + nextT);
                        
                        if(nextT != NULL){
                            System.debug('ici nextT not null on Account' + nextT);
                            nextTask = nextT.ActivityDate;
                            typeNextTask= nextT.Subject; 
                            system.debug('Here nextTask ** ' + nextTask);
                            system.debug('Here typeNextTask ** ' + typeNextTask);
                        }
                    
                        
                    }
                    
                    
                }   
                else {
                    
                    nextTask = null;
                    typeNextTask= '';
                    
                }
                // GET LAST INTERACTION + Status  
                sObject lastInteraction = getLastInteractionWithCC(lastOpp, lastStock, lastTask, acc);
                    
                system.debug('lastInteraction after calling method' + lastInteraction);
                
                if(lastInteraction != NULL) {
                                        
                    if(lastInteraction == lastOpp && !(acc.Opportunities).isEmpty()) 
                    {
                        //lastInteractionName = acc.Opportunities[0].Name;
                        statusLastInteraction = acc.Opportunities[0].StageName;
                        lastInteractionDate = acc.Opportunities[0].LastModifiedDate;
                        
                        if(acc.Opportunities[0].Description != null){
                            
                            description = acc.Opportunities[0].Description;
                        }
                        else{
                            
                            description = '';
                        }
                        
                        
                    }
                    else if(lastInteraction == lastStock && !(acc.Stock__r).isEmpty())
                    {
                        //lastInteractionName = acc.Stock__r[0].Name;
                        statusLastInteraction = acc.Stock__r[0].CAC_097_Etat__c;
                        lastInteractionDate = acc.Stock__r[0].LastModifiedDate;
                        if(acc.Stock__r[0].CAC_029_Commentaire__c != null){
                            
                            description = acc.Stock__r[0].CAC_029_Commentaire__c;
                        }
                        else{
                            
                            description = '';
                        }
                        
                        
                    }
                    else if(lastInteraction == lastTask && !(acc.Tasks).isEmpty())
                    {
                        //lastInteractionName = acc.Tasks[0].Subject;
                        statusLastInteraction = acc.Tasks[0].Subject;
                        lastInteractionDate = acc.Tasks[0].LastModifiedDate;
                        if(acc.Tasks[0].Description != null && acc.Tasks[0].CallDisposition != null){
                            
                            description = acc.Tasks[0].Description +'\n'+acc.Tasks[0].CallDisposition ;
                        }
                        else{
                            
                            description = '';
                        }
                        
                        
                        
                    } 
                    else if(lastInteraction == acc)
                    {

                        //lastInteractionName = acc.Name;
                        lastInteractionDate = acc.LastModifiedDate;
                        
                        if(acc.description != null){
                            
                            description = acc.description;
                        }
                        else{
                            
                            description = '';
                        }
                        
                        if(acc.CreatedDate.Time().minute() == acc.LastModifiedDate.Time().minute()){
                            
                            statusLastInteraction = 'Création';
                            
                        }else {
                            
                            statusLastInteraction = 'Modification';
                        }
                        
                    } 
                }
                
                //system.debug('******* lastInteraction *********' + lastInteraction); 
                
                // Nombre de stocks livrés
                if((acc.Stock__r).size() > 0){
                    for(CAC_003_Stock__c st : acc.Stock__r) {
                        if(st.CAC_097_Etat__c == 'Livré') nbrChassis++;
                    }
                }
                
                // Nombre de stocks reservé
                if((acc.Stock__r).size() > 0){
                    for(CAC_003_Stock__c st : acc.Stock__r) {
                        if(st.CAC_097_Etat__c == 'Réservé') nbrChassReserve++;
                    }
                }
                
                // GET MODELE FUTUR
                if(!(acc.Opportunities).isEmpty() && acc.Opportunities[0].CAC_004_Marque__c != NULL) achatFutur = acc.Opportunities[0].CAC_004_Marque__c;
                else if(!(acc.Opportunities).isEmpty() && acc.Opportunities[0].CAC_138_Marque__c != NULL) achatFutur = acc.Opportunities[0].CAC_138_Marque__c;
                else achatFutur = '';
                
                
                
                firstInteractionDate = acc.CreatedDate;
                if(acc.BillingCity != null && acc.BillingCity != ''){BillingCity = acc.BillingCity;}else{ BillingCity = '';}
                
                
                objectWrapper objWrap;
                if(StartD == null|| EndD == null){
                    
                    system.debug('Constructor Acc nextTask' + nextTask);
                    objWrap = new objectWrapper(acc.Id, firstInteractionDate,firstInteractionDate.format('dd/MM/YYYY'), lastInteraction, lastInteractionDate.format('dd/MM/YYYY'),lastInteractionDate, statusLastInteraction, name, sex, acc.RecordType.Name, fonction, adress, BillingCity,description, Email, phone, nbrChassis,achatFutur,source,essai,typeNextTask,(nextTask != null ?(nextTask.format('dd/MM/YYYY')) : ''),false,nbrChassReserve);
                    
                    lstobjectListWrapper.add(new accountListWrapper(false,objWrap));
                    
                }else if(lastInteractionDate > StartD  && lastInteractionDate < EndD && selectedV == Label.DatelastInteraction){
                    
                    
                    objWrap = new objectWrapper(acc.Id, firstInteractionDate,firstInteractionDate.format('dd/MM/YYYY'), lastInteraction, lastInteractionDate.format('dd/MM/YYYY'),lastInteractionDate, statusLastInteraction, name, sex, acc.RecordType.Name, fonction, adress, BillingCity,description, Email, phone, nbrChassis,achatFutur,source,essai,typeNextTask,(nextTask != null ?(nextTask.format('dd/MM/YYYY')) : ''),false,nbrChassReserve);
                    system.debug('------------------Acc objWrap if not null && lastinteraction ---------- : ' + objWrap);
                    lstobjectListWrapper.add(new accountListWrapper(false,objWrap));

                    
                }else if(acc.CreatedDate > StartD  && acc.CreatedDate < EndD && selectedV == Label.DatefirstInteraction){
                    
                    objWrap = new objectWrapper(acc.Id, firstInteractionDate,firstInteractionDate.format('dd/MM/YYYY'), lastInteraction, lastInteractionDate.format('dd/MM/YYYY'),lastInteractionDate, statusLastInteraction, name, sex, acc.RecordType.Name, fonction, adress,BillingCity,description, Email, phone, nbrChassis,achatFutur,source,essai,typeNextTask,(nextTask != null ?(nextTask.format('dd/MM/YYYY')) : ''),false,nbrChassReserve);
                    system.debug('------------------Acc.CreatedDate && firstinteraction : ---------- : ' + objWrap);
                    lstobjectListWrapper.add(new accountListWrapper(false,objWrap));
                    
                }
                else if(nextTask != null && nextTask >= StartD  && nextTask < EndD && selectedV == Label.Dateprochainetache){
                    
                    system.debug('## nextTask Account here : ' + nextTask + ' compare to StartDate : '+ StartD);
                    objWrap = new objectWrapper(acc.Id, firstInteractionDate,firstInteractionDate.format('dd/MM/YYYY'), lastInteraction, lastInteractionDate.format('dd/MM/YYYY'),lastInteractionDate, statusLastInteraction, name, sex, acc.RecordType.Name, fonction, adress,BillingCity,description, Email, phone, nbrChassis,achatFutur,source,essai,typeNextTask,(nextTask != null ?(nextTask.format('dd/MM/YYYY')) : ''),false,nbrChassReserve);
                    system.debug('------------------Acc.CreatedDate && prochainetache: ---------- : ' + objWrap);
                    lstobjectListWrapper.add(new accountListWrapper(false,objWrap));
                    
                }
        
            } 
            
            
        }
        return lstobjectListWrapper;
    }
    
    //FROM LAST VERSION
    @TestVisible
    private List<accountListWrapper> fetchLeadWrapper(Integer ps, String fromdate , String todate, String selectedV , List<String> selectedIds) {     
        
        List<accountListWrapper> lstobjectListWrapper = new List<accountListWrapper>();
        String statusLastInteraction = '-';
        Integer nbrChassis = 0;
        String achatFutur;
        Opportunity lastOpp;
        Account account;
        CAC_003_Stock__c lastStock;
        Task lastTask;
        sObject lastInteractionWithCC;
        String lastInteractionName;
        String description;
        String name;
        DateTime nextTask;
        String typeNextTask;
        DateTime lastInteractionDate;
        DateTime firstInteractionDate;
        String fonction = '';
        String city = '';
        String Email;
        String phone;
        
        //Date StartD = fromdate!= null ? Date.parse(fromdate) : null;
        //Date EndD =todate != null ?  Date.parse(todate) : null;
        
        //optimisation (parse -> valueOf)
        Date StartD = (fromdate != null && fromdate.trim() != '' ) ? Date.valueOf(fromdate.trim()) : null;
        Date EndD = (todate != null && todate.trim() != '' ) ?  Date.valueOf(todate.trim()).addDays(1) : null;
        
        system.debug('StartD on lead' + StartD);
        system.debug('EndD on lead' + EndD);
        List<Lead> LeadsCC;
        if(selectedIds != null) {
            LeadsCC = [SELECT Id,Name, CreatedDate, LastModifiedDate, FirstName, LastName, Salutation, Street, City, PostalCode ,Country, Address,CAC_017_Marque_d_interet__c,RecordType.Name, CAC_034_Statut_de_qualification__c, Title, Email, Phone, Description, LeadSource, (SELECT Id, WhatId, Subject, LastModifiedDate, Description, CallDisposition, ActivityDate,CreatedDate,Status FROM Tasks Order By LastModifiedDate DESC)
                                FROM Lead
                                WHERE IsConverted = false AND (id in :selectedIds) 
                                LIMIT :ps]; 
        }
        else{
            Set <Id> LeadIds = CAC_018_RapportCommercialHelper.LeadsIds(userOrSubordinates);
            Set <Id> LeadIdss = new Set <Id>();
                //NO LIMIT        
            List<Lead> Leads = [SELECT Id,Name, CreatedDate, LastModifiedDate, FirstName, LastName, Salutation, Street, City, PostalCode ,Country, Address,CAC_017_Marque_d_interet__c,RecordType.Name, CAC_034_Statut_de_qualification__c, Title, Email, Phone, Description, LeadSource FROM Lead
                                where OwnerId = :userOrSubordinates  limit 50000];
            
            for(Lead l :Leads){
                
                LeadIdss.add(l.id);
            }
            LeadsCC = [SELECT Id,Name, CreatedDate, LastModifiedDate, FirstName, LastName, Salutation, Street, City, PostalCode ,Country, Address,CAC_017_Marque_d_interet__c,RecordType.Name, CAC_034_Statut_de_qualification__c, Title, Email, Phone, Description, LeadSource, (SELECT Id, WhatId, Subject, LastModifiedDate, Description, CallDisposition, ActivityDate,CreatedDate,Status,owner.name FROM Tasks Order By LastModifiedDate DESC)
                                    FROM Lead
                                    WHERE IsConverted = false AND (id in :LeadIds OR id in :LeadIdss) 
                                    LIMIT :ps]; 
            totalLeads = LeadsCC.size(); 
        }
        
        if(!LeadsCC.isEmpty()){
                        
            for(Lead piste : LeadsCC) {
                statusLastInteraction = '-';
                    nbrChassis = 0;
                nextTask = null;
                typeNextTask = ' ';
        
                //GET LEAD FULL NAME
                if(piste.FirstName == null ) piste.FirstName = '';
                if(piste.LastName == null ) piste.LastName = '';
                name = piste.FirstName + ' '+piste.LastName;
                // GET LEAD GENDRE    
                String sex = '';
                if(piste.Salutation!=null) sex = piste.Salutation;
                //String adress = String.valueof(piste.Address);
                String adress = '';
                if(piste.Street != NULL) adress += piste.Street +' ';
                if(piste.City != NULL) adress += piste.City +' ';
                if(piste.PostalCode != NULL) adress += piste.PostalCode +' ';
                if(piste.Country != NULL) adress += piste.Country;
                
                // GET LAST MODIFIED RECORD : LAST INTERACTION 
                    if(!(piste.Tasks).isEmpty() && piste.LastModifiedDate < piste.Tasks[0].LastModifiedDate){
                    lastInteractionWithCC = piste.Tasks[0];
                    lastInteractionDate = piste.Tasks[0].LastModifiedDate;
                    
                } else {
                    lastInteractionWithCC = piste; 
                    lastInteractionDate = piste.LastModifiedDate;
                }
                
                if(!(piste.Tasks).isEmpty()) {
            
                    Task nextT;
                    for(Task tache : piste.Tasks){                      
                        
                        
                        if(tache.Status != 'Effectuée' && tache.ActivityDate >= System.today() && tache.ActivityDate != null && nextT == NULL) nextT = tache;
                        else if(tache.Status != 'Effectuée' && tache.ActivityDate >= System.today() && tache.ActivityDate != null && nextT != NULL && tache.ActivityDate > nextT.ActivityDate) nextT = tache;
                        else nextT = null;
                        
                        if(nextT != NULL){
                            system.debug('ici NextT not null on lead ' + nextT);
                            nextTask = nextT.ActivityDate;
                            typeNextTask= nextT.Subject;
                        
                        }
                    
                    }
                    
                }
                else {
                    nextTask = null;
                    typeNextTask= '';
                    
                }
                
                if(lastInteractionWithCC == piste) 
                {
                    
                    
                    lastInteractionName = piste.Name;                   
                    if(piste.Description != null){
                        
                        description = piste.Description;
                    }else{
                        
                        description = '';
                    }
                    
                    if(piste.CAC_034_Statut_de_qualification__c != null){
                        
                        statusLastInteraction = piste.CAC_034_Statut_de_qualification__c;
                    }
                    
                    else if(piste.CAC_034_Statut_de_qualification__c == null  && piste.CreatedDate.Time().minute() == piste.LastModifiedDate.Time().minute() && piste.CreatedDate.Time().hour() == piste.LastModifiedDate.Time().hour() ){
                            
                            statusLastInteraction = 'Création';
                            
                    }else {
                        statusLastInteraction = 'Modification';
                    }
                    
                }
                else if(lastInteractionWithCC == piste.Tasks[0])
                {
                    lastInteractionName = piste.Tasks[0].Subject;
                    statusLastInteraction = piste.Tasks[0].Subject;
                    if(piste.Tasks[0].Description != null && piste.Tasks[0].CallDisposition != null){
                        
                        description = piste.Tasks[0].Description +'\n'+piste.Tasks[0].CallDisposition ;
                    }else{
                            description = '';   
                    }
                    
                }
                
                // GET NEXT TASK (NOT CLOSED)
                // Status != 'Effectuée'
                
                // GET MODELE FUTUR
                if(piste.CAC_017_Marque_d_interet__c != null && piste.CAC_017_Marque_d_interet__c != ''){achatFutur = piste.CAC_017_Marque_d_interet__c;}else{achatFutur = '';}
                
                firstInteractionDate = piste.CreatedDate;
                
                if(piste.Title != null && piste.Title != ''){fonction = piste.Title;}else{ fonction = '';}
                if(piste.City != null && piste.City != ''){city = piste.City;} else{city = '';}
                if(piste.Email != null && piste.Email != ''){Email = piste.Email;} else{Email = '';}
                if(piste.Phone != null && piste.Phone != ''){phone = piste.Phone;} else{phone = '';}
                
                objectWrapper objWrap;
                
                if(StartD == null|| EndD == null){
                    
                    objWrap = new objectWrapper(piste.Id, firstInteractionDate,firstInteractionDate.format('dd/MM/YYYY'), lastInteractionWithCC, lastInteractionDate.format('dd/MM/YYYY'),lastInteractionDate, statusLastInteraction, name, sex, piste.RecordType.Name,fonction, adress, city,description, Email, phone, 0, achatFutur, piste.LeadSource, false,typeNextTask, (nextTask != null ?(nextTask.format('dd/MM/YYYY')) : ''), true, 0);
                        system.debug('------------------Lead objWrap if null---------- : ' + objWrap);
                    lstobjectListWrapper.add(new accountListWrapper(false,objWrap));
                    
                }else if(lastInteractionDate > StartD && lastInteractionDate < EndD && selectedV == Label.DatelastInteraction){
                    
                    objWrap = new objectWrapper(piste.Id, firstInteractionDate,firstInteractionDate.format('dd/MM/YYYY'), lastInteractionWithCC, lastInteractionDate.format('dd/MM/YYYY'),lastInteractionDate, statusLastInteraction, name, sex, piste.RecordType.Name,fonction, adress,city,description, Email, phone, 0, achatFutur, piste.LeadSource, false,typeNextTask, (nextTask != null ?(nextTask.format('dd/MM/YYYY')) : ''), true, 0);
                        system.debug('------------------Lead objWrap if not null---------- : ' + objWrap); 
                    lstobjectListWrapper.add(new accountListWrapper(false,objWrap));
                    
                } else if (piste.CreatedDate > StartD && piste.CreatedDate < EndD && selectedV == Label.DatefirstInteraction){
                    
                    objWrap = new objectWrapper(piste.Id, firstInteractionDate,firstInteractionDate.format('dd/MM/YYYY'), lastInteractionWithCC, lastInteractionDate.format('dd/MM/YYYY'),lastInteractionDate, statusLastInteraction, name, sex, piste.RecordType.Name, fonction, adress, city,description, piste.Email, piste.Phone, 0, achatFutur, piste.LeadSource, false,typeNextTask, (nextTask != null ?(nextTask.format('dd/MM/YYYY')) : ''), true, 0);
                        system.debug('------------------Lead objWrap if not null---------- : ' + objWrap); 
                    lstobjectListWrapper.add(new accountListWrapper(false,objWrap));
                    
                }else if(nextTask != null && nextTask >= StartD  && nextTask < EndD && selectedV == Label.Dateprochainetache){
                    
                    system.debug('### nextTask lead : ' + nextTask + 'compare to StartDate : '+ StartD);
                    
                    objWrap = new objectWrapper(piste.Id, firstInteractionDate,firstInteractionDate.format('dd/MM/YYYY'), lastInteractionWithCC, lastInteractionDate.format('dd/MM/YYYY'),lastInteractionDate, statusLastInteraction, name, sex, piste.RecordType.Name, fonction, adress, city,description, piste.Email, piste.Phone, 0, achatFutur, piste.LeadSource, false,typeNextTask, (nextTask != null ?(nextTask.format('dd/MM/YYYY')) : ''), true, 0);
                    system.debug('------------------Acc.CreatedDate && prochainetache: ---------- : ' + objWrap);
                    lstobjectListWrapper.add(new accountListWrapper(false,objWrap));
                    
                }
                
                
                
            } 
        }
        
        return lstobjectListWrapper;
    }
    
    
    //FROM LAST VERSION
    @TestVisible
    private sObject getLastInteractionWithCC(Opportunity lastOpp, CAC_003_Stock__c lastStock, Task lastTask, Account account) {
        
        sObject lastInteraction;
        
        system.debug('here getLastInteractionWithCC');
        system.debug('getLastInteractionWithCC : lastOpp : ' + lastOpp);
        system.debug('getLastInteractionWithCC : lastStock : ' + lastStock);
        system.debug('getLastInteractionWithCC : lastTask : ' + lastTask);
        system.debug('getLastInteractionWithCC : account : ' + account);
        
            
        // CASE 1 : 4 NNULL ==> Compare 4
        if(lastOpp != NULL && lastStock != NULL && lastTask != NULL && account != NULL) { 
            if (lastOpp.lastModifiedDate >= lastStock.lastModifiedDate && lastOpp.lastModifiedDate >= lastTask.lastModifiedDate && lastOpp.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastOpp;
            else if (lastStock.lastModifiedDate >= lastOpp.lastModifiedDate && lastStock.lastModifiedDate >= lastTask.lastModifiedDate && lastStock.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastStock;
            else if (lastTask.lastModifiedDate >= lastOpp.lastModifiedDate && lastTask.lastModifiedDate >= lastStock.lastModifiedDate && lastTask.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastTask;
            else if (account.lastModifiedDate >= lastOpp.lastModifiedDate && account.lastModifiedDate >= lastStock.lastModifiedDate && account.lastModifiedDate >= lastTask.lastModifiedDate) lastInteraction = account;
            system.debug('lastInteraction case 1 : ' + lastInteraction);
        }
        
        // CASE 2 : Opp NULL ==> Compare 3
        if(lastOpp == NULL && lastStock != NULL && lastTask != NULL && account != NULL) {
            
            if (lastStock.lastModifiedDate >= lastTask.lastModifiedDate && lastStock.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastStock;
            else if (lastTask.lastModifiedDate >= lastStock.lastModifiedDate && lastTask.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastTask;
            else if (account.lastModifiedDate >= lastStock.lastModifiedDate && account.lastModifiedDate >= lastTask.lastModifiedDate) lastInteraction = account;
            system.debug('lastInteraction case 2 : ' + lastInteraction);
        }
        
        // CASE 3 : Stock NULL ==> Compare 3
        if(lastOpp != NULL && lastStock == NULL && lastTask != NULL && account != NULL) {
            
            if (lastOpp.lastModifiedDate >= lastTask.lastModifiedDate && lastOpp.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastOpp;
            else if(lastTask.lastModifiedDate >= lastOpp.lastModifiedDate && lastTask.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastTask;
            else if(account.lastModifiedDate >= lastOpp.lastModifiedDate && account.lastModifiedDate >= lastTask.lastModifiedDate) lastInteraction = account;
            system.debug('lastInteraction case 3 : ' + lastInteraction);
        }
        
        // CASE 5 : Account NULL ==> Compare 3
        if(lastOpp != NULL && lastStock != NULL && lastTask != NULL && account == NULL) {
            
            if (lastOpp.lastModifiedDate >= lastStock.lastModifiedDate && lastOpp.lastModifiedDate >= lastTask.lastModifiedDate) lastInteraction = lastOpp;
            else if(lastStock.lastModifiedDate >= lastOpp.lastModifiedDate && lastStock.lastModifiedDate >= lastTask.lastModifiedDate) lastInteraction = lastStock;
            else if(lastTask.lastModifiedDate >= lastOpp.lastModifiedDate && lastTask.lastModifiedDate >= lastStock.lastModifiedDate) lastInteraction = lastTask;
                system.debug('lastInteraction case 5 : ' + lastInteraction);
        }
        
        // CASE 6 : Task NULL ==> Compare 3
        if(lastOpp != NULL && lastStock != NULL && lastTask == NULL && account != NULL) {
            
            if (lastOpp.lastModifiedDate >= lastStock.lastModifiedDate && lastOpp.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastOpp;
            else if(lastStock.lastModifiedDate >= lastOpp.lastModifiedDate && lastStock.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastStock;
            else if(account.lastModifiedDate >= lastOpp.lastModifiedDate && account.lastModifiedDate >= lastStock.lastModifiedDate) lastInteraction = account;
            system.debug('lastInteraction case 6 : ' + lastInteraction);
        }
        
        // CASE 6 : Stock & Task NULL ==> Compare 2
        if(lastOpp != NULL && account != NULL && lastStock == NULL && lastTask == NULL) { 
            if(lastOpp.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastOpp;
            else if(account.lastModifiedDate >= lastOpp.lastModifiedDate) lastInteraction = account;
            system.debug('lastInteraction case 6 : ' + lastInteraction);
        }
        
        // CASE 7 : Account & Task NULL ==> Compare 2
        if(lastOpp != NULL && account == NULL && lastStock != NULL && lastTask == NULL) { 
            if(lastOpp.lastModifiedDate >= lastStock.lastModifiedDate) lastInteraction = lastOpp;
            else if(lastStock.lastModifiedDate >= lastOpp.lastModifiedDate) lastInteraction = lastStock;
            system.debug('lastInteraction case 7 : ' + lastInteraction);
        }
        
        // CASE 8 : Account & Stock NULL ==> Compare 2
        if(lastOpp != NULL && account == NULL && lastStock == NULL && lastTask != NULL) { 
            if(lastOpp.lastModifiedDate >= lastTask.lastModifiedDate) lastInteraction = lastOpp;
            else if(lastTask.lastModifiedDate >= lastOpp.lastModifiedDate) lastInteraction = lastTask;
            system.debug('lastInteraction case 8 : ' + lastInteraction);
        }
        
        // CASE 9 : Account & Opp NULL ==> Compare 2
        if(lastOpp == NULL && account == NULL && lastStock != NULL && lastTask != NULL) { 
            if(lastStock.lastModifiedDate >= lastTask.lastModifiedDate) lastInteraction = lastStock;
            else if(lastTask.lastModifiedDate >= lastStock.lastModifiedDate) lastInteraction = lastTask;
            system.debug('lastInteraction case 9 : ' + lastInteraction);
        }
        
        // CASE 10 : Task & Opp NULL ==> Compare 2
        if(lastOpp == NULL && account != NULL && lastStock != NULL && lastTask == NULL) { 
            if(lastStock.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastStock;
            else if(account.lastModifiedDate >= lastStock.lastModifiedDate) lastInteraction = account;
            system.debug('lastInteraction case 10 : ' + lastInteraction);
        }
        
        // CASE 11 : Stock & Opp NULL ==> Compare 2
        if(lastOpp == NULL && account != NULL && lastStock == NULL && lastTask != NULL) { 
            if(lastTask.lastModifiedDate >= account.lastModifiedDate) lastInteraction = lastTask;
            else if(account.lastModifiedDate >= lastTask.lastModifiedDate) lastInteraction = account;
            system.debug('lastInteraction case 11 : ' + lastInteraction);
        }
        
        // CASE 12 : Account & Stock & Task NULL ==> Compare 1
        if(lastOpp != NULL && account == NULL && lastStock == NULL && lastTask == NULL) { 
            lastInteraction = lastOpp;
            system.debug('lastInteraction case 12 : ' + lastInteraction);
        }
        
        // CASE 13 : Opp & Stock & Task NULL ==> Compare 1
        if(lastOpp == NULL && account != NULL && lastStock == NULL && lastTask == NULL) { 
            lastInteraction = account;
            system.debug('lastInteraction case 13 : ' + lastInteraction);
        }
        
        // CASE 14 : Opp & Account & Task NULL ==> Compare 1
        if(lastOpp == NULL && account == NULL && lastStock != NULL && lastTask == NULL) { 
            lastInteraction = lastStock;
            system.debug('lastInteraction case 14 : ' + lastInteraction);
        }
        
        // CASE 15 : Opp & Account & Stock NULL ==> Compare 1
        if(lastOpp == NULL && account == NULL && lastStock == NULL && lastTask != NULL) { 
            lastInteraction = lastTask;
            system.debug('lastInteraction case 15 : ' + lastInteraction);
        }
        return lastInteraction;
    }    
    
    /* WRAPPER CLASSES */

    @TestVisible
    private class resultwrapper implements Comparable {
        public accountListWrapper objAccountlist{get;set;}
        public resultwrapper(accountListWrapper objAccList) {
            objAccountlist = objAccList;
        }
        public Integer compareTo(Object compareTo) {
            resultwrapper compareToAcc = (resultwrapper)compareTo;        
            Integer returnValue = 0;
            if (objAccountlist.objAccount.firstInteraction > compareToAcc.objAccountlist.objAccount.firstInteraction) {
                // Set return value to a positive value.
                returnValue = -1;
            } else if (objAccountlist.objAccount.firstInteraction < compareToAcc.objAccountlist.objAccount.firstInteraction) {
                // Set return value to a negative value.
                returnValue = 1;
            }
            return returnValue;       
        }
    }

    //FROM LAST VERSION
    @TestVisible
    private class accountListWrapper {
        public boolean isChecked {get;set;}
        public  objectWrapper objAccount{get;set;}
        
        public accountListWrapper(boolean isChecked, objectWrapper objAccount){
            this.isChecked = isChecked;
            this.objAccount = objAccount;
        }
    }
        
    //Wrraper to provide sorting options
    @TestVisible
    private class resultwrapperWithOrderOption implements Comparable {
        public accountListWrapper objAccountlist {get;set;}
        public String sortBy {get; set;}
        public string sortDir {get; set;}
        public resultwrapperWithOrderOption(accountListWrapper objAccList, String sortBy, String sortDir ) {
            objAccountlist = objAccList;
            this.sortDir = sortDir;
            this.sortBy = sortBy;
        }
        public Integer compareTo(Object compareTo) {
            resultwrapperWithOrderOption compareToAcc = (resultwrapperWithOrderOption)compareTo; 
            if(sortBy == 'name'){ 
                System.debug( objAccountlist.objAccount.name + ' is compared to ' + compareToAcc.objAccountlist.objAccount.name );
                String valueTocompare = objAccountlist.objAccount.name.toUpperCase(); String valueToCompareWith = compareToAcc.objAccountlist.objAccount.name.toUpperCase();
                    Integer returnValue = 0;
                List<String> values = new List<String>();
                values.add(valueTocompare.deleteWhitespace()); values.add(valueToCompareWith.deleteWhitespace());values.sort();
                if(values.get(0) == valueTocompare.deleteWhitespace()) returnValue = 1; else returnValue = -1; 
                if(sortDir == 'asc') return returnValue; 
                else return returnValue*(-1);
            }
            else if(sortBy == 'lastInterDate'){
                Integer returnValue = 0;
                if (objAccountlist.objAccount.lastInterDate > compareToAcc.objAccountlist.objAccount.lastInterDate) {
                    // Set return value to a positive value.
                    returnValue = -1;
                } else if (objAccountlist.objAccount.lastInterDate < compareToAcc.objAccountlist.objAccount.lastInterDate) {
                    // Set return value to a negative value.
                    returnValue = 1;
                }
                if(sortDir == 'desc')  return returnValue;  else return returnValue*(-1);
            }
            else{
                Integer returnValue = 0;
                if (objAccountlist.objAccount.firstInteraction > compareToAcc.objAccountlist.objAccount.firstInteraction) {
                    // Set return value to a positive value.
                    returnValue = -1;
                } else if (objAccountlist.objAccount.firstInteraction < compareToAcc.objAccountlist.objAccount.firstInteraction) {
                    // Set return value to a negative value.
                    returnValue = 1;
                }
                if(sortDir == 'desc')  return returnValue;  else return returnValue*(-1);  
            }
        }    
    }
    
    //Wrapper passed to datatable
    @TestVisible
    private class dataTabWrapper {
        public List<accountListWrapper> data{get;set;}
        Integer recordsTotal {get; set;}
        Integer recordsFiltered {get; set;}
        public dataTabWrapper( List<accountListWrapper> data , Integer recordsTotal , Integer recordsFiltered){
            this.data = data;
            this.recordsTotal = recordsTotal;
            this.recordsFiltered = recordsFiltered;
        }
    }
    
    //FROM LAST VERSION
    @TestVisible
        private class objectWrapper {
        //For none string attribute we set 2 more attribute: 
        //attS used to set htmltag to be displayed in front : we need to do that for being able to track it via js/jquery 
        //attSS used to set the string value used in excel generation
        //For other attribute we use only two representation att -> htmlTag attSS -> String Value
        public String objectId {get; set;}
        public DateTime firstInteraction {get; set;}
        public String firstInteractionSS {get; set;}
        public sObject lastInteraction {get; set;}
        public DateTime lastInterDate {get; set;}
        public String lastInterDateSS {get; set;}
        public String statusLastInter {get; set;} 
        public String statusLastInterSS {get; set;}
        public String name {get; set;}
        public String sexSS {get; set;}
        public String typeClientSS {get; set;}
        public String fonctionSS {get; set;}
        public String adressSS {get; set;}
        public String billingCitySS {get; set;}
        public String emailSS {get; set;}
        public String phone {get; set;}
        public String phoneSS {get; set;}
        public String totalChassisSS {get; set;}    
        public String totalChassReserveSS {get; set;}
        public String futurModelSS {get; set;}
        public String sourceSS {get; set;}
        public String commentSS {get; set;}
        public String essaiSS {get; set;}
        public String nextTaskStatusSS {get; set;}
        public String nextTaskDateSS {get; set;}
        //optimisation
        //Used to display value with link in datatable
        public String nameUrl {get; set;}
        public String lastInteractionFullValue {get; set;}
        //Checkbox for selecting row in datatable
        public String checkbox {get; set;}
        public String commercial {get; set;}

        public objectWrapper(String objectId, DateTime firstInteraction, String firstInteractionS, sObject lastInteraction, String lastInterDateS,DateTime lastInterDate, String statusLastInter, String name, String sex, String typeClient, String fonction, String adress, String billingCity,String comment, String email, String phone, Integer totalChassis, String futurModel, String source, Boolean essai, String nextTaskStatus,String nextTaskDate, Boolean isLead,Integer totalChassReserve) {
            this.objectId = objectId;
            this.firstInteraction = firstInteraction;
            this.firstInteractionSS =  firstInteractionS+'';
            this.lastInteraction = lastInteraction;
            this.lastInterDateSS = lastInterDateS;
            this.lastInterDate = lastInterDate;
            this.statusLastInterSS =  statusLastInter;
            this.name = name;
            this.sexSS = sex;
            this.typeClientSS =  typeClient;
            this.fonctionSS =  fonction;
            this.adressSS =  adress;
            this.billingCitySS =  billingCity;
            this.emailSS =  email;
            this.phone = getHtmlTagForPhone(phone , objectId , 'phone');
            this.phoneSS =  phone;
            this.totalChassisSS =  totalChassis+'';
            this.futurModelSS = futurModel;
            this.sourceSS =  source;
            this.commentSS =  truncate(comment);
            this.essaiSS =  essai+'';
            this.nextTaskStatusSS =  nextTaskStatus;
            this.nextTaskDateSS =  nextTaskDate;
            this.totalChassReserveSS =  totalChassReserve+'';
            //Optimisation
            this.nameUrl = '<a href="/'+ objectId +'" target="_blank" id="name'+objectId+'"> '+ name +'</a>';                     
            this.lastInteractionFullValue = '<a href="/'+ lastInteraction.Id +'" target="_blank" id="lastInterDateS'+objectId+'"> '+ lastInterDateS +'</a>';  
            this.checkbox = '<form><input type="checkbox" id="'+ objectId +'" value="'+ objectId +'" onClick="selectRow(this);" class="custom-control-input"> </form>';      
        }  
        
        public String truncate(String comment){
            if(comment.length()>60){
                return comment.substring(0, 60);
            }
            return comment;
        }
        public String getHtmlTagForPhone(String value , String objectId , String prefix){
            if(value == null) value='';
            return '<a id="'+ prefix + '' + objectId + '" href = "tel:' + value + '">'+value+'</a>';
        }
            
    }  

   
    }