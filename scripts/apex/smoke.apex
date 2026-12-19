SwiftShipParcelAction.Request req=new SwiftShipParcelAction.Request();
req.parcelId='P12345';req.operation='track';req.confirmed=false;
List<SwiftShipParcelAction.Result> answers=SwiftShipParcelAction.execute(new List<SwiftShipParcelAction.Request>{req});
System.debug(JSON.serializePretty(answers));
System.assertEquals(true,answers[0].success,answers[0].message);
