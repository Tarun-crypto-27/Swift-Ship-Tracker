# Swift Ship Tracker — Salesforce DX

A Salesforce Developer Edition learning project for parcel booking, tracking and shipment lifecycle management, using Apex, Flow, Lightning Web Components, Prompt Builder and Agentforce.

## Start here (Windows / VS Code)
This is Salesforce **source-format metadata**, not an installer for a website. Extract the ZIP, open the **Swift-Ship-Tracker** folder in VS Code, then open Terminal. The folder containing `sfdx-project.json` must be your working directory.

**Status:** authored metadata and automated Apex test cases are supplied. This package has been statically checked locally, but has not been compiled, deployed or executed in your Salesforce org. Do not claim successful deployment or Agentforce execution until verified. The four object/tab API names were chosen to match the SkillWallet screenshots and the earlier manual work.

### 1 — Connect Salesforce CLI

Install Salesforce CLI from https://developer.salesforce.com/tools/salesforcecli if needed. In PowerShell:

```powershell
sf --version
sf org login web --alias SwiftShip
sf org list
```

Choose your existing Developer Edition account in the login window (not the SkillWallet email unless it is the Salesforce login). Every project command below uses `--target-org SwiftShip`; verify the correct account before deployment.

### 2 — Backup and validate before modifying existing metadata

You already created Parcel, Sender, Receiver, Delivery and their tabs. Do not delete them. This project targets these exact API names. Existing fields with incompatible API types may need adjustment. Separate metadata is used for FraudShield and is not included.

```powershell
sf project retrieve start --manifest manifest/backup-existing.xml --target-metadata-dir backup/swift-original --target-org SwiftShip --wait 20
sf project deploy start --manifest manifest/existing-org.xml --target-org SwiftShip --dry-run --wait 20
```

If the backup reports an object or layout missing, check Object Manager and the actual names. If validation fails, stop and examine the component error; don't use ignore-errors. This manifest updates the four matching objects (private internal sharing, reports, field history), their fields and their standard layouts, and adds new Swift Ship components. It excludes the four pre-existing tabs so your tab styles are retained. Back up/export actual data separately if the objects already contain records.

For a *fresh* org without manually created objects/tabs, replace the manifest argument with `--source-dir force-app`. The source includes the four tabs.

### 3 — Deploy the core

```powershell
sf project deploy start --manifest manifest/existing-org.xml --target-org SwiftShip --wait 30
sf org assign permset --name SwiftShip_Operator --target-org SwiftShip
sf apex run test --class-names SwiftShipProjectTest --target-org SwiftShip --code-coverage --result-format human --wait 20
```

If flows are inactive after deployment, open Setup > Flows > each SwiftShip flow > Activate. Do not assign Operator to a public-facing agent.

### 4 — Create and verify fictional test records

```powershell
sf apex run --file scripts/apex/seed.apex --target-org SwiftShip
sf apex run --file scripts/apex/smoke.apex --target-org SwiftShip
sf data query --query "SELECT Parcel_ID__c, Status__c, Current_Location__c, Estimated_Delivery_Date__c FROM Parcel__c ORDER BY Parcel_ID__c" --target-org SwiftShip
sf org open --target-org SwiftShip
```

App Launcher > **Swift Ship Tracker** > **Swift Ship Console**. If the app is not visible, confirm the operator permission set is assigned and App Manager app visibility. Use Parcels, Senders, Receivers, Deliveries. Open P12345. The trigger creates Delivery event records; P67890 is initially Out for Delivery.

Seed is idempotent by ID: it skips existing records, never resets delivery status. Before running an update script or Agentforce demo, verify P67890 really is a fictional demo record.

### 5 — Enable AI and deploy optional Agentforce assets

Core works without Einstein. AI metadata is intentionally deployed separately.

```powershell
sf project deploy start --source-dir agentforce-metadata/main/default/genAiPromptTemplates --target-org SwiftShip --api-version 65.0 --dry-run --wait 20
sf project deploy start --source-dir agentforce-metadata/main/default/genAiPromptTemplates --target-org SwiftShip --api-version 65.0 --wait 20
sf project deploy start --source-dir agentforce-metadata/main/default/genAiFunctions --target-org SwiftShip --api-version 65.0 --dry-run --wait 20
sf project deploy start --source-dir agentforce-metadata/main/default/genAiFunctions --target-org SwiftShip --api-version 65.0 --wait 20
```

**First follow** [Agentforce setup](docs/AGENTFORCE_SETUP.md) to enable required AI settings and create the named agent user. If the supplied model is unavailable, create the Flex prompt manually from `agentforce/prompt.txt`; choose a valid model in your org. If GenAiFunction metadata isn't supported, register the supplied flows as agent actions in the UI (the guide gives mappings). No Agentforce license is assumed.

### 6 — Test, capture real evidence and submit

Read [Test and demo](docs/TEST_AND_DEMO.md). Check actual record changes and delivery events. Create any native Reports/Dashboards and license-bound components needed using [Project documentation](docs/PROJECT_DOCUMENTATION.md). Record your own successful demo video with synthetic data. An independent public customer portal is intentionally not published.

Retrieve only the agent metadata created in your org after activation. Latest Salesforce CLI supports the Agent pseudo-type:

```powershell
sf project retrieve start --metadata "Agent:Parcel_Tracking_Agent" --target-org SwiftShip --api-version 65.0
sf project retrieve start --metadata "PermissionSet:Swift_Ship" --target-org SwiftShip
```

If prompt built manually, retrieve `GenAiPromptTemplate:SwiftShip_Parcel_Response` too. If retrieve produces duplicate metadata files in different package directories, keep one verified version and remove only the duplicate local copy; don't delete anything in Salesforce. Inspect changes and remove secrets, real shipment data, user-specific metadata and auth files before publishing. Never retrieve unrelated projects. A complete re-retrieve of all original source is unnecessary.

Create an empty GitHub repo with your account. Run from project root after successful testing:

```powershell
git init
git add .
git status
git diff --cached --stat
git commit -m "Build Swift Ship Tracker Salesforce project"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/Swift-Ship-Tracker.git
git push -u origin main
```

Use your real GitHub URL, not the example. Add the GitHub and real demo video links to SkillWallet, then submit completed work for review according to the course rules. Do not mark unfinished tasks complete.

## Package
- `force-app/main/default`: four custom objects, 28 custom fields, relationships, validation rules, tabs, layouts, Lightning app, LWC, Apex classes/trigger, opt-in email automation, test cases, flows and permission sets.
- `agentforce-metadata/main/default`: optional Flex prompt, three action assets and license-bound Swift Ship permission set.
- `agentforce`: agent specification, prompt text.
- `manifest`: scoped backup and existing-org deployment.
- `scripts/apex`: seed, read-only smoke test, optional synthetic update.
- `docs`: phase mapping, setup, test matrix, security, documentation, maintenance and video script.

## Official documentation
- Salesforce CLI deployment: https://developer.salesforce.com/docs/platform/salesforce-cli-reference/guide/cli_reference_project_deploy_start.html
- Assign permissions: https://developer.salesforce.com/docs/platform/salesforce-cli-reference/guide/cli_reference_org_assign_permset.html
- Apex tests: https://developer.salesforce.com/docs/platform/salesforce-cli-reference/guide/cli_reference_apex_run_test.html
- Agentforce DX setup: https://developer.salesforce.com/docs/ai/agentforce/guide/agent-dx-set-up-env.html
- Agentforce DX synchronization: https://developer.salesforce.com/docs/ai/agentforce/guide/agent-dx-synch.html
- Prompt template metadata: https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-genaiprompttemplate.html
- Agent actions metadata: https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-genaifunction.html
