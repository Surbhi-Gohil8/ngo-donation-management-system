@IsTest
private class DonationReceiptEmailTest {
    @TestSetup
    static void setupData() {
        Donor__c donor = new Donor__c(
            Full_Name__c = 'John Donor',
            Email__c = 'john.donor@test.org',
            Active__c = true
        );
        insert donor;

        Campaign__c campaign = new Campaign__c(
            Campaign_Name__c = 'Winter Drive',
            Goal_Amount__c = 5000,
            Status__c = 'Active'
        );
        insert campaign;

        insert new Donation__c(
            Donor__c = donor.Id,
            Campaign__c = campaign.Id,
            Amount__c = 100,
            Status__c = 'Confirmed',
            Receipt_Sent__c = false
        );
    }

    @IsTest
    static void testSendReceiptEmail() {
        Donation__c donation = [
            SELECT Id, Receipt_Sent__c
            FROM Donation__c
            LIMIT 1
        ];
        System.assertEquals(false, donation.Receipt_Sent__c);

        Test.startTest();
        DonationReceiptEmail.sendReceiptEmail(donation.Id);
        DonationReceiptEmail.sendReceiptInvocable(new List<Id>{ donation.Id });
        Test.stopTest();

        donation = [
            SELECT Receipt_Sent__c
            FROM Donation__c
            WHERE Id = :donation.Id
        ];
        System.assertEquals(true, donation.Receipt_Sent__c);
    }

    @IsTest
    static void testSendReceiptSkipsWhenAlreadySent() {
        Donation__c donation = [SELECT Id FROM Donation__c LIMIT 1];
        donation.Receipt_Sent__c = true;
        update donation;

        Test.startTest();
        DonationReceiptEmail.sendReceiptEmail(donation.Id);
        Test.stopTest();

        System.assertEquals(true, [SELECT Receipt_Sent__c FROM Donation__c WHERE Id = :donation.Id].Receipt_Sent__c);
    }

    @IsTest
    static void testSendReceiptNullId() {
        Test.startTest();
        DonationReceiptEmail.sendReceiptEmail(null);
        Test.stopTest();
        System.assert(true, 'Null id should exit safely');
    }
}
