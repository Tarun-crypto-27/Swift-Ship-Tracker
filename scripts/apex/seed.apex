// Only fictional demo data, no messages sent. Existing tracking IDs are left untouched.
Set<String> demoIds=new Set<String>{'P12345','P67890','P13579','P24680'};
Set<String> existing=new Set<String>();
for(Parcel__c p:[SELECT Parcel_ID__c FROM Parcel__c WHERE Parcel_ID__c IN :demoIds]) existing.add(p.Parcel_ID__c);
List<String> ids=new List<String>{'P12345','P67890','P13579','P24680'};
List<String> states=new List<String>{'In Transit','Out for Delivery','Booked','Delivered'};
List<String> cities=new List<String>{'Hyderabad','Visakhapatnam','Vijayawada','Visakhapatnam'};
List<Parcel__c> parcels=new List<Parcel__c>();
List<Sender__c> senders=new List<Sender__c>(); List<Receiver__c> receivers=new List<Receiver__c>();
for(Integer i=0;i<ids.size();i++) {
    if(existing.contains(ids[i])) continue;
    senders.add(new Sender__c(Name='Demo Sender '+ids[i],City__c='Hyderabad',Email__c='sender@example.invalid'));
    receivers.add(new Receiver__c(Name='Demo Receiver '+ids[i],City__c='Visakhapatnam',Email__c='receiver@example.invalid'));
    parcels.add(new Parcel__c(Name='Demo Parcel '+ids[i],Parcel_ID__c=ids[i],Status__c=states[i],
        Weight__c=1.5+i,Current_Location__c=cities[i],Estimated_Delivery_Date__c=Date.today().addDays(i==3?0:2+i),
        Send_Email_Notifications__c=false));
}
if(!parcels.isEmpty()){
    insert senders;
    for(Integer i=0;i<receivers.size();i++)receivers[i].Sender__c=senders[i].Id;
    insert receivers;
    for(Integer i=0;i<parcels.size();i++){parcels[i].Sender__c=senders[i].Id;parcels[i].Receiver__c=receivers[i].Id;}
    insert parcels;
}
System.debug('Swift Ship seed created '+parcels.size()+' parcels; skipped '+existing.size());
