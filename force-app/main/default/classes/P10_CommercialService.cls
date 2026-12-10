public with sharing class P10_CommercialService {
    public class CommercialException extends Exception {}
    public static final Integer MAX_LINES = 200;
    @TestVisible private static Boolean writing = false;
    public static Boolean isControlledWrite() { return writing; }
    public class Input {
        @InvocableVariable(required=true) public String action;
        @InvocableVariable public Id recordId;
        @InvocableVariable public Id entryId;
        @InvocableVariable public Decimal quantity;
        @InvocableVariable public Decimal discount;
        @InvocableVariable public String justification;
        @InvocableVariable public String name;
        @InvocableVariable public Date closeDate;
        @InvocableVariable public Decimal expectedVersion;
        @InvocableVariable public String requestKey;
        @InvocableVariable public String priceDigest;
        @InvocableVariable public Boolean confirmed;
        @InvocableVariable public String decisionReason;
        @InvocableVariable public Id targetOpportunityId;
        @InvocableVariable public Decimal expectedOpportunityVersion;
        @InvocableVariable public Id expectedCurrentQuoteId;
        @InvocableVariable public String previewDigest;
        @InvocableVariable public String outcomeReason;
        @InvocableVariable public Decimal applicationPage;
    }
    public class Output {
        @InvocableVariable public Id recordId;
        @InvocableVariable public Decimal version;
        @InvocableVariable public String detail;
        @InvocableVariable public String priceDigest;
        @InvocableVariable public String status;
        @InvocableVariable public String mode;
        @InvocableVariable public Id originId;
        @InvocableVariable public Id successorId;
        @InvocableVariable public Id opportunityId;
        @InvocableVariable public Decimal opportunityVersion;
        @InvocableVariable public Id currentQuoteId;
        @InvocableVariable public Id applicationId;
        @InvocableVariable public String previewDigest;
        @InvocableVariable public String outcome;
        @InvocableVariable public Boolean historicalReceipt;
        @InvocableVariable public Decimal nextApplicationPage;
        @InvocableVariable public Decimal applicationRows;
    }
    @InvocableMethod(label='Acción comercial controlada' description='Gestiona oportunidades, revisión y resultados comerciales con autorización, versión y repetición segura.')
    public static List<Output> execute(List<Input> inputs) {
        require(inputs != null && inputs.size() == 1, 'Comercial: ejecute una acción comercial por transacción.');
        Savepoint sp = Database.setSavepoint();
        try { List<Output> result = new List<Output>{dispatch(inputs[0])}; Database.releaseSavepoint(sp); return result; }
        catch (Exception ex) { Database.rollback(sp); Database.releaseSavepoint(sp); throw ex; }
        finally { writing = false;draftRemoval=null; }
    }
    private static Output dispatch(Input i) {
        require(i != null, 'Comercial: solicitud vacía.');
        Boolean sell = FeatureManagement.checkPermission('P10_Sell');
        Boolean read = sell || FeatureManagement.checkPermission('P10_Supervise');
        require(read, 'Comercial: función comercial necesaria.');
        if(new Set<String>{'PREVIEW_APPLY','ACCEPT_AND_APPLY','NO_ACCEPT','READ_APPLICATION','READ_APPLICATIONS'}.contains(i.action))return P10_ApplicationService.perform(i);
        if(new Set<String>{'SUBMIT','APPROVE','REJECT','NEW_REVISION','READ_REVIEW'}.contains(i.action))return P10_ReviewService.perform(i);
        if(i.action == 'READ'){if(i.recordId!=null && i.recordId.getSObjectType()==Schema.Quote.SObjectType)return P10_ReviewService.readQuote(i.recordId,false);Output out=view(i.recordId,sell && !FeatureManagement.checkPermission('P10_Supervise'));out.mode=sell?'OPPORTUNITY':'READ_ONLY';P10_ApplicationService.decorateOpportunity(out,i.recordId);return out;}
        require(sell, 'Comercial: acción reservada a comercial.');
        require(new Set<String>{'CREATE_OPP','ADD_OPP','CREATE_QUOTE','SAVE_LINE','REFRESH','REMOVE_LINE'}.contains(i.action), 'Comercial: acción no disponible.');
        require(!String.isBlank(i.requestKey) && i.requestKey.length() <= 120, 'Comercial: clave de solicitud obligatoria, hasta 120 caracteres.');
        Opportunity opp; Quote quote;
        if(i.action != 'CREATE_OPP') {
            require(i.recordId != null, 'Comercial: seleccione un registro.');
            // USER_MODE autoriza el registro antes del bloqueo privilegiado de sus campos técnicos.
            if(i.recordId.getSObjectType() == Schema.Opportunity.SObjectType) {
                opp = [SELECT Id, OwnerId, P10_Managed__c, P10_Version__c, Pricebook2Id, P10_CurrentQuote__c, Name FROM Opportunity WHERE Id=:i.recordId WITH USER_MODE];
                require(opp.OwnerId == UserInfo.getUserId() && opp.P10_Managed__c, 'Comercial: oportunidad propia requerida.');
                opp = [SELECT Id, OwnerId, P10_Managed__c, P10_Version__c, Pricebook2Id, P10_CurrentQuote__c, Name FROM Opportunity WHERE Id=:i.recordId WITH SYSTEM_MODE FOR UPDATE];
                require(opp.OwnerId == UserInfo.getUserId() && opp.P10_Managed__c, 'Comercial: propietario cambiado; recargue.');
                require(i.action == 'ADD_OPP' || i.action == 'CREATE_QUOTE', 'Comercial: acción incompatible con oportunidad.');
                require(Schema.sObjectType.Opportunity.isUpdateable(), 'Comercial: falta permiso de edición de oportunidades.');
            } else {
                require(i.recordId.getSObjectType() == Schema.Quote.SObjectType, 'Comercial: tipo de registro incompatible.');
                quote = [SELECT Id, OpportunityId, Opportunity.OwnerId, P10_Managed__c, P10_Version__c, Status, Pricebook2Id FROM Quote WHERE Id=:i.recordId WITH USER_MODE];
                require(quote.Opportunity.OwnerId == UserInfo.getUserId() && quote.P10_Managed__c, 'Comercial: borrador propio requerido.');
                Opportunity parentLock=[SELECT Id,OwnerId FROM Opportunity WHERE Id=:quote.OpportunityId WITH SYSTEM_MODE FOR UPDATE];
                require(parentLock.OwnerId==UserInfo.getUserId(),'Comercial: propietario cambiado; recargue.');
                quote = [SELECT Id, OpportunityId, Opportunity.OwnerId, P10_Managed__c, P10_Version__c, Status, Pricebook2Id FROM Quote WHERE Id=:i.recordId WITH SYSTEM_MODE FOR UPDATE];
                require(quote.Opportunity.OwnerId == UserInfo.getUserId() && quote.P10_Managed__c, 'Comercial: borrador propio requerido; recargue.');
                require(i.action == 'SAVE_LINE' || i.action == 'REFRESH' || i.action == 'REMOVE_LINE', 'Comercial: acción incompatible con presupuesto.');
                require(Schema.sObjectType.Quote.isUpdateable(), 'Comercial: falta permiso de edición de presupuestos.');
            }
        }
        String key = digest(UserInfo.getUserId()+'|'+i.action+'|'+String.valueOf(i.recordId)+'|'+i.requestKey);
        String payload = digest(JSON.serialize(new List<Object>{i.action,String.valueOf(i.recordId),String.valueOf(i.entryId),canonicalNumber(i.quantity),canonicalNumber(i.discount),i.justification,i.name,i.closeDate,canonicalNumber(i.expectedVersion),i.priceDigest,i.confirmed}));
        List<P10_Request__c> previous = [SELECT P10_Hash__c, P10_Result__c, P10_Response__c FROM P10_Request__c WHERE P10_Key__c=:key WITH SYSTEM_MODE];
        if(!previous.isEmpty()) {
            require(previous[0].P10_Hash__c == payload, 'Comercial: clave reutilizada con contenido diferente.');
            // view revalida permiso, propiedad y acceso también en cada repetición.
            view((Id)previous[0].P10_Result__c, true);
            return (Output)JSON.deserialize(previous[0].P10_Response__c,Output.class);
        }
        Decimal current = opp != null ? opp.P10_Version__c : quote != null ? quote.P10_Version__c : null;
        if(i.action != 'CREATE_OPP') require(i.expectedVersion != null && current == i.expectedVersion, 'Comercial: información obsoleta. Recargue antes de guardar.');
        if(opp!=null)require(opp.P10_CurrentQuote__c==null,'Comercial: hay una propuesta aplicada. Abra la propuesta vigente y cree una revisión sucesora; no se copian productos descontados como un presupuesto nuevo.');
        if(quote!=null)require(P10_ReviewService.isDraft(quote.Status),'Comercial: el contenido enviado es inmutable; cree una nueva revisión.');
        writing = true;
        Id result;
        if(i.action == 'CREATE_OPP') {
            require(Schema.sObjectType.Opportunity.isCreateable(), 'Comercial: falta permiso de creación de oportunidades.');
            require(!String.isBlank(i.name) && i.name.length() <= 100 && i.closeDate != null, 'Comercial: nombre y fecha de cierre obligatorios.');
            List<Pricebook2> books = [SELECT Id FROM Pricebook2 WHERE IsStandard=true AND IsActive=true WITH USER_MODE];
            require(books.size() == 1, 'Comercial: lista estándar activa no disponible.');
            Opportunity o = new Opportunity(Name=i.name,CloseDate=i.closeDate,StageName='Prospecting',Pricebook2Id=books[0].Id,P10_Managed__c=true,P10_Version__c=1);
            insert as system o; result=o.Id;
        } else if(i.action == 'ADD_OPP') {
            require(Schema.sObjectType.OpportunityLineItem.isCreateable() && Schema.sObjectType.OpportunityLineItem.isUpdateable(), 'Comercial: permiso de productos de oportunidad necesario.');
            validate(i.quantity,0,null);
            PricebookEntry p = entry(i.entryId,opp.Pricebook2Id);
            List<OpportunityLineItem> lines = [SELECT Id,UnitPrice FROM OpportunityLineItem WHERE OpportunityId=:opp.Id AND PricebookEntryId=:p.Id WITH USER_MODE];
            OpportunityLineItem l = new OpportunityLineItem(OpportunityId=opp.Id,PricebookEntryId=p.Id,Quantity=i.quantity,UnitPrice=p.UnitPrice,P10_Key__c=opp.Id+':'+p.Id);
            if(lines.isEmpty()) { require([SELECT COUNT() FROM OpportunityLineItem WHERE OpportunityId=:opp.Id WITH USER_MODE] < MAX_LINES,'Comercial: máximo de 200 líneas de oportunidad.'); insert as system l; } else { l.Id=lines[0].Id; l.UnitPrice=lines[0].UnitPrice; update as system l; }
            opp.P10_Version__c++; update as system opp; result=opp.Id;
        } else if(i.action == 'CREATE_QUOTE') {
            require(Schema.sObjectType.Quote.isCreateable() && Schema.sObjectType.QuoteLineItem.isCreateable(), 'Comercial: permiso de creación de presupuesto y líneas necesario.');
            List<OpportunityLineItem> source = [SELECT PricebookEntryId,Quantity,UnitPrice,Discount,P10_Justification__c FROM OpportunityLineItem WHERE OpportunityId=:opp.Id WITH USER_MODE];
            require(!source.isEmpty(), 'Comercial: incorpore productos primero.'); require(source.size()<=MAX_LINES,'Comercial: máximo de 200 líneas para crear un presupuesto.');
            Set<Id> ids=new Set<Id>(); for(OpportunityLineItem l:source) ids.add(l.PricebookEntryId);
            Map<Id,PricebookEntry> catalog=entries(ids,opp.Pricebook2Id);
            Quote q=new Quote(Name=opp.Name,OpportunityId=opp.Id,Pricebook2Id=opp.Pricebook2Id,Status=P10_ReviewService.draftStatus(),P10_Managed__c=true,P10_Version__c=1);
            insert as system q;
            List<QuoteLineItem> lines=new List<QuoteLineItem>();
            for(OpportunityLineItem l:source) {
                validate(l.Quantity,l.Discount==null?0:l.Discount,l.P10_Justification__c); PricebookEntry p=catalog.get(l.PricebookEntryId); require(p!=null,'Comercial: producto no disponible.');
                QuoteLineItem ql=new QuoteLineItem(QuoteId=q.Id,PricebookEntryId=p.Id,Quantity=l.Quantity,UnitPrice=l.UnitPrice,Discount=l.Discount==null?0:l.Discount,P10_Justification__c=l.P10_Justification__c,P10_Key__c=q.Id+':'+p.Id);
                snapshot(ql,p);lines.add(ql);
            }
            insert as system lines; opp.P10_Version__c++; update as system opp; result=q.Id;
        } else if(i.action == 'SAVE_LINE') {
            require(Schema.sObjectType.QuoteLineItem.isCreateable() && Schema.sObjectType.QuoteLineItem.isUpdateable(), 'Comercial: permiso de edición de líneas necesario.');
            validate(i.quantity,i.discount,i.justification);
            List<QuoteLineItem> lines=[SELECT Id,UnitPrice FROM QuoteLineItem WHERE QuoteId=:quote.Id AND PricebookEntryId=:i.entryId WITH USER_MODE];
            if(lines.isEmpty()) {
                require([SELECT COUNT() FROM QuoteLineItem WHERE QuoteId=:quote.Id WITH USER_MODE] < MAX_LINES,'Comercial: máximo de 200 líneas de presupuesto.');
                PricebookEntry p=entry(i.entryId,quote.Pricebook2Id);
                QuoteLineItem l=new QuoteLineItem(QuoteId=quote.Id,PricebookEntryId=p.Id,Quantity=i.quantity,Discount=i.discount,UnitPrice=p.UnitPrice,P10_Justification__c=i.justification,P10_Key__c=quote.Id+':'+p.Id);
                snapshot(l,p); insert as system l;
            } else {
                // Los registros históricos se pueden editar aunque el catálogo está inactivo; el precio no cambia.
                require(lines[0].UnitPrice>0,'Comercial: precio histórico inválido.');
                QuoteLineItem l=new QuoteLineItem(Id=lines[0].Id,Quantity=i.quantity,Discount=i.discount,P10_Justification__c=i.justification);
                update as system l;
            }
            quote.P10_Version__c++;update as system quote;result=quote.Id;
        } else if(i.action == 'REMOVE_LINE') {
            List<QuoteLineItem> selected=[SELECT Id,QuoteId,PricebookEntryId FROM QuoteLineItem WHERE QuoteId=:quote.Id AND PricebookEntryId=:i.entryId WITH USER_MODE];require(selected.size()==1,'Comercial: línea de borrador no disponible.');draftRemoval=selected[0];try{delete as system selected[0];}finally{draftRemoval=null;}quote.P10_Version__c++;update as system quote;result=quote.Id;
        } else {
            require(Schema.sObjectType.QuoteLineItem.isUpdateable(), 'Comercial: falta permiso de líneas.');
            require(i.confirmed == true && !String.isBlank(i.priceDigest), 'Comercial: confirme las diferencias antes de actualizar precios.');
            List<QuoteLineItem> lines=quoteLines(quote.Id);
            Set<Id> ids=new Set<Id>();for(QuoteLineItem l:lines)ids.add(l.PricebookEntryId);
            Map<Id,PricebookEntry> catalog=entries(ids,quote.Pricebook2Id);
            require(i.priceDigest == priceHash(lines,catalog), 'Comercial: catálogo cambiado. Recargue y confirme las nuevas diferencias.');
            for(QuoteLineItem l:lines){PricebookEntry p=catalog.get(l.PricebookEntryId);require(p!=null,'Comercial: producto inactivo; no se puede actualizar.');l.UnitPrice=p.UnitPrice;snapshot(l,p);}
            update as system lines;quote.P10_Version__c++;update as system quote;result=quote.Id;
        }
        writing=false;
        Output response=view(result,true);
        persistRequest(new P10_Request__c(P10_Key__c=key,P10_Hash__c=payload,P10_Result__c=String.valueOf(result),P10_Response__c=JSON.serialize(response)));
        return response;
    }
    public static void validate(Decimal quantity,Decimal discount,String reason) {
        require(quantity != null && quantity>0 && quantity==quantity.setScale(0), 'Comercial: cantidad entera positiva requerida.');
        require(discount != null && discount>=0 && discount<=20 && discount==discount.setScale(2), 'Comercial: descuento entre 0 y 20 con hasta dos decimales.');
        require(discount<=10 || !String.isBlank(reason), 'Comercial: justificación obligatoria para descuentos superiores al 10 %.');
        require(reason==null || reason.length()<=255,'Comercial: justificación de hasta 255 caracteres.');
    }
    private static PricebookEntry entry(Id id,Id book) {Map<Id,PricebookEntry> found=entries(new Set<Id>{id},book);require(found.containsKey(id),'Comercial: producto, entrada o lista no disponible.');return found.get(id);}
    private static Map<Id,PricebookEntry> entries(Set<Id> ids,Id book) {
        Map<Id,PricebookEntry> found=new Map<Id,PricebookEntry>([SELECT Id,UnitPrice,Product2.Name,Product2.ProductCode,Product2.Description FROM PricebookEntry WHERE Id IN :ids AND Pricebook2Id=:book AND IsActive=true AND Pricebook2.IsActive=true AND Product2.IsActive=true AND Product2.ProductCode LIKE 'P10-%' AND UnitPrice>0 WITH USER_MODE ORDER BY Id]);
        require(found.size()==ids.size(),'Comercial: producto, entrada o lista inactivos o incompatibles.');return found;
    }
    private static void snapshot(QuoteLineItem l,PricebookEntry p){l.P10_ProductName__c=p.Product2.Name;l.P10_ProductCode__c=p.Product2.ProductCode;l.P10_Description__c=p.Product2.Description;}
    private static List<QuoteLineItem> quoteLines(Id id){return [SELECT Id,PricebookEntryId,Quantity,Discount,UnitPrice,TotalPrice,P10_ProductName__c,P10_ProductCode__c,P10_Description__c,P10_Justification__c FROM QuoteLineItem WHERE QuoteId=:id WITH USER_MODE ORDER BY PricebookEntryId];}
    private static String priceHash(List<QuoteLineItem> lines,Map<Id,PricebookEntry> catalog){List<Object> values=new List<Object>();for(QuoteLineItem l:lines){PricebookEntry p=catalog.get(l.PricebookEntryId);values.add(new List<Object>{l.Id,l.UnitPrice,l.P10_ProductName__c,l.P10_ProductCode__c,l.P10_Description__c,p==null?null:p.UnitPrice,p==null?null:p.Product2.Name,p==null?null:p.Product2.ProductCode,p==null?null:p.Product2.Description});}return digest(JSON.serialize(values));}
    private static Output view(Id id,Boolean own) {
        require(id!=null,'Comercial: registro necesario.');Output out=new Output();out.recordId=id;
        if(id.getSObjectType()==Schema.Opportunity.SObjectType){
            Opportunity o=[SELECT Id,OwnerId,Name,Amount,P10_Version__c,P10_Managed__c FROM Opportunity WHERE Id=:id WITH USER_MODE];
            require(o.P10_Managed__c && (!own || o.OwnerId==UserInfo.getUserId()),'Comercial: oportunidad fuera de ámbito.');out.version=o.P10_Version__c;out.detail=o.Name+' | Importe oportunidad: '+(o.Amount==null?0:o.Amount).setScale(2,RoundingMode.HALF_UP)+' EUR'+' | Versión: '+out.version;
            List<OpportunityLineItem> products=Database.queryWithBinds('SELECT PricebookEntryId,Quantity,UnitPrice,Discount,TotalPrice,Product2.Name FROM OpportunityLineItem WHERE OpportunityId=:parentId ORDER BY Id',new Map<String,Object>{'parentId'=>id},AccessLevel.USER_MODE);
            for(OpportunityLineItem l:products)out.detail+='\n'+l.Product2.Name+' | cantidad '+l.Quantity.setScale(0)+' | precio bruto '+l.UnitPrice+' | descuento '+l.Discount+' % | neto estándar '+l.TotalPrice;
        } else {
            require(id.getSObjectType()==Schema.Quote.SObjectType,'Comercial: registro incompatible.');
            Quote q=[SELECT Id,Opportunity.OwnerId,Name,TotalPrice,Status,P10_Version__c,P10_Managed__c FROM Quote WHERE Id=:id WITH USER_MODE];
            require(q.P10_Managed__c && (!own || q.Opportunity.OwnerId==UserInfo.getUserId()),'Comercial: presupuesto fuera de ámbito.');out.version=q.P10_Version__c;out.detail=q.Name+' | Estado: '+(q.Status=='Draft'?'Borrador':q.Status)+' | Total estándar: '+q.TotalPrice.setScale(2,RoundingMode.HALF_UP)+' EUR | Base sin redondeo: '+q.TotalPrice+' | Versión: '+out.version;
            List<QuoteLineItem> lines=quoteLines(id);Set<Id> ids=new Set<Id>();for(QuoteLineItem l:lines)ids.add(l.PricebookEntryId);
            Map<Id,PricebookEntry> catalog=new Map<Id,PricebookEntry>([SELECT Id,UnitPrice,IsActive,Pricebook2.IsActive,Product2.IsActive,Product2.Name,Product2.ProductCode,Product2.Description FROM PricebookEntry WHERE Id IN :ids WITH USER_MODE ORDER BY Id]);
            out.priceDigest=priceHash(lines,catalog);
            for(QuoteLineItem l:lines){PricebookEntry p=catalog.get(l.PricebookEntryId);out.detail+='\n'+l.P10_ProductCode__c+' · '+l.P10_ProductName__c+' | cantidad '+l.Quantity.setScale(0)+' | precio histórico '+l.UnitPrice+' EUR | descuento '+l.Discount+' % | neto estándar '+l.TotalPrice.setScale(2,RoundingMode.HALF_UP)+' EUR | motivo '+(String.isBlank(l.P10_Justification__c)?'No requerida':l.P10_Justification__c);
                if(p!=null && (p.UnitPrice!=l.UnitPrice || p.Product2.Name!=l.P10_ProductName__c || p.Product2.ProductCode!=l.P10_ProductCode__c || p.Product2.Description!=l.P10_Description__c))out.detail+=' | CAMBIO CATÁLOGO: '+p.UnitPrice+' / '+p.Product2.Name+' / '+p.Product2.ProductCode+' / '+p.Product2.Description;
                if(p==null || !p.IsActive || !p.Product2.IsActive || !p.Pricebook2.IsActive)out.detail+=' | CATÁLOGO NO DISPONIBLE';
            }
            out.detail+='\nEl total estándar agrega valores antes del redondeo. La suma de importes visibles de línea puede diferir en céntimos. La edición no modifica la oportunidad.';
        }return out;
    }
    public static Output describeDraft(Id id){
        require(FeatureManagement.checkPermission('P10_Sell') || FeatureManagement.checkPermission('P10_Supervise'),'Comercial: función comercial necesaria.');
        Quote q=[SELECT Status FROM Quote WHERE Id=:id WITH USER_MODE];require(P10_ReviewService.isDraft(q.Status),'Comercial: utilice la consulta del contenido enviado.');
        return view(id,FeatureManagement.checkPermission('P10_Sell') && !FeatureManagement.checkPermission('P10_Supervise'));
    }
    private static QuoteLineItem draftRemoval;
    public static Boolean draftDeletionAllowed(SObject row){return draftRemoval!=null && row.getSObjectType()==Schema.QuoteLineItem.SObjectType && row.get('Id')==draftRemoval.Id && row.get('QuoteId')==draftRemoval.QuoteId && row.get('PricebookEntryId')==draftRemoval.PricebookEntryId;}
    private static P10_Request__c requestPermit;
    private static void persistRequest(P10_Request__c row){requestPermit=row;try{insert as system row;}finally{requestPermit=null;}}
    public static Boolean requestAllowed(P10_Request__c row){return requestPermit!=null && row.Id==null && row.P10_Key__c==requestPermit.P10_Key__c && row.P10_Hash__c==requestPermit.P10_Hash__c && row.P10_Result__c==requestPermit.P10_Result__c && row.P10_Response__c==requestPermit.P10_Response__c;}
    private static String canonicalNumber(Decimal value){
        if(value==null)return null;String plain=value.toPlainString();
        if(plain.contains('.')){while(plain.endsWith('0'))plain=plain.left(plain.length()-1);if(plain.endsWith('.'))plain=plain.left(plain.length()-1);}
        return plain;
    }
    private static String digest(String value){return EncodingUtil.convertToHex(Crypto.generateDigest('SHA-256',Blob.valueOf(value)));}
    private static void require(Boolean ok,String message){if(!ok)throw new CommercialException(message);}
}
