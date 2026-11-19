@isTest
private class PSU_PendingCoATxStatusUpdaterTest {
    @TestSetup
    static void setupTestData() {
        AQB__LLChartofAccounts__c coa = new AQB__LLChartofAccounts__c(
            Name = 'Pending CoA', 
            AQB__Active__c = true,
            PSU_Fund_Code__c = 'Education (CE)',
            PSU_Unit_Code__c = 'Education (EDU)',
        	PSU_Pending_Account_Transfer_Status__c = 'Initiate Transfer');
        insert coa;
        
        PSU_LL_Source_Code__c sc = new PSU_LL_Source_Code__c(
        	Name = 'CC',
            //TCLARK - 4.2.2025
            PSU_Source_Code_Type__c = 'Corrections',
            PSU_Move_Through_Accounting__c = true
        );
        insert sc;

        Account acc = new Account(
                Name = 'Test Account');
        insert acc;

        AQB__Batch__c batch = new AQB__Batch__c(
        	PSU_LL_Source_Code__c = sc.Id,
            //TCLARK - 4.2.2025
        	AQB__BatchType__c = 'Gift/Pledge Corrections'
        	);
        insert batch;

        AQB__Gift__c gift = new AQB__Gift__c(
            AQB__Account__c = acc.Id,
            AQB__Date__c = Date.today());
        insert gift;
        
        AQB__Transaction__c successTxn = new AQB__Transaction__c(
            AQB__ChartofAccounts__c = coa.Id, 
            PSU_Transfer_Status__c = 'Success',
            AQB__Gift__c = gift.Id,
            AQB__Account__c = acc.Id,
            AQB__Batch__c = batch.Id,
        	AQB__Type__c = 'Payment',
            AQB__Amount__c = 50);
        AQB__Transaction__c failTxn = new AQB__Transaction__c(
            AQB__ChartofAccounts__c = coa.Id, 
            PSU_Transfer_Status__c = 'Fail',
            AQB__Gift__c = gift.Id,
            AQB__Account__c = acc.Id,
            AQB__Batch__c = batch.Id,
        	AQB__Type__c = 'Payment',
            AQB__Amount__c = 100);
        insert new List<AQB__Transaction__c>{successTxn, failTxn};
    }

	@IsTest
    static void testBatchFail() {
        Test.startTest();
        PSU_PendingCoATxStatusUpdater pcoatsu = new PSU_PendingCoATxStatusUpdater();
        Database.executeBatch(pcoatsu);
        Test.stopTest();
        
        AQB__LLChartofAccounts__c updatedCoA = [SELECT Id, PSU_Pending_Account_Transfer_Status__c FROM AQB__LLChartofAccounts__c];
        System.assertEquals('Transfer Error', updatedCoA.PSU_Pending_Account_Transfer_Status__c);
    }

    
	@IsTest
    static void testBatchSuccess() {
        AQB__Transaction__c failTxn = [SELECT Id, PSU_Transfer_Status__c FROM AQB__Transaction__c WHERE PSU_Transfer_Status__c = 'Fail'];
        failTxn.PSU_Transfer_Status__c = 'Success';
        update failTxn;
        
        Test.startTest();
        PSU_PendingCoATxStatusUpdater pcoatsu = new PSU_PendingCoATxStatusUpdater();
        Database.executeBatch(pcoatsu);
        Test.stopTest();
        
        AQB__LLChartofAccounts__c updatedCoA = [SELECT Id, PSU_Pending_Account_Transfer_Status__c FROM AQB__LLChartofAccounts__c];
        System.assertEquals('Transfer Complete', updatedCoA.PSU_Pending_Account_Transfer_Status__c);
    }
	//TCLARK - throwing error becuase of a duplicate entry in the scheduler table.
	// 		   If job is already scheduled you cannot schedule a second time.
	/*@IsTest
    static void testSchedule() {
        Date today = Date.Today().addDays(1);
        String dayOfMonth = String.valueOf(today.day());
        String month = String.valueOf(today.month());
        String year = String.valueOf(today.year());
        String cronExp = '0 0 0 ' + dayOfMonth + ' ' + month + ' ? ' + year;
        
        Test.startTest();
        String jobId = System.schedule('PSU_PendingCoATxStatusUpdater', cronExp, new PSU_PendingCoATxStatusUpdater());
        Test.stopTest();
        
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE Id = :jobId];
        System.assertEquals(cronExp, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        System.assertEquals(year + '-' + month.leftPad(2, '0') + '-' + dayOfMonth.leftPad(2, '0') + ' 00:00:00', String.valueOf(ct.NextFireTime));
    }*/
}