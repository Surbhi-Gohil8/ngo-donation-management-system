@IsTest
private class DonationTriggerHandlerTest {
    @IsTest
    static void testBeforeInsertSetsDonationDate() {
        Donor__c donor = new Donor__c(
            Full_Name__c = 'Trigger Donor',
            Email__c = 'trigger.donor@test.org'
        );
        insert donor;

        Campaign__c campaign = new Campaign__c(
            Campaign_Name__c = 'Trigger Campaign',
            Goal_Amount__c = 1000,
            Status__c = 'Active'
        );
        insert campaign;

        Donation__c donation = new Donation__c(
            Donor__c = donor.Id,
            Campaign__c = campaign.Id,
            Amount__c = 50,
            Status__c = 'Pending'
        );

        Test.startTest();
        insert donation;
        Test.stopTest();

        donation = [
            SELECT Donation_Date__c, Status__c
            FROM Donation__c
            WHERE Id = :donation.Id
        ];
        System.assertEquals(Date.today(), donation.Donation_Date__c);

        donor = [SELECT First_Donation_Date__c FROM Donor__c WHERE Id = :donor.Id];
        System.assertEquals(Date.today(), donor.First_Donation_Date__c);
    }

    @IsTest
    static void testAfterUpdateSendsReceiptOnConfirm() {
        Donor__c donor = new Donor__c(
            Full_Name__c = 'Confirm Donor',
            Email__c = 'confirm.donor@test.org'
        );
        insert donor;

        Campaign__c campaign = new Campaign__c(
            Campaign_Name__c = 'Confirm Campaign',
            Goal_Amount__c = 2000,
            Status__c = 'Active'
        );
        insert campaign;

        Donation__c donation = new Donation__c(
            Donor__c = donor.Id,
            Campaign__c = campaign.Id,
            Amount__c = 75,
            Status__c = 'Pending',
            Receipt_Sent__c = false
        );
        insert donation;

        Test.startTest();
        donation.Status__c = 'Confirmed';
        update donation;
        Test.stopTest();

        donation = [
            SELECT Receipt_Sent__c, Status__c
            FROM Donation__c
            WHERE Id = :donation.Id
        ];
        System.assertEquals('Confirmed', donation.Status__c);
        System.assertEquals(true, donation.Receipt_Sent__c);
    }

    @IsTest
    static void testHandlerMethodsDirectly() {
        Donor__c donor = new Donor__c(
            Full_Name__c = 'Direct Donor',
            Email__c = 'direct.donor@test.org'
        );
        insert donor;

        Campaign__c campaign = new Campaign__c(
            Campaign_Name__c = 'Direct Campaign',
            Goal_Amount__c = 500,
            Status__c = 'Active'
        );
        insert campaign;

        Donation__c donation = new Donation__c(
            Donor__c = donor.Id,
            Campaign__c = campaign.Id,
            Amount__c = 25,
            Donation_Date__c = Date.today().addDays(-5),
            Status__c = 'Confirmed'
        );

        Test.startTest();
        DonationTriggerHandler.beforeInsert(new List<Donation__c>{ donation });
        insert donation;
        DonationTriggerHandler.updateDonorFirstDonationDate(new List<Donation__c>{ donation });
        DonationTriggerHandler.processConfirmedDonations(
            new List<Donation__c>{ donation },
            new Map<Id, Donation__c>()
        );
        Test.stopTest();

        System.assertNotEquals(null, donation.Id);
    }
}
