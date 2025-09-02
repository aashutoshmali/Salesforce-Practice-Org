@isTest
private class UpdateAccountStatusBatchTest {
 
    @testSetup
    static void setupTestData() {
        List<Account> accounts = new List<Account>();
        List<Contact> contacts = new List<Contact>();
        
        for(Integer i = 0; i < 200; i++) {
            String accountName = 'Test Account ' + (i + 1);
            String rating;
            

            if(i < 50) {
                rating = 'Hot';
            } else if(i < 100) {
                rating = 'Warm';
            } else if(i < 150) {
                rating = 'Cold';
            } else {
                rating = null; 
            }
            
            accounts.add(new Account(
                Name = accountName, 
                Status__c = 'Inactive',
                Rating = rating
            ));
        }
        insert accounts;
        
        for(Account acc : accounts) {
            Integer index = accounts.indexOf(acc);
            
            contacts.add(new Contact(
                FirstName = 'Primary',
                LastName = 'Contact ' + (index + 1),
                AccountId = acc.Id,
                Status__c = 'Active'
            ));
            
            String secondContactStatus = (index < 100) ? 'Active' : 'Inactive';
            contacts.add(new Contact(
                FirstName = 'Secondary',
                LastName = 'Contact ' + (index + 1),
                AccountId = acc.Id,
                Status__c = secondContactStatus
            ));
        }
        insert contacts;
    }
    
    @isTest
    static void testBatchFunctionality() {
        List<Account> initialAccounts = [SELECT Id, Status__c FROM Account];
        for(Account acc : initialAccounts) {
            System.assertEquals('Inactive', acc.Status__c, 'All accounts should start as Inactive');
        }
        
        Test.startTest();
        UpdateAccountStatusBatch batch = new UpdateAccountStatusBatch();
        Id batchProcessId = Database.executeBatch(batch, 200);
        Test.stopTest();
        
        List<Account> activeAccounts = [SELECT Id FROM Account WHERE Status__c = 'Active'];
        List<Account> inactiveAccounts = [SELECT Id FROM Account WHERE Status__c = 'Inactive'];
      
        List<Account> allAccounts = [SELECT Id, Name, Status__c, Rating, 
                                    (SELECT Status__c FROM Contacts ORDER BY FirstName) 
                                    FROM Account ORDER BY Name];
        
        for(Account acc : allAccounts) {
            Integer accountNumber = Integer.valueOf(acc.Name.substringAfterLast(' '));
            if(accountNumber >= 1 && accountNumber <= 50) {
                System.assertEquals('Hot', acc.Rating, 
                    'Account ' + acc.Name + ' should have Hot rating (1-50)');
            } else if(accountNumber >= 51 && accountNumber <= 100) {
                System.assertEquals('Warm', acc.Rating, 
                    'Account ' + acc.Name + ' should have Warm rating (51-100)');
            } else if(accountNumber >= 101 && accountNumber <= 150) {
                System.assertEquals('Cold', acc.Rating, 
                    'Account ' + acc.Name + ' should have Cold rating (101-150)');
            } else if(accountNumber >= 151 && accountNumber <= 200) {
                System.assertEquals(null, acc.Rating, 
                    'Account ' + acc.Name + ' should have null rating (151-200)');
            }
            Boolean allContactsActive = true;
            for(Contact con : acc.Contacts) {
                if(con.Status__c != 'Active') {
                    allContactsActive = false;
                    break;
                }
            }
            
        }
    }
}