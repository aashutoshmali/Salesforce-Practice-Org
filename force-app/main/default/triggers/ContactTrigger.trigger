trigger ContactTrigger on Contact (before insert,before update) {
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            ContactTriggerHandler.handleBeforeInsert(Trigger.new);
        }
        else if(Trigger.isupdate){
            ContactTriggerHandler.handleBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}