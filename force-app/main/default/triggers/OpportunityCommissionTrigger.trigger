trigger OpportunityCommissionTrigger on Opportunity (after insert, after update) {
    if (Trigger.isAfter) {
        CommissionHelper.processOpportunities(Trigger.newMap, Trigger.oldMap);
    }
}
