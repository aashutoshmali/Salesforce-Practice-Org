public class AccountHttpCallOut {

    @InvocableMethod(label='Account Callout' category='Account')
    public static void accountCallout(List<Id> recordId) {
        if (recordId.isEmpty()) return;

        Account acc = [
            SELECT Id, Name, Industry, 
                   (SELECT Id, FirstName, LastName FROM Contacts) 
            FROM Account 
            WHERE Id = :recordId[0]
            LIMIT 1
        ];

        Map<String, Object> payload = new Map<String, Object>();
        payload.put('AccountName', acc.Name);
        payload.put('AccountIndustry', acc.Industry);
        payload.put('AccountId', acc.Id);

        List<Map<String, String>> contactList = new List<Map<String, String>>();
        for (Contact con : acc.Contacts) {
            Map<String, String> contactMap = new Map<String, String>();
            contactMap.put('firstName', con.FirstName);
            contactMap.put('lastName', con.LastName);
            contactMap.put('contactId', con.Id);
            contactList.add(contactMap);
        }
        payload.put('Contacts', contactList);

     
        String jsonBody = JSON.serialize(payload);

   
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://webhook.site/8641b467-8cc3-40bd-a3b3-0e2bb10f9675');
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setBody(jsonBody);

        HttpResponse response = http.send(request);

        if (response.getStatusCode() != 200 && response.getStatusCode() != 201) {
            System.debug('Unexpected status code: ' + response.getStatusCode() + ' ' + response.getStatus());
        } else {
            System.debug('Response Body: ' + response.getBody());
        }
    }
}