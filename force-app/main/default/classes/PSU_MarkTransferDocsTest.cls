/*************************************************************************** 
 * @description       Testing PSU_MarkTransferDocs batch class to handle updating 
 * 					  PSU_Is_Transfer_Doc__c field to true 
 * @author            Huron (Dru Luce-Edwards)
 * @date              1/14/2025 
 * @version           1.0 
 * @lastModifiedBy    Thom Clark
 * @lastModifiedDate  May 28, 2025 
 * @updates           Added header to class describing it's function.
 * 					  Updated test data to reflect required LL - Source code value
 * 					  on Batch record.
 * Change Log 
 * Change Made 										Date			Author 
 * Added header										5/28/2025		Thom Clark
 * Updated test data to reflect required 
 * LL - Source code value on Batch record			5/28/2025		Thom Clark
 **************************************************************************/ 
@isTest
public without sharing class PSU_MarkTransferDocsTest {
    
    @TestSetup
    static void setupData(){
        PSU_Financial_Document__c fd = new PSU_Financial_Document__c(
            Name = 'TestFD1',
            PSU_Financial_Document_Number_Unique__c = 'TestFD1'
        );
        insert fd;
        Account acc = new Account(
                Name = 'Test Account'
        );
        insert acc;
        PSU_LL_Source_Code__c llsc = new PSU_LL_Source_Code__c (
        	PSU_Active__c = True,
            Name = 'DG',
            PSU_Source_Code_Type__c = 'Gift'
        );
        insert llsc;
        User testUser = new User(
        	LastName = 'Test',
            IsActive  = True,
            Username = 'test-ext@psu.edu.staging',
            Email = 'test@test.edu',
            Alias = 'test', 
            TimeZoneSidKey = 'America/New_York', 
            LocaleSidKey = 'en_US', 
            EmailEncodingKey = 'UTF-8', 
            ProfileId = '00e8b000002JU4A', 
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;
        AQB__Batch__c batch = new AQB__Batch__c(
			PSU_LL_Source_Code__c = llsc.Id,
            AQB__BatchDate__c = Date.Today(),
            AQB__BatchType__c = 'Gifts/Pledges',
            AQB__User__c = testUser.Id,
            AQB__PaymentControlAmount__c = 1.00,
            AQB__ConditionalPledgeControlAmount__c = 1.00,
            AQB__PledgeControlAmount__c = 1.00
        );
        //System.debug(llsc.id);
        insert batch;
        System.debug(batch);
        AQB__Gift__c gift = new AQB__Gift__c(
            AQB__Account__c = acc.Id,
            AQB__Date__c = Date.today()
        );
        insert gift;
        AQB__Transaction__c trans = new AQB__Transaction__c(
            PSU_Transfer_Status__c = 'Success',
            AQB__Gift__c = gift.Id,
            AQB__Account__c = acc.Id,
            AQB__Batch__c = batch.Id
        );
        insert trans;
        trans.PSU_Transfer_Financial_Document__c = fd.Name;
        update trans;
    }

    @isTest
    private static void testPSU_MarkTransferDocs() {
        PSU_MarkTransferDocs testBatch = new PSU_MarkTransferDocs();
        testBatch.startDate = Date.today().addDays(-1);
        Test.startTest();
            Database.executeBatch(testBatch);
        Test.stopTest();
    }
}