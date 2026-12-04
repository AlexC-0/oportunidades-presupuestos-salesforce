@IsTest
private class P10_ReviewServiceTest {
    @TestSetup static void actors(){
        Id profile=[SELECT Id FROM Profile WHERE Name='Minimum Access - Salesforce' LIMIT 1].Id;
        List<User> users=new List<User>();
        for(String alias:new List<String>{'p10rsel','p10rrev','p10rboth'})users.add(new User(ProfileId=profile,Username='p10-review-'+alias+'-'+System.now().getTime()+'@example.invalid',Email='p10-review@example.invalid',LastName='P10 '+alias,Alias=alias,TimeZoneSidKey='Europe/Madrid',LocaleSidKey='es_ES',EmailEncodingKey='UTF-8',LanguageLocaleKey='es'));
        insert users;Map<String,Id> permissions=new Map<String,Id>();for(PermissionSet p:[SELECT Id,Name FROM PermissionSet WHERE Name IN ('P10_Commercial','P10_Supervisor')])permissions.put(p.Name,p.Id);
        List<PermissionSetAssignment> assignments=new List<PermissionSetAssignment>();for(User u:users){if(u.Alias!='p10rrev')assignments.add(new PermissionSetAssignment(AssigneeId=u.Id,PermissionSetId=permissions.get('P10_Commercial')));if(u.Alias!='p10rsel')assignments.add(new PermissionSetAssignment(AssigneeId=u.Id,PermissionSetId=permissions.get('P10_Supervisor')));}insert assignments;
    }
    private static User actor(String alias){return [SELECT Id FROM User WHERE Alias=:alias LIMIT 1];}
    private static P10_CommercialService.Input input(String action,Id id,Decimal version,String key){P10_CommercialService.Input i=new P10_CommercialService.Input();i.action=action;i.recordId=id;i.expectedVersion=version;i.requestKey=key;return i;}
    private static P10_CommercialService.Output run(User u,P10_CommercialService.Input i){P10_CommercialService.Output out;System.runAs(u){out=P10_CommercialService.execute(new List<P10_CommercialService.Input>{i})[0];}return out;}
    private static void denied(User u,P10_CommercialService.Input i,String message){try{run(u,i);Assert.fail('Se esperaba denegación');}catch(P10_CommercialService.CommercialException e){Assert.isTrue(e.getMessage().contains(message),e.getMessage());}}
    private class Fixture { User seller;Id opportunity;Id quote;Id entryA;Id entryB;Id productA;Decimal version; }
    private static Fixture fixture(String who,Boolean share){
        Fixture f=new Fixture();f.seller=actor(who);Id book=Test.getStandardPricebookId();update new Pricebook2(Id=book,IsActive=true);
        List<Product2> products=new List<Product2>{new Product2(Name='P10 Revisión A',ProductCode='P10-RVA',Description='Contenido histórico A',IsActive=true),new Product2(Name='P10 Revisión B',ProductCode='P10-RVB',Description='Contenido histórico B',IsActive=true)};insert products;f.productA=products[0].Id;
        List<PricebookEntry> entries=new List<PricebookEntry>{new PricebookEntry(Pricebook2Id=book,Product2Id=products[0].Id,UnitPrice=100,IsActive=true),new PricebookEntry(Pricebook2Id=book,Product2Id=products[1].Id,UnitPrice=50,IsActive=true)};insert entries;f.entryA=entries[0].Id;f.entryB=entries[1].Id;
        P10_CommercialService.Input create=input('CREATE_OPP',null,null,'opp');create.name='P10 Revisión ficticia';create.closeDate=Date.today().addDays(30);P10_CommercialService.Output o=run(f.seller,create);f.opportunity=o.recordId;
        for(Integer n=0;n<2;n++){P10_CommercialService.Input add=input('ADD_OPP',o.recordId,o.version,'add'+n);add.entryId=entries[n].Id;add.quantity=n==0?2:1;o=run(f.seller,add);}
        P10_CommercialService.Output q=run(f.seller,input('CREATE_QUOTE',o.recordId,o.version,'quote'));f.quote=q.recordId;
        P10_CommercialService.Input edit=input('SAVE_LINE',q.recordId,q.version,'discount');edit.entryId=f.entryA;edit.quantity=2;edit.discount=10;q=run(f.seller,edit);f.version=q.version;
        if(share)insert new OpportunityShare(OpportunityId=f.opportunity,UserOrGroupId=actor('p10rrev').Id,OpportunityAccessLevel='Read',RowCause=Schema.OpportunityShare.RowCause.Manual);
        return f;
    }
    @IsTest static void fullReviewAndNewRevision(){
        Fixture f=fixture('p10rsel',true);User reviewer=actor('p10rrev');Test.startTest();
        P10_CommercialService.Input submit=input('SUBMIT',f.quote,f.version,'submit');P10_CommercialService.Output sent=run(f.seller,submit);Assert.areEqual(sent.version,run(f.seller,submit).version);
        P10_CommercialService.Input approve=input('APPROVE',f.quote,sent.version,'decision');approve.decisionReason='P10 Condiciones conformes';P10_CommercialService.Output decided=run(reviewer,approve);Assert.areEqual(decided.version,run(reviewer,approve).version);
        update new PricebookEntry(Id=f.entryA,UnitPrice=125);
        P10_CommercialService.Input next=input('NEW_REVISION',f.quote,decided.version,'next');P10_CommercialService.Output draft=run(f.seller,next);Assert.areEqual(draft.recordId,run(f.seller,next).recordId);next.requestKey='next-again';Assert.areEqual(draft.recordId,run(f.seller,next).recordId);
        Test.stopTest();Quote origin=[SELECT Status,TotalPrice,P10_SubmittedBy__c,P10_DecidedBy__c,P10_DecisionReason__c,P10_Version__c FROM Quote WHERE Id=:f.quote];Quote successor=[SELECT Status,TotalPrice,P10_Origin__c,P10_Revision__c FROM Quote WHERE Id=:draft.recordId];
        Assert.isTrue(P10_ReviewService.isApproved(origin.Status));Assert.areEqual(230,origin.TotalPrice);Assert.areEqual(f.seller.Id,origin.P10_SubmittedBy__c);Assert.areEqual(reviewer.Id,origin.P10_DecidedBy__c);Assert.areEqual('P10 Condiciones conformes',origin.P10_DecisionReason__c);Assert.areEqual(decided.version,origin.P10_Version__c);
        Assert.isTrue(P10_ReviewService.isDraft(successor.Status));Assert.areEqual(f.quote,successor.P10_Origin__c);Assert.areEqual(2,successor.P10_Revision__c);Assert.areEqual(275,successor.TotalPrice);Assert.areEqual(250,[SELECT Amount FROM Opportunity WHERE Id=:f.opportunity].Amount);Assert.areEqual(1,[SELECT COUNT() FROM Quote WHERE P10_Origin__c=:f.quote]);
    }
    @IsTest static void rejectAndResubmit(){
        Fixture f=fixture('p10rsel',true);User reviewer=actor('p10rrev');Test.startTest();P10_CommercialService.Output q=run(f.seller,input('SUBMIT',f.quote,f.version,'submit'));
        P10_CommercialService.Input decision=input('REJECT',f.quote,q.version,'reject');decision.decisionReason='P10 Revisar propuesta';q=run(reviewer,decision);P10_CommercialService.Output next=run(f.seller,input('NEW_REVISION',f.quote,q.version,'new'));
        P10_CommercialService.Input edit=input('SAVE_LINE',next.recordId,next.version,'edit');edit.entryId=f.entryA;edit.quantity=3;edit.discount=10;next=run(f.seller,edit);next=run(f.seller,input('SUBMIT',next.recordId,next.version,'send-again'));Test.stopTest();
        Assert.isTrue(P10_ReviewService.isPending([SELECT Status FROM Quote WHERE Id=:next.recordId].Status));Assert.isTrue(P10_ReviewService.isRejected([SELECT Status FROM Quote WHERE Id=:f.quote].Status));Assert.areEqual(230,[SELECT TotalPrice FROM Quote WHERE Id=:f.quote].TotalPrice);
    }
    @IsTest static void sameIdentityCannotDecide(){
        Fixture f=fixture('p10rboth',false);Test.startTest();P10_CommercialService.Output sent=run(f.seller,input('SUBMIT',f.quote,f.version,'submit'));
        for(String action:new List<String>{'APPROVE','REJECT'}){P10_CommercialService.Input d=input(action,f.quote,sent.version,action);d.decisionReason='P10 Motivo';denied(f.seller,d,'misma identidad');}Test.stopTest();
        Assert.isTrue(P10_ReviewService.isPending([SELECT Status FROM Quote WHERE Id=:f.quote].Status));
    }
    @IsTest static void accessStateVersionAndReplay(){
        Fixture f=fixture('p10rsel',true);User reviewer=actor('p10rrev');Test.startTest();P10_CommercialService.Input submit=input('SUBMIT',f.quote,f.version,'submit');P10_CommercialService.Output sent=run(f.seller,submit);
        submit.decisionReason='contenido distinto';denied(f.seller,submit,'contenido diferente');submit.decisionReason=null;submit.requestKey='new-send';submit.expectedVersion=sent.version;denied(f.seller,submit,'solo un borrador');
        P10_CommercialService.Input d=input('APPROVE',f.quote,sent.version-1,'old');d.decisionReason='P10 Motivo';denied(reviewer,d,'obsoleta');d.expectedVersion=sent.version;d.decisionReason=null;denied(reviewer,d,'motivo de decisión');d.decisionReason='P10 Motivo';d.requestKey='ok';P10_CommercialService.Output approved=run(reviewer,d);d.decisionReason='Cambio';denied(reviewer,d,'contenido diferente');d.requestKey='other';d.expectedVersion=approved.version;denied(reviewer,d,'en revisión');Test.stopTest();
    }
    @IsTest static void noAccessOutsideScope(){
        Fixture f=fixture('p10rsel',false);User reviewer=actor('p10rrev');Test.startTest();denied(reviewer,input('READ_REVIEW',f.quote,null,null),'no accesible');denied(reviewer,input('APPROVE',f.quote,f.version,'outside'),'no accesible');denied(reviewer,input('SUBMIT',f.quote,f.version,'wrong-role'),'función comercial');denied(actor('p10rboth'),input('SUBMIT',f.quote,f.version,'outside-seller'),'no accesible');Test.stopTest();
    }
    @IsTest static void submissionRejectsCatalogAndEmpty(){
        Fixture f=fixture('p10rsel',true);Test.startTest();update new PricebookEntry(Id=f.entryA,UnitPrice=101);denied(f.seller,input('SUBMIT',f.quote,f.version,'drift'),'diferencias');update new PricebookEntry(Id=f.entryA,UnitPrice=100,IsActive=false);denied(f.seller,input('SUBMIT',f.quote,f.version,'inactive'),'inactivos');System.runAs(f.seller){P10_CommercialService.writing=true;Quote empty=new Quote(Name='P10 Vacío',OpportunityId=f.opportunity,Pricebook2Id=Test.getStandardPricebookId(),Status='Draft',P10_Managed__c=true,P10_Version__c=1);insert empty;P10_CommercialService.writing=false;denied(f.seller,input('SUBMIT',empty.Id,1,'empty'),'al menos una línea');}Test.stopTest();Assert.isTrue(P10_ReviewService.isDraft([SELECT Status FROM Quote WHERE Id=:f.quote].Status));
    }
    @IsTest static void immutableFullContentSurvivesCatalog(){
        Fixture f=fixture('p10rsel',true);Integer length=Schema.Product2.Description.getDescribe().getLength();String description='';while(description.length()<length)description+='P10 contenido historico completo. ';description=description.left(length-1)+'Z';update new Product2(Id=f.productA,Description=description);
        P10_CommercialService.Output read=run(f.seller,input('READ',f.quote,null,null));P10_CommercialService.Input refresh=input('REFRESH',f.quote,f.version,'refresh');refresh.priceDigest=read.priceDigest;refresh.confirmed=true;read=run(f.seller,refresh);String savedDescription=[SELECT P10_Description__c FROM QuoteLineItem WHERE QuoteId=:f.quote AND PricebookEntryId=:f.entryA].P10_Description__c;Assert.areEqual(description,savedDescription,'La copia histórica debe conservar la descripción completa.');
        Test.startTest();read=run(f.seller,input('SUBMIT',f.quote,read.version,'submit'));String digest=[SELECT P10_ContentHash__c FROM Quote WHERE Id=:f.quote].P10_ContentHash__c;
        update new Product2(Id=f.productA,Description='P10 Cambiado después del envío',Name='P10 Nombre nuevo');update new PricebookEntry(Id=f.entryA,UnitPrice=150);
        P10_CommercialService.Output frozen=run(actor('p10rrev'),input('READ_REVIEW',f.quote,null,null));Assert.isTrue(frozen.detail.contains(description),'Descripción ausente del contenido consultado: '+description.length()+' caracteres; salida '+frozen.detail.length());Assert.isFalse(frozen.detail.contains('P10 Cambiado después del envío'));Assert.areEqual(digest,[SELECT P10_ContentHash__c FROM Quote WHERE Id=:f.quote].P10_ContentHash__c);Assert.areEqual(230,[SELECT TotalPrice FROM Quote WHERE Id=:f.quote].TotalPrice);
        QuoteLineItem line=[SELECT Id FROM QuoteLineItem WHERE QuoteId=:f.quote LIMIT 1];P10_CommercialService.writing=true;Assert.isFalse(Database.update(new QuoteLineItem(Id=line.Id,Quantity=99),false).isSuccess());Assert.isFalse(Database.update(new Quote(Id=f.quote,Name='P10 Alteración',P10_ContentHash__c='otro'),false).isSuccess());P10_CommercialService.writing=false;
        P10_Request__c ledger=[SELECT Id FROM P10_Request__c WHERE P10_Result__c=:f.quote LIMIT 1];Assert.isFalse(Database.update(new P10_Request__c(Id=ledger.Id,P10_Hash__c='otro'),false).isSuccess());Assert.isFalse(Database.delete(ledger,false).isSuccess());Test.stopTest();
    }
    @IsTest static void rollbackAfterSubmissionAndClone(){
        Fixture f=fixture('p10rsel',true);Integer before=[SELECT COUNT() FROM P10_Request__c WHERE P10_Result__c=:f.quote];Test.startTest();P10_ReviewService.failAfterMutation=true;denied(f.seller,input('SUBMIT',f.quote,f.version,'fail'),'fallo transaccional');P10_ReviewService.failAfterMutation=false;Quote unchanged=[SELECT Status,P10_Version__c,P10_SubmittedBy__c FROM Quote WHERE Id=:f.quote];Assert.isTrue(P10_ReviewService.isDraft(unchanged.Status));Assert.areEqual(f.version,unchanged.P10_Version__c);Assert.isNull(unchanged.P10_SubmittedBy__c);Assert.areEqual(before,[SELECT COUNT() FROM P10_Request__c WHERE P10_Result__c=:f.quote]);
        P10_CommercialService.Output sent=run(f.seller,input('SUBMIT',f.quote,f.version,'ok'));P10_CommercialService.Input d=input('APPROVE',f.quote,sent.version,'approve');d.decisionReason='P10 Motivo';P10_ReviewService.failAfterMutation=true;denied(actor('p10rrev'),d,'fallo transaccional');P10_ReviewService.failAfterMutation=false;Quote pending=[SELECT Status,P10_DecidedBy__c,P10_Version__c FROM Quote WHERE Id=:f.quote];Assert.isTrue(P10_ReviewService.isPending(pending.Status));Assert.isNull(pending.P10_DecidedBy__c);Assert.areEqual(sent.version,pending.P10_Version__c);sent=run(actor('p10rrev'),d);P10_ReviewService.failAfterMutation=true;denied(f.seller,input('NEW_REVISION',f.quote,sent.version,'fail-clone'),'fallo transaccional');P10_ReviewService.failAfterMutation=false;Assert.areEqual(0,[SELECT COUNT() FROM Quote WHERE P10_Origin__c=:f.quote]);Test.stopTest();
    }
    @IsTest static void unavailableSuccessorIsAtomic(){
        Fixture f=fixture('p10rsel',true);Test.startTest();P10_CommercialService.Output q=run(f.seller,input('SUBMIT',f.quote,f.version,'submit'));P10_CommercialService.Input d=input('APPROVE',f.quote,q.version,'d');d.decisionReason='P10 Motivo';q=run(actor('p10rrev'),d);update new Product2(Id=f.productA,IsActive=false);denied(f.seller,input('NEW_REVISION',f.quote,q.version,'new'),'No se crea una revisión parcial');Assert.areEqual(0,[SELECT COUNT() FROM Quote WHERE P10_Origin__c=:f.quote]);Test.stopTest();
    }
    @IsTest static void bulkReviewAndLedgerDenial200(){
        Fixture f=fixture('p10rsel',true);List<Quote> quotes=new List<Quote>();P10_CommercialService.writing=true;for(Integer n=0;n<200;n++)quotes.add(new Quote(Name='P10 Lote '+n,OpportunityId=f.opportunity,Pricebook2Id=Test.getStandardPricebookId(),Status='Draft',P10_Managed__c=true,P10_Version__c=1));insert quotes;P10_CommercialService.writing=false;
        Test.startTest();for(Quote q:quotes){q.Status='Approved';q.P10_DecisionReason__c='P10 Intento directo';}for(Database.SaveResult r:Database.update(quotes,false))Assert.isFalse(r.isSuccess());List<P10_Request__c> requests=new List<P10_Request__c>();for(Integer n=0;n<200;n++)requests.add(new P10_Request__c(P10_Key__c='P10-Direct-'+n,P10_Hash__c='P10-Hash'));for(Database.SaveResult r:Database.insert(requests,false))Assert.isFalse(r.isSuccess());Test.stopTest();Assert.areEqual(200,[SELECT COUNT() FROM Quote WHERE Id IN :quotes AND Status='Draft']);
    }
}
