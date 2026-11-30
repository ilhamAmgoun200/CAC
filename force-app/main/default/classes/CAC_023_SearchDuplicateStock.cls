/**
* @File Name : CAC_023_SearchDuplicateStock.cls
* @Description :
* @Author : Soukaina el abbasy
* @Last Modified By :
* @Last Modified On : October 7, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 7, 2025 |   | Initial Version
**/

public without sharing class CAC_023_SearchDuplicateStock {
	

	@InvocableMethod
    public static List<ResultDuplicateWrapper> checkDuplicateStockBC(List<StockInfo> stockInfo) {
        
        // Get duplicate Stock
        List<CAC_003_Stock__c> listOfDuplicateStock = [
            SELECT Id
            FROM CAC_003_Stock__c
            WHERE BC_externe__c IN :stockInfo[0].listBCexterne and Id NOT IN :stockInfo[0].stockIds Limit 10
        ];
		List<ResultDuplicateWrapper> finalResult = new List<ResultDuplicateWrapper>();
		
		finalResult.add(new ResultDuplicateWrapper(listOfDuplicateStock));

        return finalResult;

    }



    public class StockInfo {
        @InvocableVariable(label='List of N° BC externe' required=true)
        public List<String> listBCexterne;

        @InvocableVariable(label='Current stock Id' )
        public List<Id> stockIds;
        
    } 

    public class ResultDuplicateWrapper {
        @InvocableVariable(label='Duplicate stock' )
        public List<CAC_003_Stock__c> duplicatestock;

        


        public ResultDuplicateWrapper(List<CAC_003_Stock__c> duplicatestock ){

            this.duplicatestock = duplicatestock;
        }

    } 
}