global class ScheduleAccountStatusUpdate implements Schedulable {
    
    global void execute(SchedulableContext sc) {
        UpdateAccountStatusBatch batch = new UpdateAccountStatusBatch();
        Database.executeBatch(batch, 50); 

    }
}