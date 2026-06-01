/**
 * Controller for DonationReceipt Visualforce PDF page.
 * Supplies donation, donor, and campaign data for receipt generation.
 */
public with sharing class DonationReceiptController {
    public Donation__c donation { get; private set; }
    public Donor__c donor { get; private set; }
    public Campaign__c campaign { get; private set; }
    public String ngoName { get; private set; }
    public String taxExemptionStatement { get; private set; }

    public DonationReceiptController() {
        Id donationId = ApexPages.currentPage().getParameters().get('id');
        if (donationId != null) {
            loadReceiptData(donationId);
        }
    }

    /**
     * Fetches donation with related donor and campaign for the PDF template.
     */
    public static ReceiptData generateReceipt(Id donationId) {
        ReceiptData data = new ReceiptData();
        if (donationId == null) {
            return data;
        }

        List<Donation__c> donations = [
            SELECT
                Id,
                Name,
                Receipt_Number__c,
                Amount__c,
                Donation_Date__c,
                Payment_Method__c,
                Status__c,
                Donor__c,
                Donor__r.Full_Name__c,
                Donor__r.Email__c,
                Campaign__c,
                Campaign__r.Campaign_Name__c
            FROM Donation__c
            WHERE Id = :donationId
            LIMIT 1
        ];

        if (donations.isEmpty()) {
            return data;
        }

        Donation__c d = donations[0];
        data.donation = d;
        data.donorName = d.Donor__r.Full_Name__c;
        data.donorEmail = d.Donor__r.Email__c;
        data.campaignName = d.Campaign__r.Campaign_Name__c;
        data.receiptNumber = d.Receipt_Number__c;
        data.amount = d.Amount__c;
        data.donationDate = d.Donation_Date__c;
        data.paymentMethod = d.Payment_Method__c;
        data.ngoName = System.Label.NGO_Name;
        data.taxExemptionStatement = System.Label.NGO_Tax_Exemption_Statement;
        return data;
    }

    private void loadReceiptData(Id donationId) {
        ReceiptData data = generateReceipt(donationId);
        donation = data.donation;
        ngoName = data.ngoName;
        taxExemptionStatement = data.taxExemptionStatement;

        if (donation != null) {
            donor = new Donor__c(
                Full_Name__c = data.donorName,
                Email__c = data.donorEmail
            );
            campaign = new Campaign__c(Campaign_Name__c = data.campaignName);
        }
    }

    public class ReceiptData {
        public Donation__c donation;
        public String donorName;
        public String donorEmail;
        public String campaignName;
        public String receiptNumber;
        public Decimal amount;
        public Date donationDate;
        public String paymentMethod;
        public String ngoName;
        public String taxExemptionStatement;
    }
}
