public with sharing class SwiftShipConsoleController {
    @AuraEnabled(cacheable=true)
    public static List<Parcel__c> recentParcels() {
        return [SELECT Id,Name,Parcel_ID__c,Status__c,Current_Location__c,Estimated_Delivery_Date__c,Weight__c
            FROM Parcel__c WITH USER_MODE ORDER BY LastModifiedDate DESC LIMIT 200];
    }
}
