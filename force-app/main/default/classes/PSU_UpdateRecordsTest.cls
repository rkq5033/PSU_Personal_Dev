/*************************************************************************** 
* @description       Testing PSU_UpdateRecords batch class to handle updating 
* 					  PSU_Pending_Transfer_Financial_Document__c = '0'
* @author            Huron (Caitlin Kawaguchi)
* @date              12/02/2024 
* @version           1.0 
* @lastModifiedBy    Stefania DeArment
* @lastModifiedDate  May 29, 2025 
* @updates           Added header to class describing it's function.
* 					  Updated test data to reflect required LL - Source code value
* 					  on Batch record. 
* Change Log 
* Change Made 										Date			Author 
* Added header										5/29/2025		Stefania DeArment
* Updated test data to reflect required 
* LL - Source code value on Batch record			5/29/2025		Stefania DeArment
**************************************************************************/

@isTest
public without sharing class PSU_UpdateRecordsTest {
    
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
        insert batch;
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
        trans.PSU_Pending_Transfer_Financial_Document__c = null;
        update trans;
    }

    @isTest
    private static void testPSU_UpdateRecords() {
        PSU_UpdateRecords testBatch = new PSU_UpdateRecords();
        Test.startTest();
            Database.executeBatch(testBatch);
        Test.stopTest();
    }
}