trigger P10_ApplicationItemGuard on P10_ApplicationItem__c (before insert, before update, before delete, after undelete) {
    for(SObject row:Trigger.isDelete?Trigger.old:Trigger.new)if(!Trigger.isInsert || !P10_ApplicationService.auditInsertAllowed(row))row.addError('Comercial: la evidencia de aplicación es inmutable y solo se crea mediante su acción controlada.');
}
