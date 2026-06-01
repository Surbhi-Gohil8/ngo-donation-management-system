@IsTest
private class DonationReceiptControllerTest {
    @TestSetup
    static void setupData() {
        Donor__c donor = new Donor__c(
            Full_Name__c = 'Jane Donor',
            Email__c = 'jane.donor@test.org',
            Phone__c = '555-0100',
            Donor_Type__c = 'Individual',
            Active__c = true
        );
        insert donor;

        Campaign__c campaign = new Campaign__c(
            Campaign_Name__c = 'Annual Fund',
            Goal_Amount__c = 10000,
            Start_Date__c = Date.today().addDays(-30),
            End_Date__c = Date.today().addDays(60),
            Status__c = 'Active'
        );
        insert campaign;

        insert new Donation__c(
            Donor__c = donor.Id,
            Campaign__c = campaign.Id,
            Amount__c = 250,
            Donation_Date__c = Date.today(),
            Payment_Method__c = 'Online',
            Status__c = 'Confirmed'
        );
    }

    @IsTest
    static void testGenerateReceipt() {
        Donation__c donation = [SELECT Id FROM Donation__c LIMIT 1];

        Test.startTest();
        DonationReceiptController.ReceiptData data =
            DonationReceiptController.generateReceipt(donation.Id);
        Test.stopTest();

        System.assertNotEquals(null, data.donation);
        System.assertEquals('Jane Donor', data.donorName);
        System.assertEquals('Annual Fund', data.campaignName);
        System.assertEquals(250, data.amount);
        System.assertNotEquals(null, data.ngoName);
    }

    @IsTest
    static void testGenerateReceiptNullId() {
        DonationReceiptController.ReceiptData data =
            DonationReceiptController.generateReceipt(null);
        System.assertEquals(null, data.donation);
    }

    @IsTest
    static void testVisualforceController() {
        Donation__c donation = [SELECT Id FROM Donation__c LIMIT 1];
        PageReference pageRef = Page.DonationReceipt;
        pageRef.getParameters().put('id', donation.Id);
        Test.setCurrentPage(pageRef);

        Test.startTest();
        DonationReceiptController controller = new DonationReceiptController();
        Test.stopTest();

        System.assertNotEquals(null, controller.donation);
        System.assertEquals('Jane Donor', controller.donor.Full_Name__c);
        System.assertEquals('Annual Fund', controller.campaign.Campaign_Name__c);
    }
}
