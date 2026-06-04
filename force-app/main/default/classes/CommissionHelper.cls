public with sharing class CommissionHelper {
    public static void processOpportunities(Map<Id, Opportunity> newMap, Map<Id, Opportunity> oldMap) {
        Set<Id> oppIds = new Set<Id>();
        Set<Id> ownerIds = new Set<Id>();
        List<Opportunity> opportunitiesToProcess = new List<Opportunity>();

        for (Opportunity opp : newMap.values()) {
            Opportunity oldOpp = oldMap != null ? oldMap.get(opp.Id) : null;
            if (shouldProcessOpportunity(opp, oldOpp)) {
                opportunitiesToProcess.add(opp);
                oppIds.add(opp.Id);
                ownerIds.add(opp.OwnerId);
            }
        }

        if (opportunitiesToProcess.isEmpty()) {
            return;
        }

        Date quarterStart = getQuarterStart(Date.today());
        Date quarterEnd = getQuarterEnd(Date.today());

        Map<Id, Integer> ownerClosedWonCount = new Map<Id, Integer>();
        for (AggregateResult ar : [SELECT OwnerId owner, COUNT(Id) cnt
                                   FROM Opportunity
                                   WHERE StageName = 'Closed Won'
                                   AND CloseDate >= :quarterStart
                                   AND CloseDate <= :quarterEnd
                                   AND OwnerId IN :ownerIds
                                   GROUP BY OwnerId]) {
            ownerClosedWonCount.put((Id)ar.get('owner'), (Integer)ar.get('cnt'));
        }

        Map<Id, Commission__c> existingCommissions = new Map<Id, Commission__c>();
        for (Commission__c commission : [SELECT Id, Opportunity__c FROM Commission__c WHERE Opportunity__c IN :oppIds]) {
            existingCommissions.put(commission.Opportunity__c, commission);
        }

        List<Commission__c> commissionsToUpsert = new List<Commission__c>();

        for (Opportunity opp : opportunitiesToProcess) {
            Decimal amount = opp.Amount != null ? opp.Amount : 0;
            Integer closedWonCount = ownerClosedWonCount.containsKey(opp.OwnerId) ? ownerClosedWonCount.get(opp.OwnerId) : 0;
            String tier = getCommissionTier(closedWonCount);
            Decimal rate = getCommissionRate(tier);
            Decimal commissionAmount = (amount * rate) / 100;
            Date payoutDate = getCommissionPayoutDate(opp.CloseDate != null ? opp.CloseDate : Date.today());
            Boolean bonusEligible = rate >= 15;

            Commission__c commissionRecord = existingCommissions.containsKey(opp.Id)
                ? existingCommissions.get(opp.Id)
                : new Commission__c(
                    Name = 'Commission - ' + opp.Name,
                    Opportunity__c = opp.Id,
                    Employee__c = opp.OwnerId
                );

            commissionRecord.Commission_Amount__c = commissionAmount;
            commissionRecord.Commission_Rate__c = rate;
            commissionRecord.Commission_Tier__c = tier;
            commissionRecord.Commission_Status__c = 'Pending';
            commissionRecord.Is_Bonus_Eligible__c = bonusEligible;
            commissionRecord.Commission_Payout_Date__c = payoutDate;

            commissionsToUpsert.add(commissionRecord);
        }

        if (!commissionsToUpsert.isEmpty()) {
            upsert commissionsToUpsert;
        }
    }

    private static Boolean shouldProcessOpportunity(Opportunity opp, Opportunity oldOpp) {
        if (opp.StageName == 'Closed Won') {
            if (oldOpp == null) {
                return true;
            }
            return oldOpp.StageName != 'Closed Won' || opp.Amount != oldOpp.Amount || opp.CloseDate != oldOpp.CloseDate;
        }
        return false;
    }

    public static String getCommissionTier(Integer closedWonCount) {
        if (closedWonCount >= 20) {
            return 'Platinum';
        }
        if (closedWonCount >= 15) {
            return 'Gold';
        }
        if (closedWonCount >= 10) {
            return 'Silver';
        }
        return 'Bronze';
    }

    public static Decimal getCommissionRate(String tier) {
        switch on tier {
            when 'Platinum' { return 15; }
            when 'Gold' { return 10; }
            when 'Silver' { return 7; }
            when else { return 5; }
        }
    }

    public static Date getCommissionPayoutDate(Date closeDate) {
        Date nextMonthStart = closeDate.toStartOfMonth().addMonths(1);
        Date nextMonthEnd = nextMonthStart.addMonths(1).addDays(-1);
        while (isWeekend(nextMonthEnd)) {
            nextMonthEnd = nextMonthEnd.addDays(-1);
        }
        return nextMonthEnd;
    }

    private static Boolean isWeekend(Date dt) {
        DateTime dtTime = DateTime.newInstance(dt.year(), dt.month(), dt.day());
        String weekday = dtTime.format('E');
        return weekday == 'Sat' || weekday == 'Sun';
    }

    public static Date getQuarterStart(Date dt) {
        Integer month = dt.month();
        Integer startMonth = month <= 3 ? 1 : month <= 6 ? 4 : month <= 9 ? 7 : 10;
        return Date.newInstance(dt.year(), startMonth, 1);
    }

    public static Date getQuarterEnd(Date dt) {
        Integer month = dt.month();
        Integer endMonth = month <= 3 ? 3 : month <= 6 ? 6 : month <= 9 ? 9 : 12;
        Date endDate = Date.newInstance(dt.year(), endMonth, 1).addMonths(1).addDays(-1);
        return endDate;
    }
}
