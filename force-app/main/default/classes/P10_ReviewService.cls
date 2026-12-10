public with sharing class P10_ReviewService {
    private static final String HEADER = 'SELECT Id,Name,OwnerId,OpportunityId,Opportunity.OwnerId,Opportunity.Name,Pricebook2Id,Status,Description,ExpirationDate,Tax,ShippingHandling,Subtotal,Discount,TotalPrice,GrandTotal,P10_Managed__c,P10_Version__c,P10_Origin__c,P10_SuccessorKey__c,P10_Revision__c,P10_Currency__c,P10_SubmittedBy__c,P10_RequesterName__c,P10_SubmittedAt__c,P10_SubmittedVersion__c,P10_OpportunityName__c,P10_ContentHash__c,P10_DecidedBy__c,P10_DeciderName__c,P10_DecidedAt__c,P10_DecisionReason__c,P10_ReviewedVersion__c FROM Quote WHERE Id=:recordId';
    private static final Set<String> AUTO_FIELDS = new Set<String>{'Id','IsDeleted','CreatedDate','CreatedById','LastModifiedDate','LastModifiedById','SystemModstamp','LastViewedDate','LastReferencedDate','QuoteNumber','Subtotal','Discount','TotalPrice','GrandTotal','LineItemCount','IsSyncing','ListPrice','SortOrder'};
    private static Map<Id,Map<String,Object>> headerPermits = new Map<Id,Map<String,Object>>();
    private static Set<Id> derivedRoots=new Set<Id>();
    private static Quote newQuotePermit;
    private static Map<String,Object> newQuoteFields;
    private static Map<Id,Map<String,Object>> linePermits = new Map<Id,Map<String,Object>>();
    private static P10_Request__c requestPermit;
    @TestVisible private static Boolean failAfterMutation = false;

    public static Boolean isDraft(String value) { return value=='Draft' || value=='Borrador'; }
    public static Boolean isPending(String value) { return value=='In Review' || value=='En revisión'; }
    public static Boolean isApproved(String value) { return value=='Approved' || value=='Aprobado'; }
    public static Boolean isRejected(String value) { return value=='Rejected' || value=='Rechazado'; }
    public static Boolean isFinal(String value) { return isApproved(value) || isRejected(value); }
    public static String draftStatus() { return activeStatus('Draft','Borrador'); }
    private static String activeStatus(String english,String spanish) {
        for(Schema.PicklistEntry e:Schema.Quote.Status.getDescribe().getPicklistValues())
            if(e.isActive() && (e.getValue()==english || e.getValue()==spanish)) return e.getValue();
        throw new P10_CommercialService.CommercialException('Comercial: estado estándar necesario no disponible: '+spanish);
    }
    private static void require(Boolean value,String message) { if(!value)throw new P10_CommercialService.CommercialException(message); }
    private static String hash(String value) { return EncodingUtil.convertToHex(Crypto.generateDigest('SHA-256',Blob.valueOf(value))); }
    private static String number(Decimal value) {
        if(value==null)return null;String plain=value.toPlainString();
        if(plain.contains('.')){while(plain.endsWith('0'))plain=plain.left(plain.length()-1);if(plain.endsWith('.'))plain=plain.left(plain.length()-1);}
        return plain;
    }
    private static Datetime nowSeconds() { Datetime n=System.now();return Datetime.newInstanceGmt(n.yearGmt(),n.monthGmt(),n.dayGmt(),n.hourGmt(),n.minuteGmt(),n.secondGmt()); }
    private static Quote quote(Id recordId,System.AccessLevel mode,Boolean lockRow) {
        List<Quote> found=Database.queryWithBinds(HEADER+(lockRow?' FOR UPDATE':''),new Map<String,Object>{'recordId'=>recordId},mode);
        require(found.size()==1,'Comercial: presupuesto no accesible.');return found[0];
    }
    private static void authorizeRead(Quote q) {
        Boolean sell=FeatureManagement.checkPermission('P10_Sell');
        Boolean supervise=FeatureManagement.checkPermission('P10_Supervise');
        require((sell || supervise) && q.P10_Managed__c,'Comercial: presupuesto fuera del ámbito comercial.');
        require(supervise || q.Opportunity.OwnerId==UserInfo.getUserId(),'Comercial: presupuesto propio requerido.');
    }
    private static List<QuoteLineItem> lines(Id id) {
        return [SELECT Id,QuoteId,PricebookEntryId,Quantity,UnitPrice,Discount,TotalPrice,P10_Key__c,P10_ProductName__c,P10_ProductCode__c,P10_Description__c,P10_Justification__c FROM QuoteLineItem WHERE QuoteId=:id WITH USER_MODE ORDER BY PricebookEntryId,Id];
    }
    private static Map<Id,PricebookEntry> catalog(List<QuoteLineItem> source,Id book) {
        Set<Id> ids=new Set<Id>();for(QuoteLineItem l:source)ids.add(l.PricebookEntryId);
        Map<Id,PricebookEntry> prices=new Map<Id,PricebookEntry>([SELECT Id,Pricebook2Id,IsActive,UnitPrice,Product2.Name,Product2.ProductCode,Product2.Description,Product2.IsActive,Pricebook2.IsActive FROM PricebookEntry WHERE Id IN :ids WITH USER_MODE]);
        for(QuoteLineItem l:source){
            P10_CommercialService.validate(l.Quantity,l.Discount,l.P10_Justification__c);
            PricebookEntry p=prices.get(l.PricebookEntryId);
            require(p!=null && p.Pricebook2Id==book && p.IsActive && p.Pricebook2.IsActive && p.Product2.IsActive && p.UnitPrice>0 && p.Product2.ProductCode!=null && p.Product2.ProductCode.startsWith('P10-'),'Comercial: producto, entrada o lista inactivos o incompatibles. No se crea una revisión parcial.');
            require(l.UnitPrice!=null && l.UnitPrice>0,'Comercial: precio histórico inválido.');
        }
        return prices;
    }
    private static Boolean changed(QuoteLineItem l,PricebookEntry p) {
        return l.UnitPrice!=p.UnitPrice || l.P10_ProductName__c!=p.Product2.Name || l.P10_ProductCode__c!=p.Product2.ProductCode || l.P10_Description__c!=p.Product2.Description;
    }
    private static String contentHash(Quote q,List<QuoteLineItem> source) {
        List<Object> items=new List<Object>();for(QuoteLineItem l:source)items.add(new List<Object>{l.Id,l.PricebookEntryId,l.P10_Key__c,l.P10_ProductName__c,l.P10_ProductCode__c,l.P10_Description__c,number(l.Quantity),number(l.UnitPrice),number(l.Discount),l.P10_Justification__c,number(l.TotalPrice)});
        return hash(JSON.serialize(new List<Object>{'P10-REVIEW-1',q.Id,q.Name,q.OwnerId,q.OpportunityId,q.P10_OpportunityName__c,q.Pricebook2Id,q.Description,q.ExpirationDate,number(q.Tax),number(q.ShippingHandling),number(q.Subtotal),number(q.Discount),number(q.TotalPrice),number(q.GrandTotal),q.P10_Origin__c,number(q.P10_Revision__c),q.P10_Currency__c,q.P10_SubmittedBy__c,q.P10_RequesterName__c,q.P10_SubmittedAt__c,number(q.P10_SubmittedVersion__c),items}));
    }
    private static void integrity(Quote q,List<QuoteLineItem> source) {
        require(q.P10_SubmittedBy__c!=null && !String.isBlank(q.P10_ContentHash__c) && q.P10_ContentHash__c==contentHash(q,source),'Comercial: el contenido enviado no supera la comprobación de integridad.');
    }
    private static String statusLabel(String status) {
        return isDraft(status)?'Borrador':isPending(status)?'En revisión':isApproved(status)?'Aprobado':isRejected(status)?'Rechazado':status;
    }
    private static void flags(P10_CommercialService.Output out,Quote q) {
        Boolean own=q.Opportunity.OwnerId==UserInfo.getUserId() && q.OwnerId==UserInfo.getUserId();Boolean seller=FeatureManagement.checkPermission('P10_Sell');
        Boolean reviewer=FeatureManagement.checkPermission('P10_Review') && q.Opportunity.OwnerId!=UserInfo.getUserId() && q.OwnerId!=UserInfo.getUserId() && q.P10_SubmittedBy__c!=UserInfo.getUserId();
        out.status=q.Status;out.originId=q.P10_Origin__c;
        out.mode=isDraft(q.Status)?(seller&&own?'DRAFT':'READ_ONLY'):isPending(q.Status)&&reviewer?'REVIEWER':isFinal(q.Status)&&seller&&own?'DECIDED_OWNER':'HISTORY_READONLY';
    }
    private static String summary(Quote q) {
        return q.Name+' | Estado: '+statusLabel(q.Status)+' | Total estándar: '+q.TotalPrice.setScale(2,RoundingMode.HALF_UP)+' EUR | Base sin redondeo: '+q.TotalPrice+' | Revisión: '+(q.P10_Revision__c==null?1:q.P10_Revision__c)+' | Versión: '+q.P10_Version__c;
    }
    public static P10_CommercialService.Output readQuote(Id id,Boolean fullContent) {
        Quote q=quote(id,AccessLevel.USER_MODE,false);authorizeRead(q);
        if(isDraft(q.Status)) {
            require(!fullContent,'Comercial: el borrador todavía no tiene contenido enviado.');
            P10_CommercialService.Output out=P10_CommercialService.describeDraft(id);
            flags(out,q);out.detail+='\nRevisión comercial: '+(q.P10_Revision__c==null?1:q.P10_Revision__c);
            if(q.P10_Origin__c!=null){Quote origin=quote(q.P10_Origin__c,AccessLevel.USER_MODE,false);authorizeRead(origin);List<QuoteLineItem> oldLines=lines(origin.Id);integrity(origin,oldLines);Map<Id,QuoteLineItem> oldByEntry=new Map<Id,QuoteLineItem>();for(QuoteLineItem l:oldLines)oldByEntry.put(l.PricebookEntryId,l);out.detail+='\nOrigen: '+origin.Name+' · '+statusLabel(origin.Status)+' · revisión '+origin.P10_Revision__c;for(QuoteLineItem l:lines(q.Id)){QuoteLineItem previous=oldByEntry.get(l.PricebookEntryId);if(previous!=null && (l.UnitPrice!=previous.UnitPrice || l.P10_ProductName__c!=previous.P10_ProductName__c || l.P10_ProductCode__c!=previous.P10_ProductCode__c || l.P10_Description__c!=previous.P10_Description__c))out.detail+='\nDIFERENCIA CON ORIGEN · '+l.P10_ProductCode__c+': precio '+previous.UnitPrice+' → '+l.UnitPrice+'; nombre, código o descripción conservados en el origen y consultables en su contenido enviado.';}}
            P10_ApplicationService.decorate(out,id);return out;
        }
        List<QuoteLineItem> source=lines(id);integrity(q,source);
        P10_CommercialService.Output out=new P10_CommercialService.Output();out.recordId=id;out.version=q.P10_Version__c;flags(out,q);out.detail=summary(q);
        out.detail+='\nEnviado por '+q.P10_RequesterName__c+' el '+q.P10_SubmittedAt__c.format('dd/MM/yyyy HH:mm:ss')+' · versión sometida '+q.P10_SubmittedVersion__c+' · oportunidad conservada: '+q.P10_OpportunityName__c+' · moneda '+q.P10_Currency__c;
        if(fullContent)out.detail+='\nCabecera: '+q.Name+' | Descripción: '+(q.Description==null?'':q.Description)+' | Caducidad: '+q.ExpirationDate+' | Impuestos: '+q.Tax+' | Gastos: '+q.ShippingHandling+' | Subtotal: '+q.Subtotal+' | Total final estándar: '+q.GrandTotal;
        for(QuoteLineItem l:source){out.detail+='\n'+l.P10_ProductCode__c+' · '+l.P10_ProductName__c+' | cantidad '+l.Quantity.setScale(0)+' | precio '+l.UnitPrice+' EUR | descuento '+l.Discount+' % | motivo '+(l.P10_Justification__c==null?'No requerido':l.P10_Justification__c)+' | neto '+l.TotalPrice.setScale(2,RoundingMode.HALF_UP)+' EUR | base precisa '+l.TotalPrice;if(fullContent)out.detail+='\nDescripción histórica íntegra: '+(l.P10_Description__c==null?'':l.P10_Description__c);}
        if(q.P10_DecidedBy__c!=null)out.detail+='\nDecisión: '+statusLabel(q.Status)+' por '+q.P10_DeciderName__c+' el '+q.P10_DecidedAt__c.format('dd/MM/yyyy HH:mm:ss')+' sobre versión '+q.P10_ReviewedVersion__c+'\nMotivo de decisión: '+q.P10_DecisionReason__c;
        List<Quote> successors=[SELECT Id,Name FROM Quote WHERE P10_Origin__c=:id WITH USER_MODE];if(!successors.isEmpty()){out.successorId=successors[0].Id;out.detail+='\nRevisión sucesora: '+successors[0].Name;}
        out.detail+='\nContenido conservado e integridad comprobada. Las variaciones posteriores del catálogo no modifican esta revisión. La aprobación no aplica cambios a la oportunidad.';
        P10_ApplicationService.decorate(out,id);return out;
    }
    public static void verifyReviewed(Id id){Quote q=quote(id,AccessLevel.USER_MODE,false);authorizeRead(q);require(!isDraft(q.Status),'Comercial: contenido enviado necesario.');integrity(q,lines(id));}
    public static P10_CommercialService.Output perform(P10_CommercialService.Input input) {
        Savepoint sp=Database.setSavepoint();
        try{P10_CommercialService.Output out=dispatch(input);Database.releaseSavepoint(sp);return out;}
        catch(Exception ex){Database.rollback(sp);Database.releaseSavepoint(sp);throw ex;}
        finally{headerPermits.clear();derivedRoots.clear();newQuotePermit=null;newQuoteFields=null;linePermits.clear();requestPermit=null;}
    }
    private static P10_CommercialService.Output dispatch(P10_CommercialService.Input i) {
        require(i!=null && i.recordId!=null && i.recordId.getSObjectType()==Schema.Quote.SObjectType,'Comercial: acción no disponible para este tipo de registro.');
        if(i.action=='READ_REVIEW')return readQuote(i.recordId,true);
        require(new Set<String>{'SUBMIT','APPROVE','REJECT','NEW_REVISION'}.contains(i.action),'Comercial: acción no disponible.');
        Boolean decision=i.action=='APPROVE'||i.action=='REJECT';
        require(FeatureManagement.checkPermission(decision?'P10_Review':'P10_Sell'),decision?'Comercial: permiso específico de decisión necesario.':'Comercial: función comercial necesaria.');
        Quote visible=quote(i.recordId,AccessLevel.USER_MODE,false);authorizeRead(visible);
        if(!decision)require(visible.Opportunity.OwnerId==UserInfo.getUserId() && visible.OwnerId==UserInfo.getUserId(),'Comercial: presupuesto propio requerido.');
        require(!String.isBlank(i.requestKey) && i.requestKey.length()<=120,'Comercial: clave de solicitud obligatoria, hasta 120 caracteres.');
        // Orden compartido con las ediciones de borrador: oportunidad y después presupuesto.
        Opportunity parent=[SELECT Id,OwnerId,P10_Version__c FROM Opportunity WHERE Id=:visible.OpportunityId WITH SYSTEM_MODE FOR UPDATE];
        Quote q=quote(i.recordId,AccessLevel.SYSTEM_MODE,true);authorizeRead(q);derivedRoots.add(parent.Id);derivedRoots.add(q.Id);
        if(decision)require(parent.OwnerId!=UserInfo.getUserId() && q.OwnerId!=UserInfo.getUserId() && q.P10_SubmittedBy__c!=UserInfo.getUserId(),'Comercial: no se permite decidir una propuesta propia o solicitada por la misma identidad.');
        else require(parent.OwnerId==UserInfo.getUserId() && q.OwnerId==UserInfo.getUserId(),'Comercial: propietario cambiado; recargue.');
        String key=hash(UserInfo.getUserId()+'|'+i.action+'|'+i.recordId+'|'+i.requestKey);
        String payload=hash(JSON.serialize(new List<Object>{i.action,i.recordId,i.entryId,number(i.quantity),number(i.discount),i.justification,i.name,i.closeDate,number(i.expectedVersion),i.priceDigest,i.confirmed,i.decisionReason}));
        List<P10_Request__c> previous=[SELECT P10_Hash__c,P10_Result__c,P10_Response__c FROM P10_Request__c WHERE P10_Key__c=:key WITH SYSTEM_MODE];
        if(!previous.isEmpty()){require(previous[0].P10_Hash__c==payload,'Comercial: clave reutilizada con contenido diferente.');Quote prior=quote((Id)previous[0].P10_Result__c,AccessLevel.USER_MODE,false);authorizeRead(prior);return (P10_CommercialService.Output)JSON.deserialize(previous[0].P10_Response__c,P10_CommercialService.Output.class);}
        require(i.expectedVersion!=null && q.P10_Version__c==i.expectedVersion,'Comercial: información obsoleta. Recargue antes de guardar.');
        Id result=q.Id;
        if(i.action=='SUBMIT') {
            require(isDraft(q.Status),'Comercial: solo un borrador puede enviarse a revisión.');require(Schema.sObjectType.Quote.isUpdateable(),'Comercial: edición de presupuesto necesaria para enviar.');
            List<QuoteLineItem> source=lines(q.Id);require(!source.isEmpty(),'Comercial: el presupuesto necesita al menos una línea válida.');Map<Id,PricebookEntry> prices=catalog(source,q.Pricebook2Id);
            for(QuoteLineItem l:source)require(!changed(l,prices.get(l.PricebookEntryId)),'Comercial: existen diferencias de catálogo pendientes. Actualice precios y contenido explícitamente antes de enviar.');
            q.P10_SubmittedBy__c=UserInfo.getUserId();q.P10_RequesterName__c=UserInfo.getName();q.P10_SubmittedAt__c=nowSeconds();q.P10_SubmittedVersion__c=q.P10_Version__c;q.P10_Revision__c=q.P10_Revision__c==null?1:q.P10_Revision__c;q.P10_Currency__c='EUR';q.P10_OpportunityName__c=q.Opportunity.Name;q.Status=activeStatus('In Review','En revisión');q.P10_Version__c++;q.P10_ContentHash__c=contentHash(q,source);
            updateHeader(q,new Set<String>{'Status','P10_Version__c','P10_SubmittedBy__c','P10_RequesterName__c','P10_SubmittedAt__c','P10_SubmittedVersion__c','P10_Revision__c','P10_Currency__c','P10_OpportunityName__c','P10_ContentHash__c'});
            integrity(quote(q.Id,AccessLevel.USER_MODE,false),lines(q.Id));
        } else if(decision) {
            require(isPending(q.Status),'Comercial: la decisión requiere un presupuesto en revisión.');
            require(!String.isBlank(i.decisionReason) && i.decisionReason.length()<=4000,'Comercial: motivo de decisión obligatorio, hasta 4000 caracteres.');
            integrity(q,lines(q.Id));
            Quote change=new Quote(Id=q.Id,Status=i.action=='APPROVE'?activeStatus('Approved','Aprobado'):activeStatus('Rejected','Rechazado'),P10_Version__c=q.P10_Version__c+1,P10_DecidedBy__c=UserInfo.getUserId(),P10_DeciderName__c=UserInfo.getName(),P10_DecidedAt__c=nowSeconds(),P10_DecisionReason__c=i.decisionReason,P10_ReviewedVersion__c=q.P10_SubmittedVersion__c);
            updateHeader(change,new Set<String>{'Status','P10_Version__c','P10_DecidedBy__c','P10_DeciderName__c','P10_DecidedAt__c','P10_DecisionReason__c','P10_ReviewedVersion__c'});
            integrity(quote(q.Id,AccessLevel.USER_MODE,false),lines(q.Id));
        } else {
            require(isFinal(q.Status),'Comercial: la nueva revisión requiere un origen aprobado o rechazado.');
            require(Schema.sObjectType.Quote.isCreateable() && Schema.sObjectType.QuoteLineItem.isCreateable() && Schema.sObjectType.Opportunity.isUpdateable(),'Comercial: creación comercial necesaria para una revisión sucesora.');
            List<QuoteLineItem> source=lines(q.Id);integrity(q,source);
            List<Quote> successors=[SELECT Id FROM Quote WHERE P10_SuccessorKey__c=:q.Id WITH USER_MODE];
            if(!successors.isEmpty())result=successors[0].Id;
            else {
                Map<Id,PricebookEntry> prices=catalog(source,q.Pricebook2Id);
                Quote successor=new Quote(Name='Revisión '+(q.P10_Revision__c+1)+' · '+q.P10_OpportunityName__c,OpportunityId=q.OpportunityId,Pricebook2Id=q.Pricebook2Id,Description=q.Description,ExpirationDate=q.ExpirationDate,Tax=q.Tax,ShippingHandling=q.ShippingHandling,Status=draftStatus(),P10_Managed__c=true,P10_Version__c=1,P10_Origin__c=q.Id,P10_SuccessorKey__c=String.valueOf(q.Id),P10_Revision__c=q.P10_Revision__c+1,P10_Currency__c='EUR',P10_Outcome__c='Pendiente');
                newQuotePermit=successor;newQuoteFields=values(successor,new Set<String>{'Name','OpportunityId','Pricebook2Id','Description','ExpirationDate','Tax','ShippingHandling','Status','P10_Managed__c','P10_Version__c','P10_Origin__c','P10_SuccessorKey__c','P10_Revision__c','P10_Currency__c','P10_Outcome__c'});
                try{insert as system successor;derivedRoots.add(successor.Id);}finally{newQuotePermit=null;newQuoteFields=null;}
                List<QuoteLineItem> copies=new List<QuoteLineItem>();
                for(QuoteLineItem l:source){PricebookEntry p=prices.get(l.PricebookEntryId);QuoteLineItem copy=new QuoteLineItem(QuoteId=successor.Id,PricebookEntryId=p.Id,Quantity=l.Quantity,UnitPrice=p.UnitPrice,Discount=l.Discount,P10_Justification__c=l.P10_Justification__c,P10_Key__c=successor.Id+':'+p.Id,P10_ProductName__c=p.Product2.Name,P10_ProductCode__c=p.Product2.ProductCode,P10_Description__c=p.Product2.Description);copies.add(copy);linePermits.put(p.Id,values(copy,new Set<String>{'QuoteId','PricebookEntryId','Quantity','UnitPrice','Discount','P10_Justification__c','P10_Key__c','P10_ProductName__c','P10_ProductCode__c','P10_Description__c'}));}
                try{insert as system copies;}finally{linePermits.clear();}
                Opportunity version=new Opportunity(Id=parent.Id,P10_Version__c=parent.P10_Version__c+1);updateHeader(version,new Set<String>{'P10_Version__c'});result=successor.Id;
            }
        }
        if(Test.isRunningTest() && failAfterMutation)throw new P10_CommercialService.CommercialException('Comercial: fallo transaccional controlado.');
        Quote updated=quote(result,AccessLevel.USER_MODE,false);authorizeRead(updated);P10_CommercialService.Output out=new P10_CommercialService.Output();out.recordId=result;out.version=updated.P10_Version__c;flags(out,updated);out.detail=summary(updated)+'\nOperación confirmada. Abra el espacio comercial para consultar contenido, origen y decisión.';
        P10_Request__c request=new P10_Request__c(P10_Key__c=key,P10_Hash__c=payload,P10_Result__c=String.valueOf(result),P10_Response__c=JSON.serialize(out));requestPermit=request;
        try{insert as system request;}finally{requestPermit=null;}
        return out;
    }
    private static Map<String,Object> values(SObject row,Set<String> fields) {Map<String,Object> result=new Map<String,Object>();for(String field:fields)result.put(field,row.get(field));return result;}
    private static void updateHeader(SObject row,Set<String> fields) {
        headerPermits.put((Id)row.get('Id'),values(row,fields));try{if(fields.contains('P10_DecidedBy__c'))new DecisionWriter().applyDecision((Quote)row);else update as system row;}finally{headerPermits.remove((Id)row.get('Id'));}
    }
    private without sharing class DecisionWriter {
        public void applyDecision(Quote change) {
            require(FeatureManagement.checkPermission('P10_Review') && headerPermits.containsKey(change.Id),'Comercial: decisión sin autorización acotada.');
            Quote current=[SELECT Id,OwnerId,Status,P10_Version__c,P10_SubmittedBy__c,Opportunity.OwnerId FROM Quote WHERE Id=:change.Id WITH SYSTEM_MODE];
            require(isPending(current.Status) && current.P10_Version__c+1==change.P10_Version__c,'Comercial: decisión incompatible con estado o versión.');
            require(current.Opportunity.OwnerId!=UserInfo.getUserId() && current.OwnerId!=UserInfo.getUserId() && current.P10_SubmittedBy__c!=UserInfo.getUserId() && change.P10_DecidedBy__c==UserInfo.getUserId(),'Comercial: no se permite decidir una propuesta propia.');
            require((isApproved(change.Status)||isRejected(change.Status)) && !String.isBlank(change.P10_DecisionReason__c) && change.P10_DecisionReason__c.length()<=4000,'Comercial: decisión o motivo inválidos.');
            Set<String> allowed=new Set<String>{'Id','Status','P10_Version__c','P10_DecidedBy__c','P10_DeciderName__c','P10_DecidedAt__c','P10_DecisionReason__c','P10_ReviewedVersion__c'};
            for(String field:change.getPopulatedFieldsAsMap().keySet())require(allowed.contains(field),'Comercial: campo no permitido en una decisión.');
            update as system change;
        }
    }
    private static Boolean exact(SObject row,SObject old,Map<String,Object> expected) {
        if(expected==null)return false;
        for(String field:expected.keySet())if(row.get(field)!=expected.get(field))return false;
        Map<String,Schema.SObjectField> fields=row.getSObjectType().getDescribe().fields.getMap();
        for(Schema.SObjectField item:fields.values()){
            Schema.DescribeFieldResult d=item.getDescribe();String field=d.getName();
            if(AUTO_FIELDS.contains(field)||d.isCalculated()||d.isAutoNumber()||d.getType()==Schema.DisplayType.Address)continue;
            if(old==null && field=='OwnerId'){if(row.get(field)!=UserInfo.getUserId())return false;continue;}
            if(old!=null){if(row.get(field)!=old.get(field) && !expected.containsKey(field))return false;}
            else if(!expected.containsKey(field) && row.get(field)!=null && row.get(field)!=d.getDefaultValue())return false;
        }
        return true;
    }
    public static Boolean headerAllowed(SObject row,SObject old) {
        if(old==null)return newQuotePermit!=null && row.getSObjectType()==Schema.Quote.SObjectType && row.get('P10_SuccessorKey__c')==newQuotePermit.P10_SuccessorKey__c && exact(row,null,newQuoteFields);
        Id id=(Id)row.get('Id');
        if(headerPermits.containsKey(id))return exact(row,old,headerPermits.get(id));
        if(derivedRoots.contains(id)){if(row.getSObjectType()==Schema.Quote.SObjectType && !isDraft((String)old.get('Status')) && row.get('TotalPrice')!=old.get('TotalPrice'))return false;return exact(row,old,new Map<String,Object>());}
        return false;
    }
    public static Boolean lineAllowed(SObject row,SObject old) {
        return old==null && row.getSObjectType()==Schema.QuoteLineItem.SObjectType && exact(row,null,linePermits.get((Id)row.get('PricebookEntryId')));
    }
    public static Boolean requestAllowed(P10_Request__c row) {
        return requestPermit!=null && row.Id==null && row.P10_Key__c==requestPermit.P10_Key__c && row.P10_Hash__c==requestPermit.P10_Hash__c && row.P10_Result__c==requestPermit.P10_Result__c && row.P10_Response__c==requestPermit.P10_Response__c;
    }
}
