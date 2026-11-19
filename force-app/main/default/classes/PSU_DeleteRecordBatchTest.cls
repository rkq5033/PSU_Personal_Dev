@isTest
public without sharing class PSU_DeleteRecordBatchTest {
    
    @TestSetup
    static void setupData(){
        Account acc = new Account(
                Name = 'Test Account'
        );
        insert acc;
    }

    @isTest
    private static void testPSU_DeleteRecordsBatch() {
        PSU_DeleteRecordsBatch testBatch = new PSU_DeleteRecordsBatch();
        testBatch.query = 'SELECT Id FROM Account LIMIT 200';
        Test.startTest();
            Database.executeBatch(testBatch);
        Test.stopTest();
    }
}