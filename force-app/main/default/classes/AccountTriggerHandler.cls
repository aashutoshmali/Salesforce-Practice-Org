public class AccountTriggerHandler {
    public static void handleAfterInsert (List<Account> newAccounts){
        List <Account> activeAccounts = new List<Account>();
        for(Account Acc : newAccounts){
            if(acc.Status__c == 'Active' ){
                activeAccounts.add(acc);
            }
        }
        if (!activeAccounts.isEmpty()){
            updateContactsIndustry(activeAccounts);
        }

    }

    public static void handleAfterUpdate(List<Account> newAccounts, Map<Id, Account> oldAccountsMap){
        List<Account> accountsToProcess = new List<Account>();
   
        for(Account newAcc : newAccounts){
            Account oldAcc = oldAccountsMap.get(newAcc.Id);

		if(newAcc.Status__c == 'Active' && (oldAcc.Status__c != 'Active' || (newAcc.Industry!= oldAcc.Industry && newAcc.Status__c =='Active')))
        {
			accountsToProcess.add(newAcc);
            
        }
        }
            if(!accountsToProcess.isEmpty()){
			updateContactsIndustry(accountsToProcess);
            }

    }
    public static void updateContactsIndustry(List <Account> accounts){
        Set<Id> accountIds = new Set<Id>();
        for(Account acc : accounts){
            accountIds.add(acc.Id);
        }
        List<Contact> contactsToUpdate = new List<Contact>();
        for(Contact con : [Select Id , AccountId, Account.Industry, Industry__c From Contact Where AccountId IN :accountIds]){
            if(con.Account.Industry != con.Industry__c){
                con.Industry__c = con.Account.Industry;
				contactsToUpdate.add(con);
            }
        }
            if(!contactsToUpdate.isEmpty()){
                update contactsToUpdate;
            }
    }

}