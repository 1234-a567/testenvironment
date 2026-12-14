@RestResource(urlMapping='/accountsync/*')
global with sharing class AccountSyncAPI {

    @HttpPost
    global static String createAccount() {

        RestRequest req = RestContext.request;

        Account acc = (Account) JSON.deserialize(
            req.requestBody.toString(),
            Account.class
        );

        upsert acc Source_Org_Account_Id__c;

        return 'Account created/updated successfully';
    }
}