trigger SwiftShipParcelTrigger on Parcel__c (before insert, before update, after insert, after update) {
    if (Trigger.isBefore) {
        SwiftShipParcelLifecycle.prepare(Trigger.new, Trigger.isUpdate ? Trigger.oldMap : null);
    } else {
        SwiftShipParcelLifecycle.captureEvents(Trigger.new, Trigger.isUpdate ? Trigger.oldMap : null);
        SwiftShipNotificationService.enqueue(Trigger.new, Trigger.isUpdate ? Trigger.oldMap : null);
    }
}
