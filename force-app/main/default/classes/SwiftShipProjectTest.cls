@IsTest
private class SwiftShipProjectTest {
    @TestSetup
    static void setupUser() {
        String unique=String.valueOf(System.now().getTime())+String.valueOf(Crypto.getRandomInteger());
        User u=new User(Alias='swiftop',Email='swift-test@example.invalid',EmailEncodingKey='UTF-8',
            LastName='SwiftShipTestOperator',LanguageLocaleKey='en_US',LocaleSidKey='en_US',
            TimeZoneSidKey='Asia/Kolkata',ProfileId=UserInfo.getProfileId(),
            Username='swift-'+unique+'@example.invalid');
        insert u;
        PermissionSet ps=[SELECT Id FROM PermissionSet WHERE Name='SwiftShip_Operator' LIMIT 1];
        insert new PermissionSetAssignment(AssigneeId=u.Id,PermissionSetId=ps.Id);
    }
    private static User operatorUser(){return [SELECT Id FROM User WHERE LastName='SwiftShipTestOperator' LIMIT 1];}
    private static SwiftShipParcelAction.Request request(String id,String op,String status,Boolean confirmed) {
        SwiftShipParcelAction.Request r=new SwiftShipParcelAction.Request();
        r.parcelId=id;r.operation=op;r.newStatus=status;r.confirmed=confirmed;return r;
    }
    @IsTest static void trackUpdateAndHistory() {
        System.runAs(operatorUser()) {
            Parcel__c p=new Parcel__c(Name='Test shipment',Parcel_ID__c='P12345',Status__c='In Transit',
                Current_Location__c='Hyderabad',Weight__c=2.5,Estimated_Delivery_Date__c=Date.today().addDays(2));
            insert p;
            System.assertEquals(1,[SELECT count() FROM Delivery__c WHERE Parcel__c=:p.Id]);
            List<SwiftShipParcelAction.Result> r=SwiftShipParcelAction.execute(new List<SwiftShipParcelAction.Request>{
                request(' p12345 ','track',null,false),request('unknown','track',null,false),
                request('P12345','update','Delivered',false),request('P12345','invalid',null,false)
            });
            System.assertEquals(true,r[0].success);System.assertEquals('In Transit',r[0].parcelStatus);
            System.assertEquals(false,r[1].success);System.assertEquals(false,r[2].success);System.assertEquals(false,r[3].success);
            SwiftShipParcelAction.Request upd=request('P12345','update','Delivered',true);upd.newLocation='Visakhapatnam';
            r=SwiftShipParcelAction.execute(new List<SwiftShipParcelAction.Request>{request('P12345','update','NO',true),upd});
            System.assertEquals(false,r[0].success);System.assertEquals(true,r[1].success,r[1].message);
            p=[SELECT Status__c,Delivered_Date__c,Current_Location__c FROM Parcel__c WHERE Id=:p.Id];
            System.assertEquals('Delivered',p.Status__c);System.assertEquals(Date.today(),p.Delivered_Date__c);
            System.assertEquals('Visakhapatnam',p.Current_Location__c);
            System.assertEquals(2,[SELECT count() FROM Delivery__c WHERE Parcel__c=:p.Id]);
            System.assertEquals(false,SwiftShipParcelAction.execute(new List<SwiftShipParcelAction.Request>{request('P12345','update','Booked',true)})[0].success);
            System.assertEquals(1,SwiftShipConsoleController.recentParcels().size());
        }
    }
    @IsTest static void booking() {
        System.runAs(operatorUser()) {
            SwiftShipBookingAction.Request r=new SwiftShipBookingAction.Request();
            r.senderName='Demo Sender';r.receiverName='Demo Receiver';r.weightKg=3.25;r.origin='Hyderabad';r.destination='Vizag';r.confirmed=false;
            System.assertEquals(false,SwiftShipBookingAction.execute(new List<SwiftShipBookingAction.Request>{r})[0].success);
            r.confirmed=true;r.weightKg=-1;
            System.assertEquals(false,SwiftShipBookingAction.execute(new List<SwiftShipBookingAction.Request>{r})[0].success);
            r.weightKg=3.25;
            SwiftShipBookingAction.Result x=SwiftShipBookingAction.execute(new List<SwiftShipBookingAction.Request>{r})[0];
            System.assertEquals(true,x.success,x.message);System.assert(x.parcelId.startsWith('SSP-'));
            Parcel__c p=[SELECT Id,Status__c,Sender__c,Receiver__c,Weight__c FROM Parcel__c WHERE Parcel_ID__c=:x.parcelId];
            System.assertEquals('Booked',p.Status__c);System.assertNotEquals(null,p.Sender__c);System.assertNotEquals(null,p.Receiver__c);
            System.assertEquals(3.25,p.Weight__c);System.assertEquals(1,[SELECT count() FROM Delivery__c WHERE Parcel__c=:p.Id]);
            Parcel__c automaticId=new Parcel__c(Name='Generated ID');insert automaticId;
        automaticId = [SELECT Parcel_ID__c FROM Parcel__c WHERE Id = :automaticId.Id];
System.assertNotEquals(null, automaticId.Parcel_ID__c);
        }
    }
    @IsTest static void notificationAndTransitions() {
        System.runAs(operatorUser()) {
            Sender__c s=new Sender__c(Name='Test Sender',Email__c='sender@example.invalid');insert s;
            Receiver__c r=new Receiver__c(Name='Test Receiver',Email__c='receiver@example.invalid');insert r;
            Test.startTest();
            Parcel__c p=new Parcel__c(Name='Notification test',Parcel_ID__c='P-EMAIL',Sender__c=s.Id,Receiver__c=r.Id,
                Status__c='Delivered',Send_Email_Notifications__c=true);
            insert p;
            Test.stopTest();
            System.assertEquals(1,[SELECT count() FROM Delivery__c WHERE Parcel__c=:p.Id]);
            System.assertEquals(false,SwiftShipParcelLifecycle.canTransition('Delivered','Booked'));
            System.assertEquals(true,SwiftShipParcelLifecycle.canTransition('Booked','Cancelled'));
            System.assertEquals(false,SwiftShipParcelLifecycle.canTransition('In Transit','Dispatched'));
        }
    }
}
