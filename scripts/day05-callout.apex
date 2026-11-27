// Day 5: call the public mock API through the Named Credential and print one record.
HttpRequest req = new HttpRequest();
req.setEndpoint('callout:NovaHome_Mock_API/users/1');   // "callout:" = use the Named Credential
req.setMethod('GET');
HttpResponse res = new Http().send(req);
System.debug(LoggingLevel.ERROR, 'RESULT status: ' + res.getStatusCode());
Map<String, Object> user = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
Map<String, Object> address = (Map<String, Object>) user.get('address');
System.debug(LoggingLevel.ERROR, 'RESULT record: id=' + user.get('id') + ', name=' + user.get('name')
    + ', email=' + user.get('email') + ', city=' + address.get('city'));