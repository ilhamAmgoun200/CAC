@isTest
public class BA004_CloturerDS_schedulable_test {
    
    /**/
    @IsTest(SeeAllData=true)
    static void test() {
        
			// Get Account Record Type
            Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CAC_Particulier').getRecordTypeId();
            
            // Create an Account
            Account acc = new Account(
                FirstName = 'Soukaina',
                LastName = 'El Abbasy',
                RecordTypeId = recordTypeId
            );        
        insert acc; 
        Dossier_Sinistre__c DS1 = new Dossier_Sinistre__c(Account__c = acc.id);
        insert DS1; 
        Dossier_Sinistre__c DS2 = new Dossier_Sinistre__c(Account__c = acc.id);
        insert DS2; 
        
        
        Test.startTest();
        
        // Schedule the test job
        String CRON_EXP = '0 0 0 3 9 ? 2025';
        String jobId = System.schedule('testBasicScheduledApex',
                                       CRON_EXP, 
                                       new BA004_CloturerDS_schedulable());

       
		        
        Test.stopTest();
        
        
    }
    
}