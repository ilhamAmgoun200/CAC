/**
* @File Name : CAC_021_TestFieldMergeUtil.cls
* @Description :
* @Author : Soukaina el abbasy
* @Last Modified By : March 24, 2025
* @Last Modified On : March 24, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | March 24, 2025 |   | Initial Version
**/

@IsTest
private  class CAC_021_TestFieldMergeUtil {

    @IsTest
	static public void testUtil() {

		Contact newContact = new Contact(FirstName = 'Ben', LastName = 'Edwards', Email = 'ben@edwards.nz');
		insert newContact;

		// Define the template with correct merge field syntax
		String myTemplate = 'Hey {!FirstName}, your email address is {!Email} and account name is {!FirstName}';

		// Create a FieldMergeRequest instance
		CAC_021_FieldMergeUtil.FieldMergeRequest request = new CAC_021_FieldMergeUtil.FieldMergeRequest();
		request.stringsToMerge = myTemplate;
		request.recordIds = newContact.Id;

		// Call the method and get the result
		List<String> results = CAC_021_FieldMergeUtil.replaceMergeFieldsForFlow(new List<CAC_021_FieldMergeUtil.FieldMergeRequest>{request});

		// Validate the output
		System.assertEquals(1, results.size());
		System.assertEquals('Hey Ben, your email address is ben@edwards.nz and account name is Ben', results[0]);
	}


}