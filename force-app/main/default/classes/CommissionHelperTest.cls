@IsTest
private class CommissionHelperTest {
    @IsTest
    static void testClosedWonOpportunityCreatesCommission() {
        Id currentUserId = UserInfo.getUserId();
        Account acct = new Account(Name = 'Commission Test Account');
        insert acct;

        Opportunity opp = new Opportunity(
            Name = 'Commission Test Opp',
            StageName = 'Closed Won',
            CloseDate = Date.today(),
            Amount = 10000,
            AccountId = acct.Id,
            OwnerId = currentUserId
        );
        insert opp;

        List<Commission__c> commissions = [SELECT Id, Opportunity__c, Commission_Amount__c, Commission_Rate__c, Commission_Tier__c, Commission_Status__c, Is_Bonus_Eligible__c FROM Commission__c WHERE Opportunity__c = :opp.Id];
        System.assertEquals(1, commissions.size());
        Commission__c commission = commissions[0];
        System.assertEquals('Pending', commission.Commission_Status__c);
        System.assertEquals(commission.Commission_Amount__c, commission.Commission_Rate__c * opp.Amount / 100);
        System.assertEquals('Bronze', commission.Commission_Tier__c);
    }
}
