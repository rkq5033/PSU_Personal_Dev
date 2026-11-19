public class PSU_DeleteRecordsBatch implements Database.Batchable<SObject> {

    @testvisible private String query;

    // Constructor to initialize the query from custom metadata
    public PSU_DeleteRecordsBatch() {
        try {
            PSU_Batch_Control_Settings__mdt queryConfig = [SELECT PSU_Target_Object__c, PSU_SOQL_Query__c FROM PSU_Batch_Control_Settings__mdt WHERE Label = 'DeleteSettings'];
            this.query = queryConfig.PSU_SOQL_Query__c;
        } catch (Exception e) {
            System.debug('Error fetching custom metadata: ' + e.getMessage());
            //throw new RuntimeException('Failed to initialize DeleteRecordsBatch: ' + e.getMessage());
        
        }
    }

    // Start method to execute the query and get the scope of records to delete
    public Database.QueryLocator start(Database.BatchableContext BC) {
        if (String.isEmpty(query)) {
           // throw new RuntimeException('No query defined in custom metadata.');
        }
        return Database.getQueryLocator(query);
    }

    // Execute method to delete the records in batches
    public void execute(Database.BatchableContext BC, List<SObject> scope) {
        try {
            // String s = '';
            // for (SObject t : scope) s += '\n' + t;
            // System.debug(s);
            delete scope;
        } catch (DmlException e) 
        {
            System.debug('Error deleting records: ' + e.getMessage());
            //for (Database.Error err : e.getMessage()) 
            // {
            //     System.debug('Error: ' + err.getStatusCode() + ' - ' + err.getMessage());
            // }
        }
    }

    // Finish method to do any post-processing after batch completes
    public void finish(Database.BatchableContext BC) {
        System.debug('Batch job completed');
    }
}