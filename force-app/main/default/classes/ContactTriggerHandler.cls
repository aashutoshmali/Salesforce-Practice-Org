public class ContactTriggerHandler {
    public static void handleBeforeInsert(List<Contact> newContacts){
        processContacts(newContacts, null);
    }
    public static void handleBeforeUpdate(List<Contact> newContacts, Map<Id,Contact> OldContacts){
        processContacts(newContacts,oldContacts);
    }
    private static void processContacts(List<Contact>contacts, Map<Id,Contact> oldMap){
        Map<Id, Account> accounts = getAccountsForContacts(contacts);
        for(Contact con : contacts){
            Account acc = accounts.get(con.AccountId);
            Boolean needIndustry = OldMap == null ||
                con.AccountId != OldMap.get(con.Id).AccountId ||
                con.Industry__c != acc.Industry;
            if(needIndustry && acc.Industry != null){
                con.Industry__c = acc.Industry;
            }
        }
        
    }
    
    
    private static Map<Id, Account> getAccountsForContacts(List<Contact> contacts){
        Set<Id> accountIds = new set<Id>();
        for(Contact con : contacts){
            if(con.AccountId != null){
                accountIds.add(con.AccountId);
            }
        }
        return accountIds.isEmpty()
            ? new Map<Id, Account>()
            : new Map<Id, Account>([Select Id, Status__c,Industry from Account Where Id IN : accountIds]);
    }
    
}