@IsTest
private class AccountTriggerHandlerTest {
    
    @TestSetup
    static void setupTestData() {
        Account activeAccount = new Account(
            Name = 'Active Test Account',
            Status__c = 'Active',
            Industry = 'Technology'
        );
        
        Account inactiveAccount = new Account(
            Name = 'Inactive Test Account',
            Status__c = 'Inactive',
            Industry = 'Finance'
        );
        insert new List<Account>{activeAccount, inactiveAccount};
        
  
        List<Contact> testContacts = new List<Contact>{
            new Contact(FirstName = 'Active', LastName = 'Test', AccountId = activeAccount.Id, Industry__c = 'OldValue'),
            new Contact(FirstName = 'Inactive', LastName = 'Test', AccountId = inactiveAccount.Id, Industry__c = 'OldValue')
        };
        insert testContacts;
    }
    
    @IsTest
    static void testIndustrySyncOnStatusChangeToActive() {
        Account acc = [SELECT Id FROM Account WHERE Status__c = 'Inactive' LIMIT 1];
        Contact con = [SELECT Industry__c FROM Contact WHERE AccountId = :acc.Id LIMIT 1];
        
        Test.startTest();
        acc.Status__c = 'Active';
        update acc;
        Test.stopTest();
        
        Contact updatedCon = [SELECT Industry__c FROM Contact WHERE Id = :con.Id];
        System.assertEquals('Finance', updatedCon.Industry__c, 'Industry should sync from Account');
    }
    

    @IsTest
    static void testIndustrySyncOnAccountIndustryUpdate() {
        Account acc = [SELECT Id FROM Account WHERE Status__c = 'Active' LIMIT 1];
        Contact con = [SELECT Industry__c FROM Contact WHERE AccountId = :acc.Id LIMIT 1];
        
        Test.startTest();
        acc.Industry = 'Healthcare';
        update acc;
        Test.stopTest();
        
        Contact updatedCon = [SELECT Industry__c FROM Contact WHERE Id = :con.Id];
        System.assertEquals('Healthcare', updatedCon.Industry__c, 'Industry should update');
    }
    
    @IsTest
    static void testNoSyncForInactiveAccount() {
        Account acc = [SELECT Id, Industry FROM Account WHERE Status__c = 'Inactive' LIMIT 1];
        Contact con = [SELECT Industry__c FROM Contact WHERE AccountId = :acc.Id LIMIT 1];
        
        Test.startTest();
        acc.Industry = '';
        update acc;
        Test.stopTest();
        
        Contact updatedCon = [SELECT Industry__c FROM Contact WHERE Id = :con.Id];
        System.assertNotEquals(acc.Industry, updatedCon.Industry__c, 'Industry should NOT sync for Inactive Accounts');
    }
}