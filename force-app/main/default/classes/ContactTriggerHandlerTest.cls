@IsTest
private class ContactTriggerHandlerTest {
    
    @TestSetup
    static void setupTestData() {
        Account activeAccount = new Account(
            Name = 'Active Account',
            Status__c = 'Active',
            Industry = 'Technology'
        );
        
        Account inactiveAccount = new Account(
            Name = 'Inactive Account',
            Status__c = 'Inactive',
            Industry = 'Finance'
        );
        insert new List<Account>{activeAccount, inactiveAccount};
    }
    
    @IsTest
    static void testCreateContactWithActiveAccount() {
        Account acc = [SELECT Id FROM Account WHERE Status__c = 'Active' LIMIT 1];
        
        Test.startTest();
        Contact newContact = new Contact(
            FirstName = 'Test',
            LastName = 'Active',
            AccountId = acc.Id
        );
        insert newContact;
        Test.stopTest();
        
        Contact insertedContact = [SELECT Industry__c FROM Contact WHERE Id = :newContact.Id];
        System.assertEquals('Technology', insertedContact.Industry__c, 'Industry should sync on create');
    }
    
   
    @IsTest
    static void testIndustrySyncOnAccountChange() {
        Account acc1 = [SELECT Id, Industry FROM Account WHERE Status__c = 'Active' AND Industry = 'Technology' LIMIT 1];
        
        Account acc2 = new Account(
            Name = 'Second Active',
            Status__c = 'Active',
            Industry = 'Healthcare'
        );
        insert acc2;
        
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'last',
            AccountId = acc1.Id
        );
        insert testContact;
        
        Test.startTest();
        testContact.AccountId = acc2.Id;
        update testContact;
        Test.stopTest();
        
        Contact updatedContact = [SELECT Industry__c FROM Contact WHERE Id = :testContact.Id];
        System.assertEquals('Healthcare', updatedContact.Industry__c, 'Industry should sync to new Account');
    }
}