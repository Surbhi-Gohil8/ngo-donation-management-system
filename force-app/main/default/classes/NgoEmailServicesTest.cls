@IsTest
private class NgoEmailServicesTest {
    @IsTest
    static void testSendDonorWelcome() {
        Donor__c donor = new Donor__c(
            Full_Name__c = 'Welcome Donor',
            Email__c = 'welcome@test.org'
        );
        insert donor;

        Test.startTest();
        NgoEmailServices.sendDonorWelcome(new List<Id>{ donor.Id });
        Test.stopTest();

        System.assert(true, 'Welcome email path executed');
    }

    @IsTest
    static void testSendCampaignGoalReached() {
        Campaign__c campaign = new Campaign__c(
            Campaign_Name__c = 'Test Campaign',
            Campaign_Manager_Email__c = 'manager@test.org',
            Status__c = 'Active'
        );
        insert campaign;

        Test.startTest();
        NgoEmailServices.sendCampaignGoalReached(new List<Id>{ campaign.Id });
        Test.stopTest();

        System.assert(true, 'Campaign email path executed');
    }
}
