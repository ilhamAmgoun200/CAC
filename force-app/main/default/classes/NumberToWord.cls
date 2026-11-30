public class NumberToWord {  
    private static String result, frac, tranche, dec, cent, un, dix;
    private static Integer rang, virgule, lg;
    private static String traiter(String nombre) {
        nombre= nombre.replace(',', '.');
        nombre= nombre.replace(' ', '');
        if (nombre.substring(0,1)== '-')
            nombre= nombre.substring(1);
        virgule= nombre.indexOf('.');
        frac= '';
        if (virgule> -1) {
            frac= nombre.substring(virgule+ 1, ((nombre.length()- virgule)< 3? nombre.length(): virgule+ 3));
            nombre= nombre.substring(0, virgule);
        }
        while (frac.length()< 2)
            frac+= '0';
        if (nombre.length()> 18)
            nombre= '#Trop grand';
        else 
            try {
                //new BigDecimal(nombre+ '.'+ frac);
                Decimal test = Decimal.valueOf(nombre+ '.'+ frac);
                rang= ((nombre.length()+ 2)/ 3);
            }
        catch (Exception e) {
            nombre= '#Erreur';
        }
        return nombre;
    }
    
    
    //=============================================================================================================================
    
    public Static String convertToFr(String nombre, String devise, String sou){
        List<String> n1= new List<String> {'', ' Un', ' Deux', ' Trois', ' Quatre', ' Cinq', ' Six', ' Sept', ' Huit', ' Neuf', ' Dix', ' Onze', ' Douze', ' Treize', ' Quatorze', ' Quinze', ' Seize', ' Dix-sept', ' Dix-huit', ' Dix-neuf'};
            List<String> n70= new List<String>  {' Soixante et Onze', ' Soixante-Douze', ' Soixante-Treize', ' Soixante-Quatorze', ' Soixante-Quinze', ' Soixante-Seize', ' Soixante-Dix-sept', ' Soixante-Dix-huit', ' Soixante-Dix-neuf'};
                List<String> n90= new List<String> {' Quatre-vingt-Onze', ' Quatre-vingt-Douze', ' Quatre-vingt-Treize', ' Quatre-vingt-Quatorze', ' Quatre-vingt-Quinze', ' Quatre-vingt-Seize', ' Quatre-vingt-Dix-sept', ' Quatre-vingt-Dix-huit', ' Quatre-vingt-Dix-neuf'};
                    List<String> n10= new List<String> {'', ' Dix', ' Vingt', ' Trente', ' Quarante', ' Cinquante', ' Soixante', ' Soixante-Dix', ' Quatre-vingt', ' Quatre-vingt-Dix'};
                        List<String> n1000= new List<String> {'', ' Mille', ' Million', ' Milliard', ' Billion', ' Billiard'};
                            
                            List<integer> integers1_19 = new List<Integer>{1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19};
                                List<integer> integers71_79 = new List<Integer>{71, 72, 73, 74, 75, 76, 77, 78, 79};
                                    List<integer> integers91_99 = new List<Integer>{91, 92, 93, 94, 95, 96, 97, 98, 99};
                                        nombre= traiter(nombre);
        if ((nombre.equals('#Erreur'))||(nombre.equals('#Trop grand')))
            result= nombre;
        else {
            result= '';
            while (rang> 0)	{
                if (result== '') {
                    tranche= nombre.substring(0, ( math.mod(nombre.length()+ 2,3))+ 1);
                    while (tranche.length()< 3)
                        tranche= '0'+ tranche;
                }
                else
                    tranche= nombre.substring(nombre.length()- (rang* 3), nombre.length()- ((rang- 1)* 3));
                dec= tranche;
                dec= dec.substring(1, 3);
                if (dec.length()== 1) {
                    un= dec;
                    dix= '0';
                }
                else {
                    un= dec.substring(1);
                    dix= dec.substring(0, 1);
                }
                cent= tranche;
                cent= cent.substring(0, 1);
                if(integer.valueof(cent) == 1){
                    result+= ' Cent';
                }
                else if(integer.valueof(cent) != 0){
                    result+= n1[integer.valueof(cent)]+ ' Cent';
                }
                if(integer.valueof(dec) == 0){
                    if (!cent.equals('0'))
                        result+= n1000[rang- 1];
                }
                else if(integers1_19.contains(integer.valueof(dec))){
                    result+= n1[Integer.valueof(dec)]+ n1000[rang- 1];
                }
                else if(integers71_79.contains(Integer.valueof(dec))){
                    result+= n70[Integer.valueOf(un)- 1]+ n1000[rang- 1];
                }
                else if(integers91_99.contains(Integer.valueof(dec))){
                    result+= n90[Integer.valueOf(un)- 1]+ n1000[rang- 1];
                }
                else{
                    if ((!dix.equals('0'))&&(un.equals('1')))
                        result+= n10[Integer.valueof(dix)]+ ' et Un'+ n1000[rang- 1];
                    else
                        result+= n10[Integer.valueof(dix)]+ n1[Integer.valueof(un)]+ n1000[rang- 1];
                }
                rang--;
            }
            if (result.equals(''))
                result= ' Zero '+ devise+ ' et';
            else
                result+= ' '+ devise+ ' et';
            un = frac.substring(1,2);
            dix= frac.substring(0,1);
            if(Integer.valueof(frac) == 0){
                result+= ' Zero '+ sou;
            }
            else if(integers1_19.contains(Integer.valueof(frac))){
                result+= n1[Integer.valueof(frac)]+ ' '+ sou;
            }
            else if(integers71_79.contains(Integer.valueof(frac))){
                result+= n70[Integer.valueof(un)- 1]+ ' '+ sou;
            }
            else if(integers91_99.contains(Integer.valueof(frac))){
                result+= n90[Integer.valueof(un)- 1]+ ' '+ sou;
            }
            else{
                if ((!dix.equals('0'))&&(un.equals('1')))
                    result+= n10[Integer.valueof(dix)]+ ' et Un '+ sou;
                else
                    result+= n10[Integer.valueof(dix)]+ n1[Integer.valueof(un)]+ ' '+ sou;
            }
            
            result= result.substring(1);
        }
        
        return result;
    }
    
}