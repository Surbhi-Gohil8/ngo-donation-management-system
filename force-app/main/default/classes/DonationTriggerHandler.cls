/**
 * Handler for Donation__c trigger events.
 */
public with sharing class DonationTriggerHandler {
    private static Boolean isReceiptProcessing = false;

    public static void beforeInsert(List<Donation__c> newDonations) {
        for (Donation__c donation : newDonations) {
            if (donation.Donation_Date__c == null) {
                donation.Donation_Date__c = Date.today();
            }
        }
    }

    public static void afterInsert(List<Donation__c> newDonations) {
        updateDonorFirstDonationDate(newDonations);
        processConfirmedDonations(newDonations, null);
    }

    public static void afterUpdate(
        List<Donation__c> newDonations,
        Map<Id, Donation__c> oldMap
    ) {
        processConfirmedDonations(newDonations, oldMap);
    }

    /**
     * Roll-up summary fields maintain campaign totals; this method handles
     * donor first-donation tracking and receipt automation side effects.
     */
    @TestVisible
    private static void processConfirmedDonations(
        List<Donation__c> newDonations,
        Map<Id, Donation__c> oldMap
    ) {
        List<Id> receiptDonationIds = new List<Id>();

        for (Donation__c donation : newDonations) {
            Boolean isConfirmed = donation.Status__c == 'Confirmed';
            Boolean wasConfirmed =
                oldMap != null &&
                oldMap.get(donation.Id) != null &&
                oldMap.get(donation.Id).Status__c == 'Confirmed';

            if (isConfirmed && !wasConfirmed && !donation.Receipt_Sent__c) {
                receiptDonationIds.add(donation.Id);
            }
        }

        if (!receiptDonationIds.isEmpty() && !isReceiptProcessing) {
            isReceiptProcessing = true;
            for (Id donationId : receiptDonationIds) {
                DonationReceiptEmail.sendReceiptEmail(donationId);
            }
            isReceiptProcessing = false;
        }
    }

    @TestVisible
    private static void updateDonorFirstDonationDate(List<Donation__c> donations) {
        Set<Id> donorIds = new Set<Id>();
        Map<Id, Date> earliestDateByDonor = new Map<Id, Date>();

        for (Donation__c donation : donations) {
            if (donation.Donor__c == null || donation.Donation_Date__c == null) {
                continue;
            }
            donorIds.add(donation.Donor__c);
            if (
                !earliestDateByDonor.containsKey(donation.Donor__c) ||
                donation.Donation_Date__c < earliestDateByDonor.get(donation.Donor__c)
            ) {
                earliestDateByDonor.put(donation.Donor__c, donation.Donation_Date__c);
            }
        }

        if (donorIds.isEmpty()) {
            return;
        }

        List<Donor__c> donorsToUpdate = new List<Donor__c>();
        for (Donor__c donor : [
            SELECT Id, First_Donation_Date__c
            FROM Donor__c
            WHERE Id IN :donorIds
        ]) {
            Date candidateDate = earliestDateByDonor.get(donor.Id);
            if (
                donor.First_Donation_Date__c == null ||
                candidateDate < donor.First_Donation_Date__c
            ) {
                donorsToUpdate.add(
                    new Donor__c(Id = donor.Id, First_Donation_Date__c = candidateDate)
                );
            }
        }

        if (!donorsToUpdate.isEmpty()) {
            update donorsToUpdate;
        }
    }
}
