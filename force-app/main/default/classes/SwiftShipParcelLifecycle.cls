public without sharing class SwiftShipParcelLifecycle {
    public static final List<String> STAGES = new List<String>{
        'Booked','Dispatched','In Transit','Out for Delivery','Delivered'
    };
    public static Boolean canTransition(String before, String after) {
        if (before == after || String.isBlank(before)) return true;
        if (before == 'Delivered' || before == 'Cancelled') return false;
        if (after == 'Cancelled') return true;
        return STAGES.indexOf(after) >= STAGES.indexOf(before) && STAGES.contains(after);
    }
    public static String generateTrackingId() {
        return 'SSP-' + EncodingUtil.convertToHex(Crypto.generateAesKey(128)).substring(0,16).toUpperCase();
    }
    public static void prepare(List<Parcel__c> parcels, Map<Id,Parcel__c> prior) {
        for (Parcel__c p : parcels) {
            if (String.isBlank(p.Parcel_ID__c)) p.Parcel_ID__c = generateTrackingId();
            else p.Parcel_ID__c = p.Parcel_ID__c.trim().toUpperCase();
            if (String.isBlank(p.Status__c)) p.Status__c = 'Booked';
            if (prior != null && !canTransition(prior.get(p.Id).Status__c,p.Status__c)) {
                p.Status__c.addError('A delivered or cancelled parcel cannot reopen, and status cannot move backwards.');
            }
            if (p.Status__c == 'Delivered' && p.Delivered_Date__c == null) p.Delivered_Date__c = Date.today();
            if (p.Status__c != 'Delivered') p.Delivered_Date__c = null;
        }
    }
    // Internal transaction automation. Only creates event records for successfully saved parcels.
    public static void captureEvents(List<Parcel__c> parcels, Map<Id,Parcel__c> prior) {
        List<Delivery__c> events = new List<Delivery__c>();
        for (Parcel__c p : parcels) {
            Parcel__c old = prior == null ? null : prior.get(p.Id);
            if (old != null && old.Status__c == p.Status__c &&
                old.Current_Location__c == p.Current_Location__c &&
                old.Estimated_Delivery_Date__c == p.Estimated_Delivery_Date__c &&
                old.Sender__c == p.Sender__c) continue;
            events.add(new Delivery__c(Name=p.Parcel_ID__c+' - '+p.Status__c,
                Parcel__c=p.Id, Sender__c=p.Sender__c, Status__c=p.Status__c,
                Current_Location__c=p.Current_Location__c,
                Estimated_Delivery_Date__c=p.Estimated_Delivery_Date__c,
                Event_Time__c=System.now(), OwnerId=p.OwnerId));
        }
        if (!events.isEmpty()) insert events;
    }
}
