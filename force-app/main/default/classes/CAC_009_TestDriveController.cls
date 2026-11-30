public class CAC_009_TestDriveController {

    public CAC_020_Test_Drive__c testDrive{get;set;}
    public Product2 product{get;set;}
    public CAC_021_Impression__c logo {get;set;}
    
    // The extension constructor initializes the private member
    // variable mysObject by using the getRecord method from the standard
    // controller.
    public CAC_009_TestDriveController(ApexPages.StandardController stdController) {
        String id = System.currentPagereference().getParameters().get('id');
        testDrive = [
            Select ID,Name,
            CAC_004_Client__r.Name,
            CAC_015_Rendez_vous__c,
            CAC_013_Produit__c,
            CAC_011_Chassis__r.CAC_136_Numero_de_chassis__c,
            CreatedDate
            FROM CAC_020_Test_Drive__c WHERE id = :id limit 1];

        if(testDrive != null){
            List<Product2> products = [Select Id, CAC_030_marque__c from Product2 where Id = :testDrive.CAC_013_Produit__c];
            if(products.isEmpty()){
                ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,'Aucun produit séléctionnée');
                ApexPages.addMessage(myMsg);
                return;
            }
            product = products.get(0);
            logo = [ select id, CAC_003_Header__c, CAC_004_Footer__c, CAC_001_Cachet__c, CAC_002_ICE__c, CAC_005_Type__c, CAC_007_Succursale__c, CAC_008_Conditions_Generale_bon_commande__c,CAC_006_Marque__c,  Name from CAC_021_Impression__c  where CAC_006_Marque__c =:product.CAC_030_marque__c limit 1 ];
            system.debug('product.CAC_030_marque__c : ' + product.CAC_030_marque__c);
            system.debug('logo : ' + logo);
        }
    }
    
    public void init(){
        
        String id = System.currentPagereference().getParameters().get('id');
        List<CAC_020_Test_Drive__c> testDrives = [
            Select ID,Name,
            CAC_004_Client__r.Name,
            CAC_015_Rendez_vous__c, 
            test_drive_genere__c
            FROM CAC_020_Test_Drive__c WHERE id = :id];
        if(testDrives.size() > 0){
            testDrive = testDrives.get(0);
        } else {
            testDrive = null;
        }
    }
    
    public String getRecordName() {
        return 'Hello ' + (String)testDrive.get('name') + ' (' + (Id)testDrive.get('Id') + ')';
    }

    public PageReference savepdf()
    {
       
        PageReference pa = Page.CAC_004_TestDrive;
        pa.getParameters().put('id',(String)testDrive.Id);
        Blob body;
        
        //body = pa.getContentAsPdf();
        body = !Test.isRunningTest() ? pa.getContentAsPdf() : Blob.ValueOf('dummy text');
        Attachment attachment = new Attachment();
        attachment.ParentId = testDrive.Id ;
        attachment.name = 'Test Drive - ' + testDrive.CAC_004_Client__r.Name+' - '+ testDrive.CAC_011_Chassis__r.CAC_136_Numero_de_chassis__c +'.Pdf' ;
        attachment.IsPrivate = false;
        attachment.body = body ;
        insert attachment;
        testDrive.test_drive_genere__c = true;
        update testDrive;
        
        PageReference Pdf = NEW PageReference('/'+testDrive.Id);
        pdf.setredirect(TRUE);
        RETURN Pdf;
        
        
    }

    public PageReference Cancel()
    {
        PageReference Pdf = NEW PageReference('/'+testDrive.Id);
        pdf.setredirect(TRUE);
        RETURN Pdf;
    }

}