global class PSU_PendingCoATxStatusUpdater implements Database.Batchable<SObject>, Schedulable
{
 
    // Start method: Query parent records that have at least one related transaction.
    // Note that the AQB__ChartofAccounts__c field is a lookup field to AQB__LLChartofAccounts__c
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id
            FROM AQB__LLChartofAccounts__c
            WHERE PSU_Pending_Account_Transfer_Status__c = 'Initiate Transfer'
            AND Id IN (SELECT AQB__ChartofAccounts__c FROM AQB__Transaction__c
            WHERE AQB__Type__c = 'Payment'
            AND AQB__Do_Not_Push_To_Accounting__c = false
            AND AQB__Amount__c > 0
            )
        ]);
    }
 
    // Execute method: Process each batch of parent records.
    global void execute(Database.BatchableContext BC, List<AQB__LLChartofAccounts__c> scope) {
        // Collect parent record IDs in this batch.
        Set<Id> coaIds = new Set<Id>();
        for (AQB__LLChartofAccounts__c coa : scope) {
            coaIds.add(coa.Id);
        }
        
        // Query related transactions for these parent IDs.
        List<AQB__Transaction__c> transactions = [
            SELECT Id, AQB__ChartofAccounts__c, PSU_Transfer_Status__c
            FROM AQB__Transaction__c
            WHERE
            AQB__Type__c = 'Payment'
            AND AQB__Do_Not_Push_To_Accounting__c = false
            AND AQB__Amount__c > 0
            AND AQB__ChartofAccounts__c IN :coaIds
        ];
        
        // Group transactions by their parent record Id.
        Map<Id, List<AQB__Transaction__c>> parentTransactionsMap = new Map<Id, List<AQB__Transaction__c>>();
        for (AQB__Transaction__c txn : transactions) {
            if (!parentTransactionsMap.containsKey(txn.AQB__ChartofAccounts__c)) {
                parentTransactionsMap.put(txn.AQB__ChartofAccounts__c, new List<AQB__Transaction__c>());
            }
            parentTransactionsMap.get(txn.AQB__ChartofAccounts__c).add(txn);
        }
        
        // List to collect parent records for update.
        List<AQB__LLChartofAccounts__c> coaToUpdate = new List<AQB__LLChartofAccounts__c>();
        
        // Evaluate each parent's transactions.
        for (AQB__LLChartofAccounts__c coa : scope) {
            List<AQB__Transaction__c> relatedTxns = parentTransactionsMap.get(coa.Id);
            if (relatedTxns == null || relatedTxns.isEmpty()) {
                continue;
            }
            
            Boolean allSuccess = true;
            Boolean hasFail = false;
            
            // Check each transaction's status.
            for (AQB__Transaction__c txn : relatedTxns) {
                if (txn.PSU_Transfer_Status__c  == 'Fail') {
                    hasFail = true;
                    break;
                }
                if (txn.PSU_Transfer_Status__c  != 'Success') {
                    allSuccess = false;
                }
            }
            
            AQB__LLChartofAccounts__c coaRecord = new AQB__LLChartofAccounts__c(Id = coa.Id);
            if (hasFail) {
                coaRecord.PSU_Pending_Account_Transfer_Status__c = 'Transfer Error';
            } else if (allSuccess) {
                coaRecord.PSU_Pending_Account_Transfer_Status__c = 'Transfer Complete';
                coaRecord.PSU_Pending_Account_Transfer_Date__c = Date.Today();
            }
            
            coaToUpdate.add(coaRecord);
        }
        
        // Update parent records if needed.
        if (!coaToUpdate.isEmpty()) {
            update coaToUpdate;
        }
    }
 
    // Finish method: Optionally include post-processing or logging here.
    global void finish(Database.BatchableContext BC) {
        // Post-processing logic can be added here.
    }
 
    // Schedulable execute method: Schedules the batch with a specified batch size.
    global void execute(SchedulableContext sc) {
        Database.executeBatch(this, 200);
    }
}