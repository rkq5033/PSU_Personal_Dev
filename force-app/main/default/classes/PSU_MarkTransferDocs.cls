/*************************************************************************** 
 * @description       Batch class to handle updating PSU_Is_Transfer_Doc__c field to true 
 * @author            Huron (Dru Luce-Edwards)
 * @date              1/14/2025  
 * @version           1.0 
 * @lastModifiedBy    Thom Clark
 * @lastModifiedDate  May 28, 2025 
 * @updates           Added header to class describing it's function. 
 * Change Log 
 * Change Made 		Date			Author 
 * Added header		5/28/2025		Thom Clark
 **************************************************************************/ 
public class PSU_MarkTransferDocs implements Database.Batchable<SObject>, Schedulable {
    @testvisible Date startDate;

    // Constructor
    public PSU_MarkTransferDocs(){
        // Fetching the date from custom metadata
        PSU_TxDoc_Time_Period__mdt timePeriod = PSU_TxDoc_Time_Period__mdt.getInstance('PSU_TxDoc_Date');
        startDate = timePeriod.PSU_Date__c;
    }

    // Query locator
    public Database.QueryLocator start(Database.BatchableContext BC) {
        // return timePeriod;
       
        // Query AQB__Transaction__c records created since the custom metadata date
        return Database.getQueryLocator([
            SELECT Id, PSU_Transfer_Financial_Document__c 
            FROM AQB__Transaction__c 
            WHERE CreatedDate >= :startDate
            AND (PSU_Transfer_Financial_Document__c != '0' 
                 OR PSU_Transfer_Financial_Document__c != '1')
            AND PSU_Transfer_Status__c = 'Success'
        ]);
    }

    // Execute method
    public void execute(Database.BatchableContext BC, List<AQB__Transaction__c> scope) {
        // Store all PSU_Transfer_Financial_Document__c values in a list
        Set<String> transferDocNames = new Set<String>();
        for(AQB__Transaction__c trx : scope) {
            if(trx.PSU_Transfer_Financial_Document__c != null) {
                transferDocNames.add(trx.PSU_Transfer_Financial_Document__c);
            }
        }

        // Query matching PSU_Financial_Document__c records where Name matches
        List<PSU_Financial_Document__c> financialDocsToUpdate = [
            SELECT Id, Name, PSU_Is_Transfer_Doc__c 
            FROM PSU_Financial_Document__c 
            WHERE Name IN :transferDocNames
        ];

        // Update PSU_Is_Transfer_Doc__c field to true
        for(PSU_Financial_Document__c doc : financialDocsToUpdate) {
            doc.PSU_Is_Transfer_Doc__c = true;
        }

        // Update records in the database
        if(financialDocsToUpdate.size() > 0) {
            update financialDocsToUpdate;
        }
    }
    // Finish method
    public void finish(Database.BatchableContext BC) {
        // Any post-processing if needed
    }
    // Schedulable execute method
    public void execute(SchedulableContext SC) {
        // Call the batch job
        Database.executeBatch(new PSU_MarkTransferDocs());
    }

    // To schedule the batch, use this method
    // public static void scheduleBatch() {
    //     String cronExp = '0 0 0 * * ?'; // Example: daily at midnight
    //     System.schedule('Daily PSU Transaction Batch', cronExp, new PSU_MarkTransferDocs());
    // }
}