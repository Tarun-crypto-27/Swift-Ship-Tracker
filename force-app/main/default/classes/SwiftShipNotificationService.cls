public without sharing class SwiftShipNotificationService implements Queueable {
    private List<Id> parcelIds;
    private List<String> statuses;
    public SwiftShipNotificationService(List<Id> parcelIds, List<String> statuses) {
        this.parcelIds=parcelIds; this.statuses=statuses;
    }
    public static void enqueue(List<Parcel__c> parcels, Map<Id,Parcel__c> prior) {
        List<Id> ids=new List<Id>(); List<String> states=new List<String>();
        for (Parcel__c p:parcels) {
            if (p.Send_Email_Notifications__c == true &&
                (prior == null || p.Status__c != prior.get(p.Id).Status__c)) {
                ids.add(p.Id); states.add(p.Status__c);
            }
        }
        if (!ids.isEmpty() && Limits.getQueueableJobs() < Limits.getLimitQueueableJobs())
            System.enqueueJob(new SwiftShipNotificationService(ids,states));
    }
    public void execute(QueueableContext context) {
        Map<Id,Parcel__c> records=new Map<Id,Parcel__c>([
            SELECT Id, Parcel_ID__c, Send_Email_Notifications__c,
                   Sender__r.Email__c, Receiver__r.Email__c
            FROM Parcel__c WHERE Id IN :parcelIds
        ]);
        List<Messaging.SingleEmailMessage> emails=new List<Messaging.SingleEmailMessage>();
        Integer endIndex=Math.min(10, parcelIds.size());
        for (Integer i=0;i<endIndex;i++) {
            Parcel__c p=records.get(parcelIds[i]);
            if (p==null || p.Send_Email_Notifications__c!=true) continue;
            Set<String> recipients=new Set<String>();
            if (p.Sender__r!=null && !String.isBlank(p.Sender__r.Email__c)) recipients.add(p.Sender__r.Email__c);
            if (statuses[i]=='Delivered' && p.Receiver__r!=null && !String.isBlank(p.Receiver__r.Email__c)) recipients.add(p.Receiver__r.Email__c);
            // Keep addresses separate to avoid disclosing one recipient's address to another.
            for (String address:recipients) {
                Messaging.SingleEmailMessage mail=new Messaging.SingleEmailMessage();
                mail.setToAddresses(new List<String>{address});
                mail.setSubject('Swift Ship '+p.Parcel_ID__c+' - '+statuses[i]);
                mail.setPlainTextBody('Parcel '+p.Parcel_ID__c+' status changed to '+statuses[i]+'.');
                mail.setSaveAsActivity(false);
                emails.add(mail);
            }
        }
        // Send in groups of at most ten. Email failures don't roll back shipment changes.
        List<Messaging.SingleEmailMessage> batch=new List<Messaging.SingleEmailMessage>();
        for (Messaging.SingleEmailMessage mail:emails) {
            batch.add(mail);
            if(batch.size()==10) { send(batch); batch.clear(); }
        }
        if (!batch.isEmpty()) send(batch);
        if(parcelIds.size()>endIndex && !Test.isRunningTest()) {
            List<Id> nextIds=new List<Id>(); List<String> nextStates=new List<String>();
            for(Integer i=endIndex;i<parcelIds.size();i++){nextIds.add(parcelIds[i]);nextStates.add(statuses[i]);}
            System.enqueueJob(new SwiftShipNotificationService(nextIds,nextStates));
        }
    }
    private static void send(List<Messaging.SingleEmailMessage> batch) {
        try {
            List<Messaging.SendEmailResult> results=Messaging.sendEmail(batch,false);
            for(Messaging.SendEmailResult r:results) if(!r.isSuccess()) System.debug(LoggingLevel.WARN,'Swift Ship email failed: '+r.getErrors());
        } catch(Exception e) { System.debug(LoggingLevel.WARN,'Swift Ship email delivery failed: '+e.getMessage()); }
    }
}
