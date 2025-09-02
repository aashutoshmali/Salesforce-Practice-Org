@isTest
public class AccountOwnerTitleUpdateTest {
    
    @TestSetup
    static void setupData() {
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser171234566@example.com',
            Username = 'testuser171234566@example.com.test',
            Alias = 'tuser',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
         
        insert testUser;
    }

    @isTest
    static void testAccountOwnerTitleUpdate() {
Test.startTest();
        User testUser = [SELECT Id FROM User WHERE Email = 'testuser171234566@example.com' LIMIT 1];

        Account testAccount = new Account(
            Name = 'Test Account',
            OwnerId = testUser.Id,
			Status__c = 'Active',
			Rating = 'Hot'
        );
    
        insert testAccount;
    
        User updatedUser = [SELECT Id, Title FROM User WHERE Id = :testUser.Id];
Test.stopTest();
        System.assertEquals('Advisor', updatedUser.Title, 'User title should be updated to Advisor');
    }
}