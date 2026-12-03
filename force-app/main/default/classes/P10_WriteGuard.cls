public without sharing class P10_WriteGuard {
    public static void check(List<SObject> rows,Map<Id,SObject> oldRows,Boolean deleting,Boolean restoring) {
        Schema.SObjectType kind=rows[0].getSObjectType();
        Boolean functional=FeatureManagement.checkPermission('P10_Sell') || FeatureManagement.checkPermission('P10_Supervise') || FeatureManagement.checkPermission('P10_Catalog');
        Set<Id> parents=new Set<Id>();Set<Id> quotesToSync=new Set<Id>();
        String parentField=kind==Schema.QuoteLineItem.SObjectType?'QuoteId':(kind==Schema.OpportunityLineItem.SObjectType || kind==Schema.Quote.SObjectType)?'OpportunityId':null;
        if(parentField!=null)for(SObject row:rows){parents.add((Id)row.get(parentField));if(oldRows!=null)parents.add((Id)oldRows.get((Id)row.get('Id')).get(parentField));}
        Set<Id> managedParents=new Set<Id>();
        if(kind==Schema.QuoteLineItem.SObjectType)for(Quote q:[SELECT Id FROM Quote WHERE Id IN :parents AND P10_Managed__c=true WITH SYSTEM_MODE])managedParents.add(q.Id);
        if(kind==Schema.OpportunityLineItem.SObjectType || kind==Schema.Quote.SObjectType)for(Opportunity o:[SELECT Id FROM Opportunity WHERE Id IN :parents AND P10_Managed__c=true WITH SYSTEM_MODE])managedParents.add(o.Id);
        if(kind==Schema.Opportunity.SObjectType)for(SObject row:rows)if(row.get('SyncedQuoteId')!=null)quotesToSync.add((Id)row.get('SyncedQuoteId'));
        Set<Id> managedQuotes=new Set<Id>();if(!quotesToSync.isEmpty())for(Quote q:[SELECT Id FROM Quote WHERE Id IN :quotesToSync AND P10_Managed__c=true WITH SYSTEM_MODE])managedQuotes.add(q.Id);
        for(SObject row:rows){
            SObject old=oldRows==null?null:oldRows.get((Id)row.get('Id'));
            Boolean managed=parentField==null?(row.get('P10_Managed__c')==true || (old!=null && old.get('P10_Managed__c')==true)):managedParents.contains((Id)row.get(parentField)) || (old!=null && managedParents.contains((Id)old.get(parentField)));
            if(kind==Schema.Opportunity.SObjectType && row.get('SyncedQuoteId')!=null && (managed || managedQuotes.contains((Id)row.get('SyncedQuoteId')))){row.addError('P10: sincronización continua no permitida.');continue;}
            if(kind==Schema.Quote.SObjectType) managed=managed || row.get('P10_Managed__c')==true || (old!=null && old.get('P10_Managed__c')==true);
            if(functional && !P10_CommercialService.isControlledWrite()){row.addError('P10: utilice las acciones controladas; no se admiten registros fuera del protocolo.');continue;}
            if(!managed)continue;
            if(deleting || restoring){row.addError('P10: eliminación y restauración no disponibles.');continue;}
            if(!P10_CommercialService.isControlledWrite())row.addError('P10: utilice las acciones controladas; la escritura directa no está permitida.');
            if(kind==Schema.Quote.SObjectType && (row.get('Status')!='Draft' || row.get('IsSyncing')==true))row.addError('P10: solo borrador sin sincronización.');
            if(kind==Schema.QuoteLineItem.SObjectType){
                try{P10_CommercialService.validate((Decimal)row.get('Quantity'),(Decimal)row.get('Discount'),(String)row.get('P10_Justification__c'));}
                catch(Exception ex){row.addError(ex.getMessage());}
                if((Decimal)row.get('UnitPrice')<=0)row.addError('P10: precio positivo requerido.');
            }
        }
    }
}
