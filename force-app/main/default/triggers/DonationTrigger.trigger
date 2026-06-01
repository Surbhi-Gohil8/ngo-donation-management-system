trigger DonationTrigger on Donation__c (before insert, after insert, after update) {
    if (Trigger.isBefore && Trigger.isInsert) {
        DonationTriggerHandler.beforeInsert(Trigger.new);
    }
    if (Trigger.isAfter && Trigger.isInsert) {
        DonationTriggerHandler.afterInsert(Trigger.new);
    }
    if (Trigger.isAfter && Trigger.isUpdate) {
        DonationTriggerHandler.afterUpdate(Trigger.new, Trigger.oldMap);
    }
}
