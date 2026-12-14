public class AccountSyncQueueable
implements Queueable, Database.AllowsCallouts {

    private List < Id > accountIds;

    public AccountSyncQueueable(List < Id > accountIds) {
        this.accountIds = accountIds;
    }

    public void execute(QueueableContext context) {

        List < Account > accounts = [
            SELECT Id, Name, Phone, Industry, Website
            FROM Account
            WHERE Id IN: accountIds
        ];

        List < AccountPayload > payload = new List < AccountPayload > ();

        for (Account acc: accounts) {

            AccountPayload data = new AccountPayload();

            data.salesforceId = acc.Id;
            data.name = acc.Name;
            data.phone = acc.Phone;
            data.industry = acc.Industry;
            data.website = acc.Website;

            payload.add(data);
            system.debug(payload);
        }

        HttpRequest req = new HttpRequest();

            req.setEndpoint('callout:Trailhead_Org/services/data/v66.0/composite/sobjects');

        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(payload));
        req.setTimeout(120000);

        Http http = new Http();

        try {

            HttpResponse res = http.send(req);

            System.debug('Status: ' + res.getStatusCode());
            System.debug('Response: ' + res.getBody());

        } catch (Exception e) {

            System.debug('Callout Error: ' + e.getMessage());
            System.debug('Callout Error: ' + e.getMessage());
        }
    }

    public class AccountPayload {
        public String salesforceId;
        public String name;
        public String phone;
        public String industry;
        public String website;
    }
}