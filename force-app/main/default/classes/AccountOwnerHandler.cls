public class AccountOwnerHandler {
    public static void handleAfterInsertOrUpdate(List<Account> newAccounts) {
        Set<Id> ownerIds = new Set<Id>();
        Set<Id> accountIds = new Set<Id>();

        for (Account acc : newAccounts) {
            if (acc.OwnerId != null) {
                ownerIds.add(acc.OwnerId);
                accountIds.add(acc.Id);
            }
        }

        List<User> usersToUpdate = [SELECT Id, Title FROM User WHERE Id IN :ownerIds];
        for (User usr : usersToUpdate) {
            usr.Title = 'Advisor future';
        }

        try {
            if (!usersToUpdate.isEmpty()) {
                update usersToUpdate;
            }
            if (!accountIds.isEmpty()) {
                AccountOwnerHandler.insertContacts(new List<Id>(accountIds));
            }
        } catch (Exception e) {
            System.debug('Error in handler: ' + e.getMessage());
        }
    }

    @future
    public static void insertContacts(List<Id> accountIds) {
        try {
            List<Contact> contactsToInsert = new List<Contact>();

            for (Integer i = 0; i < accountIds.size(); i++) {
                contactsToInsert.add(new Contact(
                    FirstName = 'FirstName',
                    LastName = 'Advisor Contact',
                    AccountId = accountIds[i]
                    //OwnerId = ownerIds[i]
                ));
            }

            if (!contactsToInsert.isEmpty()) {
                insert contactsToInsert;
            }
        } catch (Exception e) {
            System.debug('Error in future: ' + e.getMessage());
        }
    }
}