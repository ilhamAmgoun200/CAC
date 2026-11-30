@isTest
public class CAC_001_TestEmailService {
     @TestSetup
    static void setup(){
        
        CAC_001_Zoning__c  zoning = new CAC_001_Zoning__c (Name='Rabat',CAC_002_isActive__c	=true, CAC_003_Region__c = 'Rabat', CAC_004_isCRC__c  = false );
        insert zoning;
        
        Case newTicket = new Case(CAC_002_Nom__c ='Test',CAC_005_Tech_RecordType_DeveloperName__c	='CAC_Particulier', SuppliedPhone = '+212654545454', Origin ='Email',CAC_009_is_web__c  = true, CAC_010_Tech_Region_Code__c = zoning.CAC_005_ZoneNumber__c);
        insert newTicket;
    }
    
   @isTest
    static void testSendEmailWithTemplate() {
        // Create test data
        //get email template
        EmailTemplate emailtemplate = [SELECT Id,Subject,Description,HtmlValue,
                                        DeveloperName,Body 
                                        FROM EmailTemplate 
                                        WHERE DeveloperName = :Label.EmailTemplateAffectation];
        Id emailTemplateId = emailtemplate.Id;
        String recipient = 'test@example.com';
        String ccAddress = 'cc@example.com';
        String senderName = 'Test Sender';
        Case targetObjectId = [SELECT Id, Owner.Email FROM Case LIMIT 1];

        // Create a list of EmailRequest instances
        List<CAC_001_EmailService.EmailRequest> emailRequests = new List<CAC_001_EmailService.EmailRequest>();
        CAC_001_EmailService.EmailRequest request = new CAC_001_EmailService.EmailRequest();
        request.emailTemplate = Label.EmailTemplateAffectation;
        request.ccAddress = ccAddress;
        
        request.ticket = targetObjectId;
        emailRequests.add(request);

        // Call the method
        Test.startTest();
        CAC_001_EmailService.notifyUsers(emailRequests);
        Test.stopTest();
    }
}