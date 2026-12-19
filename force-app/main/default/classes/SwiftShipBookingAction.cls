public with sharing class SwiftShipBookingAction {
    public class Request {
        @InvocableVariable(required=true) public String senderName;
        @InvocableVariable(required=true) public String receiverName;
        @InvocableVariable(required=true) public Decimal weightKg;
        @InvocableVariable(required=true) public String origin;
        @InvocableVariable(required=true) public String destination;
        @InvocableVariable(required=true) public Boolean confirmed;
    }
    public class Result {
        @InvocableVariable public Boolean success;
        @InvocableVariable public String message;
        @InvocableVariable public String parcelId;
    }
    @InvocableMethod(label='Swift Ship Book Parcel' description='Creates a parcel, sender and receiver for an authorized operator. Generates a unique tracking ID.')
    public static List<Result> execute(List<Request> requests) {
        List<Result> output=new List<Result>();
        List<Integer> indexes=new List<Integer>();
        List<Sender__c> senders=new List<Sender__c>(); List<Receiver__c> receivers=new List<Receiver__c>();
        List<Parcel__c> parcels=new List<Parcel__c>();
        for(Request r:requests) {
            Result answer=new Result();answer.success=false;answer.message='Booking requires operator permission and confirmation.';
            Integer index=output.size();output.add(answer);
            if(r==null || r.confirmed!=true || !FeatureManagement.checkPermission('SwiftShip_Book_Parcel')) continue;
            answer.message='Enter sender, receiver, valid weight and origin and destination cities.';
            if(String.isBlank(r.senderName)||String.isBlank(r.receiverName)||String.isBlank(r.origin)||String.isBlank(r.destination)||
                r.senderName.length()>80||r.receiverName.length()>80||r.origin.length()>50||r.destination.length()>50||
                r.weightKg==null||r.weightKg<=0||r.weightKg>999999) continue;
            indexes.add(index);
            senders.add(new Sender__c(Name=r.senderName.trim(),City__c=r.origin.trim()));
            receivers.add(new Receiver__c(Name=r.receiverName.trim(),City__c=r.destination.trim()));
            String trackingId=SwiftShipParcelLifecycle.generateTrackingId();
            parcels.add(new Parcel__c(Name=trackingId,Parcel_ID__c=trackingId,Status__c='Booked',
                Weight__c=r.weightKg,Current_Location__c=r.origin.trim()));
        }
        if(indexes.isEmpty())return output;
        Savepoint sp=Database.setSavepoint();
        try {
            insert as user senders;
            for(Integer i=0;i<receivers.size();i++)receivers[i].Sender__c=senders[i].Id;
            insert as user receivers;
            for(Integer i=0;i<parcels.size();i++){parcels[i].Sender__c=senders[i].Id;parcels[i].Receiver__c=receivers[i].Id;}
            insert as user parcels;
            for(Integer i=0;i<parcels.size();i++){
                Result answer=output[indexes[i]];answer.success=true;answer.parcelId=parcels[i].Parcel_ID__c;
                answer.message='Booking confirmed. Tracking ID: '+answer.parcelId+'. ETA not yet assigned.';
            }
        }catch(Exception e){
            Database.rollback(sp);
            for(Integer index:indexes) output[index].message='Booking could not be completed. Check permission and required fields.';
        }
        return output;
    }
}
