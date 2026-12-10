trigger P10_RequestGuard on P10_Request__c (before insert, before update, before delete, after undelete) {
    for(P10_Request__c row:Trigger.isDelete?Trigger.old:Trigger.new){
        if(!Trigger.isInsert || (!P10_CommercialService.requestAllowed(row) && !P10_ReviewService.requestAllowed(row) && !P10_ApplicationService.requestAllowed(row)))row.addError('Comercial: los resultados de solicitud son inmutables y solo se registran mediante acciones controladas.');
    }
}
