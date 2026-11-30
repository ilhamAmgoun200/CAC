@isTest
public class CAC_005_TestStockTriggerHelper {

  @TestSetup
  static void setup(){
    
  }

  @isTest
  public static void testBeforeInsertStock(){
      
    User adminUser = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true LIMIT 1];
    System.runAs(adminUser){
        
      Product2 produit = new Product2(Name='test',CAC_030_marque__c ='Audi',CAC_019_Modele__c ='A1');
      insert produit;

      CAC_004_Option__c option = new CAC_004_Option__c(CAC_006_Code_option__c = 'OP1',Name='Option 1',CAC_001_Produit__c = produit.Id, CAC_002_Prix_option__c = 10000, CAC_003_Option_supplementaire__c=true);
      insert option;

      CAC_006_Garniture__c garniture = new CAC_006_Garniture__c(Name='garniture test',CAC_003_Code__c = '11J',CAC_001_Produit__c = produit.Id);
      insert garniture;

      CAC_007_Couleur_exterieure__c couleur = new CAC_007_Couleur_exterieure__c(CAC_002_Prix__c=100,CAC_001_Produit__c=produit.Id,Name='Test',CAC_004_Code__c='VVF');
      insert couleur;

      CAC_003_Stock__c stock =new CAC_003_Stock__c();
      stock.CAC_190_Couleur_exterieure__c = couleur.Id;
      stock.CAC_189_Garniture__c = garniture.Id;
      stock.CAC_110_Localisation__c = 'Lalla Yacout';
      stock.CAC_141_N_commande_achat__c = '1234';
      stock.CAC_104_ID_Externe__c='123456';
      stock.CAC_159_Produit__c=produit.Id;
      stock.CAC_177_Statut_pr_paration__c='Soumis';
      stock.CAC_172_Site_Destination__c='Tizi Sarl';
      stock.CAC_025_Code_options__c='OP1';
      
        
      Test.startTest();
        Database.insert(stock);
      Test.stopTest();
    }  
  }

  @isTest
  public static void testBeforeUpdateStock(){
      
    User adminUser = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true LIMIT 1];
    System.runAs(adminUser){
        
      Product2 produit = new Product2(Name='test',CAC_030_marque__c ='Audi',CAC_019_Modele__c ='A1');
      insert produit;

      CAC_004_Option__c option = new CAC_004_Option__c(CAC_006_Code_option__c = 'OP1',Name='Option 1',CAC_001_Produit__c = produit.Id, CAC_002_Prix_option__c = 10000, CAC_003_Option_supplementaire__c=true);
      insert option;

      CAC_006_Garniture__c garniture = new CAC_006_Garniture__c(Name='garniture test',CAC_003_Code__c = '11J',CAC_001_Produit__c = produit.Id);
      insert garniture;

      CAC_007_Couleur_exterieure__c couleur = new CAC_007_Couleur_exterieure__c(CAC_002_Prix__c=100,CAC_001_Produit__c=produit.Id,Name='Test',CAC_004_Code__c='VVF');
      insert couleur;

      CAC_003_Stock__c stock =new CAC_003_Stock__c();
      stock.CAC_190_Couleur_exterieure__c = couleur.Id;
      stock.CAC_189_Garniture__c = garniture.Id;
      stock.CAC_110_Localisation__c = 'Lalla Yacout';
      stock.CAC_141_N_commande_achat__c = '1234';
      stock.CAC_104_ID_Externe__c='123456';
      stock.CAC_159_Produit__c=produit.Id;
      stock.CAC_177_Statut_pr_paration__c='Soumis';
      stock.CAC_172_Site_Destination__c='Tizi Sarl';
      insert stock;
      
      stock.CAC_025_Code_options__c='OP1'; 
      Test.startTest();
        Database.update(stock);
      Test.stopTest();
    }  
  }
  @isTest
  public static void testBeforeUpdateStockErrorMessage(){
      
    User cacProfil = [SELECT Id FROM User WHERE Profile.Name = 'CAC - Commercial' AND IsActive = true LIMIT 1];
    System.runAs(cacProfil){
        
      Product2 produit = new Product2(Name='test',CAC_030_marque__c ='Audi',CAC_019_Modele__c ='A1');
      insert produit;

      CAC_004_Option__c option = new CAC_004_Option__c(CAC_006_Code_option__c = 'OP1',Name='Option 1',CAC_001_Produit__c = produit.Id, CAC_002_Prix_option__c = 10000, CAC_003_Option_supplementaire__c=true);
      insert option;

      CAC_006_Garniture__c garniture = new CAC_006_Garniture__c(Name='garniture test',CAC_003_Code__c = '11J',CAC_001_Produit__c = produit.Id);
      insert garniture;

      CAC_007_Couleur_exterieure__c couleur = new CAC_007_Couleur_exterieure__c(CAC_002_Prix__c=100,CAC_001_Produit__c=produit.Id,Name='Test',CAC_004_Code__c='VVF');
      insert couleur;

      CAC_003_Stock__c stock =new CAC_003_Stock__c();
      stock.CAC_190_Couleur_exterieure__c = couleur.Id;
      stock.CAC_189_Garniture__c = garniture.Id;
      stock.CAC_110_Localisation__c = 'Lalla Yacout';
      stock.CAC_141_N_commande_achat__c = '1234';
      stock.CAC_104_ID_Externe__c='123456';
      stock.CAC_159_Produit__c=produit.Id;
      stock.CAC_177_Statut_pr_paration__c='Soumis';
      stock.CAC_172_Site_Destination__c='Tizi Sarl';
      stock.CAC_025_Code_options__c='OP1'; 
      stock.CAC_039_Date_d_enregistrement_Incadea__c = date.newinstance(2025,05,17); 
      insert stock;
      
      stock.CAC_025_Code_options__c = 'OP1;OP2;';
      Test.startTest();
        Database.update(stock);
      Test.stopTest();
    }  
  }

  @isTest
  public static void testAfterDeleteStock(){
      
    User adminUser = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true AND UserRole.Name ='Direction Générale' LIMIT 1];
    System.runAs(adminUser){
        
      Product2 produit = new Product2(Name='test',CAC_030_marque__c ='Audi',CAC_019_Modele__c ='A1');
      insert produit;

      CAC_004_Option__c option = new CAC_004_Option__c(CAC_006_Code_option__c = 'OP1',Name='Option 1',CAC_001_Produit__c = produit.Id, CAC_002_Prix_option__c = 10000, CAC_003_Option_supplementaire__c=true);
      insert option;

      CAC_006_Garniture__c garniture = new CAC_006_Garniture__c(Name='garniture test',CAC_003_Code__c = '11J',CAC_001_Produit__c = produit.Id);
      insert garniture;

      CAC_007_Couleur_exterieure__c couleur = new CAC_007_Couleur_exterieure__c(CAC_002_Prix__c=100,CAC_001_Produit__c=produit.Id,Name='Test',CAC_004_Code__c='VVF');
      insert couleur;

      Id professionnelRT = Schema.sObjectType.Account.getRecordTypeInfosByName().get('Professionnel').getRecordTypeId();
      Account compte = new Account (Name='Soukaina el abbasy', RecordTypeId = professionnelRT );
      insert compte;

      Opportunity opp = new Opportunity(Name='test opp ', AccountId = compte.Id, StageName ='Prospection', CloseDate = date.newinstance(2025,05,17) );
      insert opp;

      CAC_003_Stock__c stock =new CAC_003_Stock__c();
      stock.CAC_190_Couleur_exterieure__c = couleur.Id;
      stock.CAC_189_Garniture__c = garniture.Id;
      stock.CAC_110_Localisation__c = 'Lalla Yacout';
      stock.CAC_141_N_commande_achat__c = '1234';
      stock.CAC_104_ID_Externe__c='123456';
      stock.CAC_159_Produit__c=produit.Id;
      stock.CAC_177_Statut_pr_paration__c='Soumis';
      stock.CAC_172_Site_Destination__c='Tizi Sarl';
      stock.CAC_025_Code_options__c='OP1';
      stock.CAC_031_Commercial__c = adminUser.Id;
      stock.CAC_143_Opportunite__c = opp.Id;  
      insert stock;
      
      Test.startTest();
        Database.delete(stock);
      Test.stopTest();
    }  
  }


}