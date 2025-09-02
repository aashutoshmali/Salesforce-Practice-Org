trigger AccountTrigger on Account (after insert,after update) {
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            AccountTriggerHandler.handleAfterInsert(Trigger.new);
        }
        else if(Trigger.isupdate){
            AccountTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
        }
        
    }
}