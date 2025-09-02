global class UpdateAccountStatusBatch implements Database.Batchable<SObject>, Database.Stateful {
    
    private Integer accountsUpdated = 0;
    private Integer accountsFailed = 0;
    private List<String> updatedAccountNames = new List<String>();
    private List<String> errorMessages = new List<String>();
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Name, OwnerId, Status__c, Rating,
       Owner.Title,
       (SELECT Id, Status__c FROM Contacts WHERE Status__c = 'Active')
FROM Account
WHERE Status__c = 'Inactive'
AND Rating = 'Hot'
AND Id NOT IN (
    SELECT AccountId FROM Contact WHERE Status__c != 'Active' OR Status__c = null
)
        ]);
    }
    
    global void execute(Database.BatchableContext bc, List<Account> scope) {
        List<Account> accountsToUpdate = new List<Account>();
        List<Database.SaveResult> saveResults = new List<Database.SaveResult>();
        
        for(Account acc : scope) {
            String newStatusValue = 'Active';
            
            if(acc.Contacts != null && !acc.Contacts.isEmpty()) {
                for(Contact con : acc.Contacts) {
                    if(con.Status__c != 'Active') {
                        newStatusValue = 'Inactive';
                        break;
                    }
                }
            }
            
            if(acc.Status__c != newStatusValue) {
                acc.Status__c = newStatusValue;
                accountsToUpdate.add(acc);
                updatedAccountNames.add(acc.Name + ' (' + newStatusValue + ')');
            }
        }

        if(!accountsToUpdate.isEmpty()) {
            saveResults = Database.update(accountsToUpdate, false);
            
            for(Integer i = 0; i < saveResults.size(); i++) {
                Database.SaveResult sr = saveResults[i];
                Account acc = accountsToUpdate[i];
                
                if(sr.isSuccess()) {
                    accountsUpdated++;
                } else {
                    accountsFailed++;
                    String errorMsg = 'Account: ' + acc.Name + ' - Errors: ';
                    for(Database.Error err : sr.getErrors()) {
                        errorMsg += err.getMessage() + '; ';
                        if(err.getMessage().contains('Active') && err.getMessage().contains('Rating')) {
                            System.debug('Validation rule failure for account: ' + acc.Name);
                        }
                    }
                    errorMessages.add(errorMsg);
                }
            }
        }
    }
    
    global void finish(Database.BatchableContext bc) {
        System.debug('Batch completed. Successful updates: ' + accountsUpdated + ', Failed: ' + accountsFailed);
        
        if(!errorMessages.isEmpty() || accountsUpdated > 0) {
           // sendEmailNotification();
        }
    }
    
    private void sendEmailNotification() {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[]{'aashutoshshivaji.mali@wipro.com'};
            mail.setToAddresses(toAddresses);
        mail.setSubject('Account Status Update Report - ' + System.today());
        
        String emailBody = 'Account Status Batch Update Completed\n\n';
        emailBody += 'Total Accounts Processed: ' + (accountsUpdated + accountsFailed) + '\n';
        emailBody += 'Successfully Updated: ' + accountsUpdated + '\n';
        emailBody += 'Failed Updates: ' + accountsFailed + '\n\n';
        
        if(accountsUpdated > 0) {
            emailBody += 'Successfully Updated Accounts:\n';
            for(String accountName : updatedAccountNames) {
                emailBody += '- ' + accountName + '\n';
            }
            emailBody += '\n';
        }
        
        if(!errorMessages.isEmpty()) {
            emailBody += 'Failed Accounts and Errors:\n';
            for(String error : errorMessages) {
                emailBody += '- ' + error + '\n';
            }
        }
        
        emailBody += '\nBatch completed at: ' + System.now();
        mail.setPlainTextBody(emailBody);
        
        try {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
        } catch(Exception e) {
            System.debug('Error sending email: ' + e.getMessage());
        }
    }
}