@IsTest
private class P10_CommercialServiceTest {
    @TestSetup static void setup(){
        insert new PermissionSetAssignment(AssigneeId=UserInfo.getUserId(),PermissionSetId=[SELECT Id FROM PermissionSet WHERE Name='P10_Commercial'].Id);
    }
    private static List<PricebookEntry> catalog(){
        Id book=Test.getStandardPricebookId();update new Pricebook2(Id=book,IsActive=true);
        List<Product2> products=new List<Product2>{new Product2(Name='P10 Servicio A',ProductCode='P10-A',IsActive=true),new Product2(Name='P10 Servicio B',ProductCode='P10-B',IsActive=true),new Product2(Name='P10 Precisión A',ProductCode='P10-C',IsActive=true),new Product2(Name='P10 Precisión B',ProductCode='P10-D',IsActive=true),new Product2(Name='P10 Precisión C',ProductCode='P10-E',IsActive=true)};insert products;
        List<PricebookEntry> entries=new List<PricebookEntry>();for(Integer n=0;n<products.size();n++)entries.add(new PricebookEntry(Pricebook2Id=book,Product2Id=products[n].Id,UnitPrice=n==0?100:n==1?50:19.99,IsActive=true));insert entries;return entries;
    }
    private static P10_CommercialService.Output run(P10_CommercialService.Input i){P10_CommercialService.Output out; System.runAs(new User(Id=UserInfo.getUserId())) { out=P10_CommercialService.execute(new List<P10_CommercialService.Input>{i})[0]; } return out;}
    private static P10_CommercialService.Input command(String action,Id id,Decimal version,String key){P10_CommercialService.Input i=new P10_CommercialService.Input();i.action=action;i.recordId=id;i.expectedVersion=version;i.requestKey=key;return i;}
    private static P10_CommercialService.Output create(){P10_CommercialService.Input i=command('CREATE_OPP',null,null,'create');i.name='P10 Caso ficticio';i.closeDate=Date.today().addDays(30);return run(i);}
    private static P10_CommercialService.Output add(P10_CommercialService.Output o,Id entry,Decimal qty,String key){P10_CommercialService.Input i=command('ADD_OPP',o.recordId,o.version,key);i.entryId=entry;i.quantity=qty;return run(i);}
    private static void denied(P10_CommercialService.Input i,String message){try{run(i);Assert.fail('Se esperaba rechazo');}catch(P10_CommercialService.CommercialException ex){Assert.isTrue(ex.getMessage().contains(message),ex.getMessage());}}
    @IsTest static void journeyAndReplay(){
        List<PricebookEntry> p=catalog();P10_CommercialService.Output o=create();o=add(o,p[0].Id,2,'a');o=add(o,p[1].Id,1,'b');
        P10_CommercialService.Input copy=command('CREATE_QUOTE',o.recordId,o.version,'copy');P10_CommercialService.Output q=run(copy);Assert.areEqual(q.recordId,run(copy).recordId);
        P10_CommercialService.Input edit=command('SAVE_LINE',q.recordId,q.version,'edit');edit.entryId=p[0].Id;edit.quantity=2;edit.discount=10;P10_CommercialService.Output saved=run(edit);Assert.areEqual(saved.version,run(edit).version);
        Assert.areEqual(230,[SELECT TotalPrice FROM Quote WHERE Id=:q.recordId].TotalPrice);Assert.areEqual(250,[SELECT Amount FROM Opportunity WHERE Id=:o.recordId].Amount);
        edit.quantity=2.0000;Assert.areEqual(saved.version,run(edit).version);edit.quantity=2.00000001;denied(edit,'contenido diferente');edit.quantity=3;denied(edit,'contenido diferente');edit.requestKey='stale';denied(edit,'obsoleta');
        Assert.areEqual(1,[SELECT COUNT() FROM Quote WHERE OpportunityId=:o.recordId]);Assert.areEqual(2,[SELECT COUNT() FROM QuoteLineItem WHERE QuoteId=:q.recordId]);
    }
    @IsTest static void discountsAndAtomicity(){
        List<PricebookEntry> p=catalog();P10_CommercialService.Output o=create();o=add(o,p[0].Id,1,'a');P10_CommercialService.Output q=run(command('CREATE_QUOTE',o.recordId,o.version,'q'));
        P10_CommercialService.Input edit=command('SAVE_LINE',q.recordId,q.version,'invalid');edit.entryId=p[0].Id;edit.quantity=0;edit.discount=0;denied(edit,'cantidad');edit.quantity=1.5;denied(edit,'cantidad');edit.quantity=1;
        for(Decimal discount:new List<Decimal>{-1,20.01,1.001}){edit.discount=discount;denied(edit,'descuento');}
        edit.discount=11;denied(edit,'justificación');edit.justification='P10 Promoción ficticia';P10_CommercialService.Output saved=run(edit);Assert.areEqual(q.version+1,saved.version);
        Assert.areEqual(89,[SELECT TotalPrice FROM Quote WHERE Id=:q.recordId].TotalPrice);
        Assert.areEqual(2,[SELECT COUNT() FROM P10_Request__c WHERE P10_Result__c=:q.recordId]);
    }
    @IsTest static void refreshAndInactive(){
        List<PricebookEntry> p=catalog();P10_CommercialService.Output o=create();o=add(o,p[0].Id,1,'a');P10_CommercialService.Output q=run(command('CREATE_QUOTE',o.recordId,o.version,'q'));
        update new PricebookEntry(Id=p[0].Id,UnitPrice=120);P10_CommercialService.Output current=run(command('READ',q.recordId,null,null));Assert.isTrue(current.detail.contains('CAMBIO CATÁLOGO'));
        Assert.areEqual(100,[SELECT UnitPrice FROM QuoteLineItem WHERE QuoteId=:q.recordId].UnitPrice);
        P10_CommercialService.Input refresh=command('REFRESH',q.recordId,q.version,'refresh');refresh.confirmed=true;refresh.priceDigest=current.priceDigest;
        update new PricebookEntry(Id=p[0].Id,UnitPrice=130);denied(refresh,'catálogo cambiado');current=run(command('READ',q.recordId,null,null));refresh.priceDigest=current.priceDigest;run(refresh);Assert.areEqual(130,[SELECT UnitPrice FROM QuoteLineItem WHERE QuoteId=:q.recordId].UnitPrice);
        update new Product2(Id=p[1].Product2Id,IsActive=false);P10_CommercialService.Input addInvalid=command('SAVE_LINE',q.recordId,2,'inactive');addInvalid.entryId=p[1].Id;addInvalid.quantity=1;addInvalid.discount=0;denied(addInvalid,'inactivos');
        Assert.areEqual(1,[SELECT COUNT() FROM QuoteLineItem WHERE QuoteId=:q.recordId]);
    }
    @IsTest static void guardAndSynchronization(){
        List<PricebookEntry> p=catalog();P10_CommercialService.Output o=create();o=add(o,p[0].Id,1,'a');P10_CommercialService.Output q=run(command('CREATE_QUOTE',o.recordId,o.version,'q'));
        QuoteLineItem line=[SELECT Id FROM QuoteLineItem WHERE QuoteId=:q.recordId];Database.SaveResult sr=Database.update(new QuoteLineItem(Id=line.Id,UnitPrice=1),false);Assert.isFalse(sr.isSuccess());
        sr=Database.update(new Quote(Id=q.recordId,Status='Approved'),false);Assert.isFalse(sr.isSuccess());
        sr=Database.update(new Opportunity(Id=o.recordId,SyncedQuoteId=q.recordId),false);Assert.isFalse(sr.isSuccess());
        Assert.isFalse(Database.delete(line,false).isSuccess());Assert.isFalse(Database.delete(new Quote(Id=q.recordId),false).isSuccess());Assert.isFalse(Database.delete(new Opportunity(Id=o.recordId),false).isSuccess());
    }
    @IsTest static void precision(){
        List<PricebookEntry> p=catalog();P10_CommercialService.Output o=create();o=add(o,p[2].Id,1,'c');o=add(o,p[3].Id,1,'d');o=add(o,p[4].Id,1,'e');P10_CommercialService.Output q=run(command('CREATE_QUOTE',o.recordId,o.version,'q'));
        for(Integer n=2;n<5;n++){P10_CommercialService.Input i=command('SAVE_LINE',q.recordId,q.version,'e'+n);i.entryId=p[n].Id;i.quantity=1;i.discount=20;i.justification='P10 Precisión';q=run(i);}
        Assert.areEqual(47.976,[SELECT TotalPrice FROM Quote WHERE Id=:q.recordId].TotalPrice);Decimal visible=0;for(QuoteLineItem l:[SELECT TotalPrice FROM QuoteLineItem WHERE QuoteId=:q.recordId])visible+=l.TotalPrice.setScale(2,RoundingMode.HALF_UP);Assert.areEqual(47.97,visible);Assert.isTrue(q.detail.contains('Total estándar: 47.98'));Assert.isTrue(q.detail.contains('neto estándar 15.99'));
    }
    @IsTest static void bulkGuard200(){
        List<PricebookEntry> p=catalog();List<Product2> extra=new List<Product2>();for(Integer n=0;n<15;n++)extra.add(new Product2(Name='P10 Extra '+n,IsActive=true));insert extra;List<PricebookEntry> extraPrices=new List<PricebookEntry>();for(Product2 item:extra)extraPrices.add(new PricebookEntry(Pricebook2Id=Test.getStandardPricebookId(),Product2Id=item.Id,UnitPrice=100,IsActive=true));insert extraPrices;p.addAll(extraPrices);List<Opportunity> opps=new List<Opportunity>();P10_CommercialService.writing=true;
        for(Integer n=0;n<10;n++)opps.add(new Opportunity(Name='P10 Masivo '+n,StageName='Prospecting',CloseDate=Date.today(),Pricebook2Id=Test.getStandardPricebookId(),P10_Managed__c=true,P10_Version__c=1));insert opps;
        List<Quote> quotes=new List<Quote>();for(Opportunity o:opps)quotes.add(new Quote(Name='P10 Masivo',OpportunityId=o.Id,Pricebook2Id=o.Pricebook2Id,Status='Draft',P10_Managed__c=true,P10_Version__c=1));insert quotes;
        List<QuoteLineItem> lines=new List<QuoteLineItem>();for(Integer n=0;n<200;n++)lines.add(new QuoteLineItem(QuoteId=quotes[n/20].Id,PricebookEntryId=p[Math.mod(n,20)].Id,Quantity=1,UnitPrice=100,Discount=0,P10_Key__c=quotes[n/20].Id+':'+p[Math.mod(n,20)].Id));insert lines;P10_CommercialService.writing=false;
        Test.startTest();for(QuoteLineItem l:lines)l.Quantity=2;Database.SaveResult[] results=Database.update(lines,false);Test.stopTest();for(Database.SaveResult r:results)Assert.isFalse(r.isSuccess());Assert.areEqual(200,[SELECT COUNT() FROM QuoteLineItem WHERE Quantity=1]);
    }
    @IsTest static void rollbackAfterQuoteInsert(){
        List<PricebookEntry> p=catalog();P10_CommercialService.Output o=create();o=add(o,p[0].Id,1,'a');OpportunityLineItem source=[SELECT Id FROM OpportunityLineItem WHERE OpportunityId=:o.recordId];P10_CommercialService.writing=true;source.UnitPrice=0;update source;P10_CommercialService.writing=false;
        try{run(command('CREATE_QUOTE',o.recordId,o.version,'rollback'));Assert.fail('Fallo intermedio esperado');}catch(DmlException ex){Assert.isTrue(ex.getMessage().contains('P10:'));}
        Assert.areEqual(0,[SELECT COUNT() FROM Quote WHERE OpportunityId=:o.recordId]);Assert.areEqual(o.version,[SELECT P10_Version__c FROM Opportunity WHERE Id=:o.recordId].P10_Version__c);
    }
    @IsTest static void catalogRestrictions(){
        List<PricebookEntry> p=catalog();P10_CommercialService.Output o=create();P10_CommercialService.Input a=command('ADD_OPP',o.recordId,o.version,'inactive');a.entryId=p[0].Id;a.quantity=1;
        update new PricebookEntry(Id=p[0].Id,IsActive=false);denied(a,'inactivos');update new PricebookEntry(Id=p[0].Id,IsActive=true,UnitPrice=0);denied(a,'inactivos');update new PricebookEntry(Id=p[0].Id,UnitPrice=100);
        update new Pricebook2(Id=Test.getStandardPricebookId(),IsActive=false);denied(a,'inactivos');update new Pricebook2(Id=Test.getStandardPricebookId(),IsActive=true);
        Pricebook2 other=new Pricebook2(Name='P10 Lista incompatible',IsActive=true);insert other;PricebookEntry foreign=new PricebookEntry(Pricebook2Id=other.Id,Product2Id=p[0].Product2Id,UnitPrice=100,IsActive=true);insert foreign;a.entryId=foreign.Id;denied(a,'incompatibles');
        denied(command('APPROVE',o.recordId,o.version,'future'),'no disponible');
    }
    @IsTest static void roundingTie(){
        List<PricebookEntry> p=catalog();update new PricebookEntry(Id=p[0].Id,UnitPrice=0.05);P10_CommercialService.Output o=create();o=add(o,p[0].Id,1,'tie');P10_CommercialService.Output q=run(command('CREATE_QUOTE',o.recordId,o.version,'q'));P10_CommercialService.Input edit=command('SAVE_LINE',q.recordId,q.version,'tie-edit');edit.entryId=p[0].Id;edit.quantity=1;edit.discount=10;q=run(edit);Decimal raw=[SELECT TotalPrice FROM Quote WHERE Id=:q.recordId].TotalPrice;Assert.areEqual(0.045,raw);Assert.areEqual(0.05,raw.setScale(2,RoundingMode.HALF_UP));Assert.isTrue(q.detail.contains('0.05'));
    }
    @IsTest static void directUnmarkedQuote(){
        List<PricebookEntry> p=catalog();System.runAs(new User(Id=UserInfo.getUserId())){P10_CommercialService.Output o=create();Database.SaveResult raw=Database.insert(new Opportunity(Name='Intento sin marca',StageName='Prospecting',CloseDate=Date.today()),false);Assert.isFalse(raw.isSuccess());Database.SaveResult r=Database.insert(new Quote(Name='P10 Intento directo',OpportunityId=o.recordId,Pricebook2Id=Test.getStandardPricebookId(),Status='Approved'),false);Assert.isFalse(r.isSuccess());Assert.areEqual(0,[SELECT COUNT() FROM Quote WHERE OpportunityId=:o.recordId]);
        }
    }
    @IsTest static void restorationAndReparenting(){
        Id book=Test.getStandardPricebookId();update new Pricebook2(Id=book,IsActive=true);
        P10_CommercialService.writing=true;Opportunity parent=new Opportunity(Name='P10 Restauración',StageName='Prospecting',CloseDate=Date.today(),Pricebook2Id=book);insert parent;
        Quote historical=new Quote(Name='P10 Anterior',OpportunityId=parent.Id,Pricebook2Id=book,Status='Draft');insert historical;delete historical;P10_CommercialService.writing=false;
        P10_CommercialService.writing=true;parent.P10_Managed__c=true;parent.P10_Version__c=1;update parent;P10_CommercialService.writing=false;
        Assert.isFalse(Database.undelete(historical,false).isSuccess());Quote removed=[SELECT IsDeleted FROM Quote WHERE Id=:historical.Id ALL ROWS];Assert.isTrue(removed.IsDeleted);
        P10_CommercialService.writing=true;Quote managed=new Quote(Name='P10 Protegido',OpportunityId=parent.Id,Pricebook2Id=book,Status='Draft',P10_Managed__c=true,P10_Version__c=1);insert managed;P10_CommercialService.writing=false;
        P10_CommercialService.writing=true;Opportunity other=new Opportunity(Name='P10 Otro padre',StageName='Prospecting',CloseDate=Date.today(),Pricebook2Id=book);insert other;P10_CommercialService.writing=false;
        Assert.isFalse(Database.update(new Quote(Id=managed.Id,OpportunityId=other.Id),false).isSuccess());Assert.isFalse(Database.update(new Quote(Id=managed.Id,P10_Managed__c=false),false).isSuccess());Assert.areEqual(parent.Id,[SELECT OpportunityId FROM Quote WHERE Id=:managed.Id].OpportunityId);
    }
    @IsTest static void noPermission(){
        Profile minimal=[SELECT Id FROM Profile WHERE Name='Minimum Access - Salesforce' LIMIT 1];User u=new User(ProfileId=minimal.Id,Username='p10-'+System.now().getTime()+'@example.invalid',Email='p10@example.invalid',LastName='P10 Restricción',Alias='p10test',TimeZoneSidKey='Europe/Madrid',LocaleSidKey='es_ES',EmailEncodingKey='UTF-8',LanguageLocaleKey='es');insert u;
        System.runAs(u){P10_CommercialService.Input i=command('READ',null,null,null);denied(i,'función comercial');}
    }
}
