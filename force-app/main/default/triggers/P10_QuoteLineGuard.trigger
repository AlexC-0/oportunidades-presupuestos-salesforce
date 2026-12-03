trigger P10_QuoteLineGuard on QuoteLineItem (before insert, before update, before delete, after undelete) {
    P10_WriteGuard.check(Trigger.isDelete ? Trigger.old : Trigger.new, Trigger.oldMap, Trigger.isDelete, Trigger.isUndelete);
}
