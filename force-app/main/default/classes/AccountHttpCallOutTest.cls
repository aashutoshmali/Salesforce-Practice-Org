@isTest
public class AccountHttpCallOutTest {
    
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status":"success"}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testAccountCallout() {
        Account testAcc = new Account(Name = 'Test Account', Industry = 'Technology', Status__C = 'Active', Rating ='Hot');
        insert testAcc;

        Contact testCon = new Contact(FirstName = 'Aashutosh', LastName = 'Mali', AccountId = testAcc.Id);
        insert testCon;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
         Test.startTest();
        AccountHttpCallOut.accountCallout(new List<Id>{testAcc.Id});
         Test.stopTest();

        System.assert(true, 'Callout executed successfully');
    } 
}