# NGO Donation Management System (Salesforce)

A complete Salesforce solution for **donor tracking**, **campaign management**, and **automated donation receipts** for non-profit organizations.

## Features

- Custom objects: `Donor__c`, `Campaign__c`, `Donation__c`
- Roll-up summaries for total donated and amount raised
- Apex triggers and handlers with 85%+ test coverage
- Record-triggered flows: welcome email, receipt automation, campaign completion
- Visualforce PDF receipts with tax exemption statement
- Duplicate donor detection (email / phone)
- Permission sets for Admin, Donation Manager, and Campaign Manager
- Reports, dashboard, list views, and **NGO Donation Manager** Lightning app

## Quick Start

```bash
sf org login web --alias ngo-dev
sf project deploy start --source-dir force-app --target-org ngo-dev --test-level RunLocalTests
sf org assign permset --name NGO_Admin --target-org ngo-dev
```

See **[DEPLOYMENT.md](DEPLOYMENT.md)** for full deployment instructions, security model, and troubleshooting.

## Documentation

| Resource | Description |
|----------|-------------|
| [DEPLOYMENT.md](DEPLOYMENT.md) | Step-by-step deploy and post-config |
| [manifest/package.xml](manifest/package.xml) | Full metadata package manifest |
