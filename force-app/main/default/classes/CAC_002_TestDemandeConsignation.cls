@isTest
public class CAC_002_TestDemandeConsignation {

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
                                        isActive=true
                                    );
        insert testUser;

        System.runAs(testUser){

            // Créer un Plafond de consignation
            CAC_016_Plafond_Consignation__c plafond=new CAC_016_Plafond_Consignation__c();
            plafond.CAC_003_Societe__c = 'Centrale Automobile Chérifienne';
            plafond.CAC_002_Nombre__c = 2;
            insert plafond;  

            // Créer un Produit
            Product2 produit = new Product2(Name='test',CAC_030_marque__c ='Audi',CAC_019_Modele__c ='Q8', isActive=true);
            insert produit;

            // Créer une Option
            CAC_004_Option__c option = new CAC_004_Option__c(CAC_006_Code_option__c = 'OP1',Name='Option 1',CAC_001_Produit__c = produit.Id, CAC_002_Prix_option__c = 10000, CAC_003_Option_supplementaire__c=true);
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
        } 
        
    }

    @isTest
    public static void testGetModeles() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            Test.startTest();
            CAC_002_DemandeConsignation.getModeles();
            Test.stopTest();
        }
    }

    @isTest
    public static void testGetProduits() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            Product2 produit = [select Id, CAC_019_Modele__c from Product2 limit 1];
            Test.startTest();
            CAC_002_DemandeConsignation.getProduits(produit.CAC_019_Modele__c);
            Test.stopTest();
        }
    }

    @isTest
    public static void testGetCouleursExterieures() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            Product2 produit = [select Id, CAC_019_Modele__c from Product2 limit 1];
            Test.startTest();
            CAC_002_DemandeConsignation.getCouleurs(produit.Id);
            Test.stopTest();
        }
    }

    @isTest
    public static void testGetGarnitures() {
        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            Product2 produit = [select Id, CAC_019_Modele__c from Product2 limit 1];
            Test.startTest();
            CAC_002_DemandeConsignation.getGarniture(produit.Id);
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
            CAC_002_DemandeConsignation.rechercher(produit.CAC_019_Modele__c, produit.Id, couleur.Id, garniture.Id );
            Test.stopTest();
        }
    }

    @isTest
    public static void testDemandeDeConsignation() {

        User testUser = [SELECT Id from User where UserName = 'testuser@nbs.net' limit 1 ];
        System.runAs(testUser){
            CAC_003_Stock__c stock = [select Id from CAC_003_Stock__c limit 1];
            Test.startTest();
            CAC_002_DemandeConsignation.demandeconsignation(stock.Id);
            Test.stopTest();
        }
    }


}