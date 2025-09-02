public class ContactCreatorQueueable implements Queueable {
    private List <Account> accounts;
 
    public ContactCreatorQueueable(List<Account> accs) {
        this.accounts = accs;
    }
 
    public void execute(QueueableContext context) {
        Set<Id> ownerIds = new Set<Id>();
        List<Contact> contactsToInsert = new List<Contact>();
 
        for (Account acc : accounts) {
            if (acc.OwnerId != null) {
                ownerIds.add(acc.OwnerId);
 
                contactsToInsert.add(new Contact(
                    FirstName = 'Advisor',
                    LastName = 'Contact',
                    AccountId = acc.Id,
                    OwnerId = acc.OwnerId
                ));
            }
        }
 
        if (!contactsToInsert.isEmpty()) {
            insert contactsToInsert;
        }
 
        if (!ownerIds.isEmpty()) {
            List<User> usersToUpdate = [SELECT Id, Title FROM User WHERE Id IN :ownerIds];
            for (User usr : usersToUpdate) {
                usr.Title = 'Advisor';
            }
 
            if (!usersToUpdate.isEmpty()) {
                update usersToUpdate;
            }
        }
    }
}