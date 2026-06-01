/**
 * Invocable email services for NGO donation management flows.
 */
public with sharing class NgoEmailServices {
    @InvocableMethod(
        label='Send Donor Welcome Email'
        description='Sends welcome email to new donor'
        category='Donor'
    )
    public static void sendDonorWelcome(List<Id> donorIds) {
        if (donorIds == null || donorIds.isEmpty()) {
            return;
        }

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (Donor__c donor : [
            SELECT Full_Name__c, Email__c
            FROM Donor__c
            WHERE Id IN :donorIds
        ]) {
            if (String.isBlank(donor.Email__c)) {
                continue;
            }
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new List<String>{ donor.Email__c });
            email.setSubject(System.Label.NGO_Welcome_Email_Subject);
            email.setPlainTextBody(
                String.format(
                    System.Label.NGO_Welcome_Email_Body + '\n\nDonor: {0}',
                    new List<String>{ donor.Full_Name__c }
                )
            );
            email.setSaveAsActivity(false);
            emails.add(email);
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }

    @InvocableMethod(
        label='Send Campaign Goal Reached Email'
        description='Sends congratulatory email to campaign manager'
        category='Campaign'
    )
    public static void sendCampaignGoalReached(List<Id> campaignIds) {
        if (campaignIds == null || campaignIds.isEmpty()) {
            return;
        }

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (Campaign__c campaign : [
            SELECT Campaign_Name__c, Campaign_Manager_Email__c
            FROM Campaign__c
            WHERE Id IN :campaignIds
        ]) {
            if (String.isBlank(campaign.Campaign_Manager_Email__c)) {
                continue;
            }
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new List<String>{ campaign.Campaign_Manager_Email__c });
            email.setSubject(System.Label.NGO_Campaign_Complete_Subject);
            email.setPlainTextBody(
                String.format(
                    System.Label.NGO_Campaign_Complete_Body + '\n\nCampaign: {0}',
                    new List<String>{ campaign.Campaign_Name__c }
                )
            );
            email.setSaveAsActivity(false);
            emails.add(email);
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }
}
