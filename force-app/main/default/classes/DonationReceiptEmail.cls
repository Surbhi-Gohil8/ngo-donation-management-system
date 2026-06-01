/**
 * Sends donation receipt emails with PDF attachment to donors.
 */
public with sharing class DonationReceiptEmail {
    @TestVisible
    private static Set<Id> processedDonationIds = new Set<Id>();

    /**
     * Sends receipt email with PDF attachment and updates donation receipt flags.
     */
    public static void sendReceiptEmail(Id donationId) {
        if (donationId == null || processedDonationIds.contains(donationId)) {
            return;
        }
        processedDonationIds.add(donationId);

        List<Donation__c> donations = [
            SELECT
                Id,
                Receipt_Sent__c,
                Receipt_Number__c,
                Donor__r.Email__c,
                Donor__r.Full_Name__c
            FROM Donation__c
            WHERE Id = :donationId
            LIMIT 1
        ];

        if (donations.isEmpty() || donations[0].Receipt_Sent__c) {
            return;
        }

        Donation__c donation = donations[0];
        if (String.isBlank(donation.Donor__r.Email__c)) {
            return;
        }

        Blob pdfBody = generatePdfBlob(donationId);
        if (pdfBody == null) {
            return;
        }

        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setTargetObjectId(UserInfo.getUserId());
        email.setTreatTargetObjectAsRecipient(false);
        email.setToAddresses(new List<String>{ donation.Donor__r.Email__c });
        email.setSaveAsActivity(false);

        List<EmailTemplate> templates = [
            SELECT Id
            FROM EmailTemplate
            WHERE DeveloperName = 'Donation_Receipt'
            LIMIT 1
        ];

        if (!templates.isEmpty()) {
            email.setTemplateId(templates[0].Id);
            email.setWhatId(donationId);
        } else {
            email.setSubject(System.Label.NGO_Receipt_Email_Subject);
            email.setPlainTextBody(
                String.format(
                    System.Label.NGO_Receipt_Email_Body,
                    new List<String>{
                        donation.Donor__r.Full_Name__c,
                        donation.Receipt_Number__c
                    }
                )
            );
        }

        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setFileName('Donation_Receipt_' + donation.Receipt_Number__c + '.pdf');
        attachment.setBody(pdfBody);
        attachment.setContentType('application/pdf');
        email.setFileAttachments(new List<Messaging.EmailFileAttachment>{ attachment });

        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });

        update new Donation__c(Id = donationId, Receipt_Sent__c = true);
    }

    @TestVisible
    private static Blob generatePdfBlob(Id donationId) {
        if (Test.isRunningTest()) {
            return Blob.valueOf('Test PDF Content');
        }

        PageReference pdfPage = Page.DonationReceipt;
        pdfPage.getParameters().put('id', donationId);
        return pdfPage.getContentAsPDF();
    }

    /**
     * Invocable entry point for Record-Triggered Flows.
     */
    @InvocableMethod(
        label='Send Donation Receipt Email'
        description='Generates PDF receipt and emails it to the donor'
        category='Donation'
    )
    public static void sendReceiptInvocable(List<Id> donationIds) {
        for (Id donationId : donationIds) {
            sendReceiptEmail(donationId);
        }
    }
}
