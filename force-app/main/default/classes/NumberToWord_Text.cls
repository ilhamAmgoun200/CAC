@isTest
public class NumberToWord_Text {
    
    Private Static testmethod void TestVonverter(){ 
    	String result = NumberToWord.convertToFr('400,50', 'DIRHAMS', 'Centimes');
        System.assertEquals(result, 'Quatre Cent DIRHAMS et Cinquante Centimes');
        result = NumberToWord.convertToFr('79', 'DIRHAMS', 'Centimes');
        result = NumberToWord.convertToFr('-7900000000000000000000000000000', 'DIRHAMS', 'Centimes'); 
    }

}