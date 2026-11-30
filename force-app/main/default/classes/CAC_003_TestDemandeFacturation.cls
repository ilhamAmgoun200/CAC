@isTest
public with sharing class CAC_003_TestDemandeFacturation {

    @TestSetup
    static void setup(){

        // get System Admin Profile Id
        Id pSystemAdminId = [Select Id, Name from Profile where Name = 'System Administrator' Or Name = 'Administrateur système'].Id;
        // Créer un utilisateur de test
        User testUser = new User (Username= 'testuser@nbs.net',
                                        LastName= 'LastName',
                                        FirstName= 'firstName',
                                        Email= 'elabbasysoukaina@gmail.com',
                                        Alias= 'alias',
                                        CommunityNickname= 'nickuserinterface',
                                        TimeZoneSidKey='Europe/Paris',  
                                        LocaleSidKey='fr_FR_EURO',
                                        EmailEncodingKey='ISO-8859-1',
                                        ProfileId = pSystemAdminId ,
                                        LanguageLocaleKey='fr',
                                        CAC_010_By_Pass_VR__c=true,
                                        CAC_005_Type__c='Importateur',
                                        Phone='00212615204741',
                                        CAC_001_Societe__c='Centrale Automobile Chérifienne',
                                        CAC_008_Succursale__c='ADV',
                                        CAC_006_Marque__c='Audi; Skoda;',
                                        isActive=true,
                                        CAC_012_Categorie_concessionnaire__c = 'A'
                                    );
        insert testUser;

        System.runAs(testUser){

            // Créer un Produit
            Product2 produit = new Product2(Name='test',CAC_030_marque__c ='Audi',CAC_019_Modele__c ='Q8', isActive=true);
            insert produit;

            // Créer une Option
            CAC_004_Option__c option = new CAC_004_Option__c(CAC_006_Code_option__c = 'OP1',Name='Option x',CAC_001_Produit__c = produit.Id, CAC_002_Prix_option__c = 10000, CAC_003_Option_supplementaire__c=true);
            insert option;

            // Créer une Garniture
            CAC_006_Garniture__c garniture = new CAC_006_Garniture__c(Name='garniture test',CAC_003_Code__c = '11J',CAC_001_Produit__c = produit.Id);
            insert garniture;

            // Créer une Couleur extérieure
            CAC_007_Couleur_exterieure__c couleur = new CAC_007_Couleur_exterieure__c(CAC_002_Prix__c=100,CAC_001_Produit__c=produit.Id,Name='Test',CAC_004_Code__c='VVF');
            insert couleur;

            // Créer un Stock
            CAC_003_Stock__c stock =new CAC_003_Stock__c();
            stock.CAC_190_Couleur_exterieure__c = couleur.Id;
            stock.CAC_189_Garniture__c = garniture.Id;
            stock.CAC_110_Localisation__c = 'Dépôt central';
            stock.CAC_141_N_commande_achat__c = '1234';
            stock.CAC_104_ID_Externe__c='123456';
            stock.CAC_159_Produit__c=produit.Id;
            stock.CAC_177_Statut_pr_paration__c='Soumis';
            stock.CAC_172_Site_Destination__c='Tizi Sarl';
            stock.CAC_025_Code_options__c='OP1'; 
            stock.CAC_039_Date_d_enregistrement_Incadea__c = date.newinstance(2025,05,17); 
            stock.CAC_191_Concession__c ='Centrale Automobile Chérifienne';
            stock.CAC_098_Etat_concessionnaire_Succursale__c ='';
            stock.CAC_068_Date_d_entree_en_stock__c =Date.Today();
            insert stock;   
            
            // Créer un prix concessionnaire
            CAC_017_Prix_concessionnaires__c p = new CAC_017_Prix_concessionnaires__c (
                CAC_002_Prix__c = 12000, 
                CAC_003_Produit__c = produit.Id,
                CAC_001_Categorie_de_concession__c = testUser.CAC_012_Categorie_concessionnaire__c
            );
            insert p;
        } 
        
    }
    
    @isTest
    public static void testGetModeles() {
        
        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            Test.startTest();
            CAC_003_DemandeFacturation.getModeles();
            Test.stopTest();
        }
    }
    
    @isTest
    public static void testGetProduits() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            Product2 produit = [select Id, CAC_019_Modele__c from Product2 limit 1];
            Test.startTest();
            CAC_003_DemandeFacturation.getProduits(produit.CAC_019_Modele__c);
            Test.stopTest();
        }
    }
    
    @isTest
    public static void testGetCouleursExterieures() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            Product2 produit = [select Id, CAC_019_Modele__c from Product2 limit 1];
            Test.startTest();
            CAC_003_DemandeFacturation.getCouleurs(produit.Id);
            Test.stopTest();
        }
    }
    
    @isTest
    public static void testGetGarnitures() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            Product2 produit = [select Id, CAC_019_Modele__c from Product2 limit 1];
            Test.startTest();
            CAC_003_DemandeFacturation.getGarnitures(produit.Id);
            Test.stopTest();
        }
    }
    
    @isTest
    public static void testRechercher() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            Product2 produit = [select Id, CAC_019_Modele__c from Product2 limit 1];
            CAC_007_Couleur_exterieure__c couleur = [select Id from CAC_007_Couleur_exterieure__c limit 1];
            CAC_006_Garniture__c garniture = [select Id from CAC_006_Garniture__c limit 1];

            Test.startTest();
            CAC_003_DemandeFacturation.rechercher(produit.CAC_019_Modele__c, produit.Id, couleur.Id, garniture.Id );
            Test.stopTest();
        }
    }
    
    @isTest
    public static void testDemandeDeFacturation() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            CAC_003_Stock__c stock = [select Id from CAC_003_Stock__c limit 1];

            Test.startTest();
            CAC_003_DemandeFacturation.demandefacturation(stock.Id,'RE52443625','TZE5252653',true,'Chèque','Stock','2',12000,10000,22000);
            Test.stopTest();
        }
    }

    @isTest
    public static void testGetPrixConcessionnaire() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            CAC_003_Stock__c stock = [select Id from CAC_003_Stock__c limit 1];

            Test.startTest();
            CAC_003_DemandeFacturation.getPrixConcessionnaire(stock.Id);
            Test.stopTest();
        }
    }
    
    @isTest
    public static void testSelectProduct() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            Test.startTest();
            CAC_003_DemandeFacturation.selectproduit();
            Test.stopTest();
        }
    }
}