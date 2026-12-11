# Connections (manual, per account)

Connections hold Salesforce credentials and need ACCOUNTADMIN approval of an external access
integration, so they are not created by the pipeline and no secrets live in this repo.

## Per-account checklist

1. **Install apps (ACCOUNTADMIN):** Omnata Sync Engine and Omnata Salesforce plugin from Marketplace.
   Approve the privileges each app requests.
2. **Configure the plugin:** open the plugin app and run the SQL it shows in a worksheet as ACCOUNTADMIN.
3. **Run `00_prereqs/grants.sql`** with the account's env file.
4. **Salesforce integration user** (Salesforce admin), per Omnata's docs:
   - "Salesforce Integration" licence is sufficient
   - Read All on synced objects (or View All Data)
   - Modify Metadata Through Metadata API Functions (needed for formula fields)
   - Author Apex via a Permission Set with no licence type (needed for picklist values)
   - Connected App with Client Credentials Flow enabled, run as the integration user
5. **Create the connection** in the Omnata UI (Connections > New > Salesforce).
   - Use the slug from the env file's `CONNECTION_SLUG` (for example `salesforce`).
   - Mark it Production only for the production Salesforce org.
   - Approve the external access integration when prompted.
6. **Record versions** of the Sync Engine and plugin (`SHOW APPLICATIONS`) in the deployment log.

Then run `./deploy.sh env/<account>.env`.
