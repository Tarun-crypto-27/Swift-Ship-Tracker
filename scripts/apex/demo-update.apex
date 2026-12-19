// Optional: changes fictional P67890 to Delivered. Use only after inspecting the seed record.
SwiftShipParcelAction.Request req=new SwiftShipParcelAction.Request();
req.parcelId='P67890';req.operation='update';req.newStatus='Delivered';req.newLocation='Visakhapatnam';req.confirmed=true;
List<SwiftShipParcelAction.Result> answers=SwiftShipParcelAction.execute(new List<SwiftShipParcelAction.Request>{req});
System.debug(JSON.serializePretty(answers));
System.assertEquals(true,answers[0].success,answers[0].message);
