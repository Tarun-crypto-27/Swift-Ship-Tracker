public with sharing class SwiftShipParcelAction {
    public class Request {
        @InvocableVariable(required=true label='Parcel ID') public String parcelId;
        @InvocableVariable(required=true label='Operation') public String operation;
        @InvocableVariable(label='New Status') public String newStatus;
        @InvocableVariable(label='New Location') public String newLocation;
        @InvocableVariable(label='Confirmed by operator') public Boolean confirmed;
    }
    public class Result {
        @InvocableVariable public Boolean success;
        @InvocableVariable public String message;
        @InvocableVariable public String parcelStatus;
        @InvocableVariable public String currentLocation;
        @InvocableVariable public String estimatedDelivery;
    }
    @InvocableMethod(label='Swift Ship Track or Update Parcel' description='Looks up an accessible tracking ID; changes status only with explicit permission and confirmation.')
    public static List<Result> execute(List<Request> requests) {
        List<Result> results=new List<Result>();
        Set<String> ids=new Set<String>();
        for(Request r:requests) if(r!=null && !String.isBlank(r.parcelId)) ids.add(r.parcelId.trim().toUpperCase());
        Map<String,Parcel__c> found=new Map<String,Parcel__c>();
        try {
            if(!ids.isEmpty()) for(Parcel__c p:[
                SELECT Id,Parcel_ID__c,Status__c,Current_Location__c,Estimated_Delivery_Date__c,Weight__c
                FROM Parcel__c WHERE Parcel_ID__c IN :ids WITH USER_MODE
            ]) found.put(p.Parcel_ID__c.toUpperCase(),p);
        } catch(Exception e) {
            for(Request r:requests) results.add(failure('Tracking is unavailable or access is restricted.'));
            return results;
        }
        List<Parcel__c> updates=new List<Parcel__c>(); List<Integer> indexes=new List<Integer>();
        Set<Id> queued=new Set<Id>();
        for(Request r:requests) {
            Result result=failure('Provide a valid parcel ID and operation.');
            Integer index=results.size(); results.add(result);
            if(r==null || String.isBlank(r.parcelId) || String.isBlank(r.operation)) continue;
            Parcel__c p=found.get(r.parcelId.trim().toUpperCase());
            if(p==null) {result.message='Parcel not found or access is restricted.';continue;}
            if(r.operation.equalsIgnoreCase('track')) {results.set(index,success(p,'Tracking result'));continue;}
            if(!r.operation.equalsIgnoreCase('update')) {result.message='Use track or update.';continue;}
            if(r.confirmed!=true || !FeatureManagement.checkPermission('SwiftShip_Update_Status')) {
                result.message='Updates require authorized operator permission and explicit confirmation.';continue;
            }
            if(!SwiftShipParcelLifecycle.STAGES.contains(r.newStatus) && r.newStatus!='Cancelled') {
                result.message='Invalid status. Use Booked, Dispatched, In Transit, Out for Delivery, Delivered or Cancelled.';continue;
            }
            if(!SwiftShipParcelLifecycle.canTransition(p.Status__c,r.newStatus)) {
                result.message='That status transition is not allowed.';continue;
            }
            if(queued.contains(p.Id)) {result.message='Only one update per parcel in a request batch is allowed.';continue;}
            if(!String.isBlank(r.newLocation) && r.newLocation.length()>120) {
                result.message='Location must be at most 120 characters.';continue;
            }
            Parcel__c change=new Parcel__c(Id=p.Id,Status__c=r.newStatus);
            if(!String.isBlank(r.newLocation)) change.Current_Location__c=r.newLocation.trim();
            queued.add(p.Id); updates.add(change); indexes.add(index);
        }
        if(!updates.isEmpty()) {
            try {
                List<Database.SaveResult> saved=Database.update(updates,false,AccessLevel.USER_MODE);
                for(Integer i=0;i<saved.size();i++) {
                    Integer index=indexes[i]; Request r=requests[index];
                    if(saved[i].isSuccess()) {
                        Parcel__c p=found.get(r.parcelId.trim().toUpperCase());
                        p.Status__c=r.newStatus;
                        if(!String.isBlank(r.newLocation)) p.Current_Location__c=r.newLocation.trim();
                        results.set(index,success(p,'Status updated'));
                    } else results.set(index,failure('Status was not updated. Check access or parcel validation.'));
                }
            } catch(Exception e) {
                for(Integer index:indexes) results.set(index,failure('Status update could not be completed.'));
            }
        }
        return results;
    }
    private static Result failure(String message) {
        Result r=new Result(); r.success=false;r.message=message;return r;
    }
    private static Result success(Parcel__c p,String prefix) {
        Result r=new Result(); r.success=true;r.parcelStatus=p.Status__c;
        r.currentLocation=String.isBlank(p.Current_Location__c)?'Not recorded':p.Current_Location__c;
        r.estimatedDelivery=p.Estimated_Delivery_Date__c==null?'Not recorded':String.valueOf(p.Estimated_Delivery_Date__c);
        r.message=prefix+': '+p.Parcel_ID__c+' | '+r.parcelStatus+' | Location: '+r.currentLocation+' | ETA: '+r.estimatedDelivery+
            ' | Weight: '+(p.Weight__c==null?'Not recorded':String.valueOf(p.Weight__c)+' kg')+'.';
        return r;
    }
}
