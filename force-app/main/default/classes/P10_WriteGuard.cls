public without sharing class P10_WriteGuard {
    private static final Set<String> REVIEW_FIELDS=new Set<String>{'P10_Origin__c','P10_SuccessorKey__c','P10_Revision__c','P10_Currency__c','P10_SubmittedBy__c','P10_RequesterName__c','P10_SubmittedAt__c','P10_SubmittedVersion__c','P10_OpportunityName__c','P10_ContentHash__c','P10_DecidedBy__c','P10_DeciderName__c','P10_DecidedAt__c','P10_DecisionReason__c','P10_ReviewedVersion__c'};
    public static void check(List<SObject> rows,Map<Id,SObject> oldRows,Boolean deleting,Boolean restoring) {
        Schema.SObjectType kind=rows[0].getSObjectType();
        Boolean functional=FeatureManagement.checkPermission('P10_Sell') || FeatureManagement.checkPermission('P10_Supervise') || FeatureManagement.checkPermission('P10_Catalog') || FeatureManagement.checkPermission('P10_Review');
        Set<Id> parents=new Set<Id>();Set<Id> quotesToSync=new Set<Id>();
        String parentField=kind==Schema.QuoteLineItem.SObjectType?'QuoteId':(kind==Schema.OpportunityLineItem.SObjectType || kind==Schema.Quote.SObjectType)?'OpportunityId':null;
        if(parentField!=null)for(SObject row:rows){parents.add((Id)row.get(parentField));if(oldRows!=null)parents.add((Id)oldRows.get((Id)row.get('Id')).get(parentField));}
        Set<Id> managedParents=new Set<Id>();Map<Id,String> parentStates=new Map<Id,String>();Set<Id> appliedParents=new Set<Id>();
        if(kind==Schema.QuoteLineItem.SObjectType)for(Quote q:[SELECT Id,Status FROM Quote WHERE Id IN :parents AND P10_Managed__c=true WITH SYSTEM_MODE]){managedParents.add(q.Id);parentStates.put(q.Id,q.Status);}
        if(kind==Schema.OpportunityLineItem.SObjectType || kind==Schema.Quote.SObjectType)for(Opportunity o:[SELECT Id,P10_CurrentQuote__c FROM Opportunity WHERE Id IN :parents AND P10_Managed__c=true WITH SYSTEM_MODE]){managedParents.add(o.Id);if(o.P10_CurrentQuote__c!=null)appliedParents.add(o.Id);}
        if(kind==Schema.Opportunity.SObjectType)for(SObject row:rows)if(row.get('SyncedQuoteId')!=null)quotesToSync.add((Id)row.get('SyncedQuoteId'));
        Set<Id> managedQuotes=new Set<Id>();if(!quotesToSync.isEmpty())for(Quote q:[SELECT Id FROM Quote WHERE Id IN :quotesToSync AND P10_Managed__c=true WITH SYSTEM_MODE])managedQuotes.add(q.Id);
        for(SObject row:rows){
            SObject old=oldRows==null?null:oldRows.get((Id)row.get('Id'));
            Boolean managed=parentField==null?(row.get('P10_Managed__c')==true || (old!=null && old.get('P10_Managed__c')==true)):managedParents.contains((Id)row.get(parentField)) || (old!=null && managedParents.contains((Id)old.get(parentField)));
            if(kind==Schema.Opportunity.SObjectType && row.get('SyncedQuoteId')!=null && (managed || managedQuotes.contains((Id)row.get('SyncedQuoteId')))){row.addError('Comercial: sincronización continua no permitida.');continue;}
            if(kind==Schema.Quote.SObjectType){managed=managed || row.get('P10_Managed__c')==true || (old!=null && old.get('P10_Managed__c')==true);if(managed && row.get('IsSyncing')==true){row.addError('Comercial: sincronización continua no permitida.');continue;}}
            Boolean application=P10_ApplicationService.allowed(row,old,deleting,restoring);
            Boolean draftRemoval=deleting && !restoring && P10_CommercialService.draftDeletionAllowed(row);
            Boolean scoped=draftRemoval || application || !deleting && !restoring && (P10_ReviewService.headerAllowed(row,old) || P10_ReviewService.lineAllowed(row,old));
            if(functional && !P10_CommercialService.isControlledWrite() && !scoped){row.addError('Comercial: utilice las acciones controladas; no se admiten registros fuera del protocolo.');continue;}
            if(!managed)continue;
            if((deleting || restoring) && !application && !draftRemoval){row.addError('Comercial: eliminación y restauración no disponibles.');continue;}
            if(!scoped && P10_ApplicationService.protectedChange(row,old)){row.addError('Comercial: resultado, evidencia y referencias requieren su acción específica.');continue;}
            Boolean applied=kind==Schema.Opportunity.SObjectType?(row.get('P10_CurrentQuote__c')!=null || old!=null && old.get('P10_CurrentQuote__c')!=null):kind==Schema.OpportunityLineItem.SObjectType&&(appliedParents.contains((Id)row.get('OpportunityId')) || old!=null&&appliedParents.contains((Id)old.get('OpportunityId')));
            if(applied&&!scoped){row.addError('Comercial: productos y propuesta aplicada protegidos; prepare una revisión sucesora.');continue;}
            if(kind==Schema.QuoteLineItem.SObjectType){
                String current=parentStates.get((Id)row.get('QuoteId'));String before=old==null?null:parentStates.get((Id)old.get('QuoteId'));
                if((current!=null && !P10_ReviewService.isDraft(current)) || (before!=null && !P10_ReviewService.isDraft(before))){row.addError('Comercial: las líneas de una revisión enviada son inmutables.');continue;}
            }
            if(kind==Schema.Quote.SObjectType && !scoped){
                if(!P10_ReviewService.isDraft((String)row.get('Status')) || (old!=null && !P10_ReviewService.isDraft((String)old.get('Status')))){row.addError('Comercial: transición o modificación de contenido enviado no permitida.');continue;}
                Boolean technical=false;for(String f:REVIEW_FIELDS){if(old!=null && row.get(f)!=old.get(f))technical=true;if(old==null && !new Set<String>{'P10_Revision__c','P10_Currency__c'}.contains(f) && row.get(f)!=null)technical=true;}
                if(technical){row.addError('Comercial: los datos de revisión requieren su acción específica.');continue;}
            }
            if(!P10_CommercialService.isControlledWrite() && !scoped){row.addError('Comercial: utilice las acciones controladas; la escritura directa no está permitida.');continue;}
            if(kind==Schema.QuoteLineItem.SObjectType){
                try{P10_CommercialService.validate((Decimal)row.get('Quantity'),(Decimal)row.get('Discount'),(String)row.get('P10_Justification__c'));}
                catch(Exception ex){row.addError(ex.getMessage());}
                if((Decimal)row.get('UnitPrice')<=0)row.addError('Comercial: precio positivo requerido.');
            }
        }
    }
}
