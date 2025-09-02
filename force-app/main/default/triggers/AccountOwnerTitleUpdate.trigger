trigger AccountOwnerTitleUpdate on Account (after insert) {
    if (Trigger.isAfter) {
        AccountOwnerHandler.handleAfterInsertOrUpdate(Trigger.new);
 		 //System.enqueueJob(new ContactCreatorQueueable(Trigger.new));
    }
}