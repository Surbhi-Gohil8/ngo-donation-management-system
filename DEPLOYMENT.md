# NGO Donation Management System — Deployment Guide

Salesforce DX project for donor tracking, campaign management, and automated donation receipts.

## Prerequisites

- [Salesforce CLI](https://developer.salesforce.com/tools/sfdxcli) (`sf`) installed
- Authorized Dev Hub (for scratch orgs) or target sandbox/production org
- API version **62.0**

## Project Structure

```
force-app/main/default/
├── applications/          # NGO Donation Manager Lightning app
├── classes/               # Apex controllers, handlers, email services, tests
├── duplicateRules/        # Donor duplicate prevention
├── email/                 # Donation receipt email template
├── flows/                 # Welcome, receipt, campaign progress flows
├── labels/                # Custom labels (no hardcoded UI strings)
├── namedCredentials/      # External email API placeholder
├── objects/               # Donor__c, Campaign__c, Donation__c + fields/rules
├── pages/                 # DonationReceipt Visualforce PDF
├── permissionsets/        # NGO Admin, Donation Manager, Campaign Manager
├── reports/               # Monthly, campaign, donor reports
├── dashboards/            # 4-component executive dashboard
├── remoteSiteSettings/    # External API remote site
└── triggers/              # DonationTrigger
manifest/package.xml       # Full metadata manifest
```

## Important Design Notes

### Master-Detail relationships

`Donation__c` uses **Master-Detail** to both `Donor__c` and `Campaign__c` (required for roll-up summary fields `Total_Donated__c` and `Raised_Amount__c`). Salesforce allows a maximum of two master-detail relationships per object.

### Roll-up summaries

- `Donor__c.Total_Donated__c` — SUM of confirmed donation amounts
- `Campaign__c.Raised_Amount__c` — SUM of confirmed donation amounts

### Receipt automation

When `Donation__c.Status__c` changes to **Confirmed**:

1. `DonationTrigger` → `DonationTriggerHandler` → `DonationReceiptEmail`
2. `Donation_Automated_Receipt_Flow` (record-triggered flow) calls the same invocable Apex

Duplicate sends in one transaction are prevented via `processedDonationIds` in `DonationReceiptEmail`.

### Receipt numbers

`Receipt_Number__c` is an auto-number assigned on insert. The PDF and email use this value after the record is saved.

---

## Step-by-Step Deployment

### 1. Authenticate to your org

```bash
cd "d:\java project\salesforece"
sf org login web --alias ngo-dev
```

### 2. (Optional) Create a scratch org

```bash
sf org create scratch --definition-file config/project-scratch-def.json --alias ngo-scratch --set-default --duration-days 30
```

### 3. Deploy metadata

Deploy the full package:

```bash
sf project deploy start --manifest manifest/package.xml --target-org ngo-dev --test-level RunLocalTests --wait 30
```

Or deploy the entire project directory:

```bash
sf project deploy start --source-dir force-app --target-org ngo-dev --test-level RunLocalTests --wait 30
```

### 4. Assign permission sets

```bash
sf org assign permset --name NGO_Admin --target-org ngo-dev
sf org assign permset --name Donation_Manager --target-org ngo-dev
sf org assign permset --name Campaign_Manager --target-org ngo-dev
```

### 5. Activate flows (if not active after deploy)

In **Setup → Flows**, confirm these are **Active**:

- Donor Welcome Flow
- Donation Automated Receipt Flow
- Campaign Progress Tracker Flow

### 6. Enable duplicate rules

**Setup → Duplicate Management** → verify **Donor Duplicate Rule** and matching rule **Donor Email and Phone Match** are active.

### 7. Configure email deliverability

**Setup → Deliverability** → set Access Level to **All Email** (sandbox) or configure production email relay.

### 8. Pin the Lightning app

**App Launcher → NGO Donation Manager** → pin for profiles/users.

### 9. Add dashboard to Home

1. Open **NGO Donation Dashboard**
2. **Subscribe** or add components to Lightning Home via **Edit Page** (Lightning App Builder)
3. Add report chart components: Total Raised, Active Campaigns, This Month Donations, Donor Growth

### 10. Verify Apex test coverage

```bash
sf apex run test --class-names DonationReceiptControllerTest,DonationReceiptEmailTest,DonationTriggerHandlerTest,NgoEmailServicesTest --result-format human --code-coverage --target-org ngo-dev
```

Target: **85%+** overall coverage for all Apex classes.

---

## Post-Deployment Configuration

| Item | Action |
|------|--------|
| **Named Credential** | Update `NGO_External_Email_Service` endpoint and authentication if using external email API |
| **Remote Site** | Update `NGO_Email_Service` URL to match your email provider |
| **Custom Labels** | Edit **NGO_Name**, tax exemption text, email bodies under **Setup → Custom Labels** |
| **Campaign Manager Email** | Populate `Campaign_Manager_Email__c` on campaigns for goal-reached notifications |
| **Email Template** | Review `Donation_Receipt` template in **Setup → Classic Email Templates** |
| **Logo** | Replace `NGO LOGO` placeholder in `DonationReceipt.page` with static resource image |

---

## Security Model

| Permission Set | Donor__c | Campaign__c | Donation__c | Sensitive Fields |
|----------------|----------|---------------|-------------|------------------|
| **NGO Admin** | Full | Full | Full | Visible |
| **Donation Manager** | Read | Read | CRUD | `Amount__c`, `Payment_Method__c` hidden |
| **Campaign Manager** | — | CRUD | Read | — |

Assign permission sets to users; avoid editing standard profiles directly in production.

---

## Validation Rules

- **Donation_Amount_Positive** — amount must be &gt; 0
- **Campaign_End_After_Start** — end date after start date
- **Donor_Email_Format** — valid email regex on `Donor__c`

---

## Manual Test Checklist

1. Create **Donor** → welcome email + follow-up task in 7 days
2. Create **Campaign** with goal and manager email
3. Create **Donation** (Pending) → confirm status → PDF receipt email, `Receipt_Sent__c` = true
4. Confirm duplicate donor alert on matching email/phone
5. Reach 100% campaign progress → status **Completed** + manager email
6. Run reports and open **NGO Donation Dashboard**

---

## Retrieve / CI

```bash
sf project deploy start --manifest manifest/package.xml --dry-run --test-level RunLocalTests
```

---

## Troubleshooting

| Issue | Resolution |
|-------|------------|
| Roll-up not updating | Roll-ups are async; refresh campaign/donor record after a few seconds |
| No receipt email | Check deliverability, donor email, debug logs for `DonationReceiptEmail` |
| Flow deploy errors | Open Flow in Builder, save once to refresh API references |
| Duplicate rule not firing | Ensure rule is active and matching rule is linked |
| PDF blank | Confirm donation Id parameter and user has read access |

---

## Support Contacts

Configure `NGO_Receipt_Footer` label with your NGO support email and phone.
