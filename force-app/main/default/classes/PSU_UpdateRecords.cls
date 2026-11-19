/*************************************************************************** 
* @description       PSU_UpdateRecords batch class to handle updating 
*                     PSU_Pending_Transfer_Financial_Document__c = '0'
* @author            Huron (Caitlin Kawaguchi)
* @date              12/02/2024 
* @version           1.0 
* @lastModifiedBy    Stefania DeArment
* @lastModifiedDate  May 29, 2025 
* @updates           Added header to class describing it's function.
*                     Updated test data to reflect required LL - Source code value
*                     on Batch record. 
* Change Log 
* Change Made                                       Date            Author 
* Added header                                      5/29/2025       Stefania DeArment
* Changed value of the 
* PSU_Pending_Transfer_Financial_Document__c field  10/12/2026      Thom Clark
* from '0' to '1' at request of Tina
**************************************************************************/
public class PSU_UpdateRecords implements Database.Batchable<SObject>, Database.Stateful {
    // Define the query to fetch all AQB__Transaction__c records
    //private string query;
    //private List<String> fieldsToNullify;
    
    
    //public List<String> fieldsToNullify = new List<String>{'AQB__DesignationAccountNumberGroupSix__c, AQB__DesignationAccountNumberGroupSeven__c, AQB__DesignationAccountNumberGroupEight__c, AQB__DesignationAccountNumberGroupNine__c, AQB__DesignationAccountNumberGroupTen__c'};
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        //return Database.getQueryLocator('SELECT Id, PSU_Transfer_Financial_Document__c FROM AQB__Transaction__c where LastModifiedDate < 2024-07-18T00:00:01Z');
        return Database.getQueryLocator('SELECT Id, PSU_Pending_Transfer_Financial_Document__c FROM AQB__Transaction__c Where PSU_Pending_Transfer_Financial_Document__c = null');
    }
    // Execute method to update the records in chunks
    public void execute(Database.BatchableContext BC, List<AQB__Transaction__c> scope) {
        // Iterate over the scope and update the PSU_transfer_status__c field
        for (AQB__Transaction__c txs : scope) {
            //trans.PSU_Transfer_Status__c = 'Success';
           txs.PSU_Pending_Transfer_Financial_Document__c = '1'; //0 - made change at request of Tina during meeting on 10.12.2026 
        }

        // Update the records in the database
        try {
            update scope;
        } catch (DmlException e) {
            System.debug('Error updating records: ' + e.getMessage());
        }
    }

    // Finish method to perform any post-processing
    public void finish(Database.BatchableContext BC) {
        System.debug('All transaction statuses have been updated to Success.');
    }
}