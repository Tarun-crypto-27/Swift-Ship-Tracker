# SkillWallet 23-task checklist
Items marked “supplied” have source/configuration in this package, not confirmed completion. All deployment-dependent tasks require real validation.

| Phase / task | Supplied or remaining |
|---|---|
| 1. Defining Project Scope & Objectives | Project documentation |
| 1. Gathering & Analysing User Needs | Roles and user-needs table; validate with actual course brief |
| 1. Identifying Key Salesforce Features & Tools | Architecture, metadata, Apex, Flow, LWC, Agentforce, reports guide |
| 1. Designing Data Model and Security Model | Object relationships, private sharing, scoped permission sets; actual users/profiles/sharing and customer portal remain environment-specific |
| 2. Salesforce Account | Already-created org; authenticate in CLI |
| 2. Objects Creation | 4 object metadata components, retain existing matching objects |
| 2. Tabs | 4 tab definitions; existing-org manifest preserves created tabs |
| 2. Fields & Relationships | Custom fields, lookup relationships, validations and layouts |
| 2. Prompt Builder | Optional Flex metadata and template; activate/preview in target org |
| 2. Flows | SwiftShip Tracker and SwiftShip Book Parcel; deploy/debug/activate |
| 3. Creating Permission Sets | Four project permission sets; create licensed Swift Ship set in org following setup guide |
| 3. Assigning Permissions to Agent User | Org-specific dedicated user assignment; required base licenses |
| 3. Org Setup for Agentforce | Org-specific settings, Einstein, language, default agent |
| 3. Building the Agent | Agent spec, optional three actions, instructions, required topic associations and activation |
| 4. Verify Agent | Verify named agent in Agent Builder |
| 4. Validate Assigned Topic | Confirm Parcel Tracking and action |
| 4. Check Flow Association | Active Flow, parcel ID, result and status update; use restricted access |
| 4. Activate and Test Agent | Actual Conversation Preview and test results pending |
| 4. Validate Data in Salesforce | Seed + update + verification queries; actual screenshots pending |
| 5. Maintenance, Monitoring & Troubleshooting | Maintenance runbook provided |
| 5. Project Documentation | PROJECT_DOCUMENTATION.md provided, add real execution evidence |
| 5. Project Demo Video Presentation | Recording script provided; record actual successful demo |
| 5. Conclusion | Conclusion draft in documentation; update with verified outcomes |

Broader Phase 1 planning items (Lead-to-Parcel integration, approvals, scheduled Flow/Batch Apex, standard Case handling, production Experience Cloud and native dashboards) are not all prebuilt. They are either optional extensions or require organization-specific licenses and policies. The concrete milestones emphasize four custom objects, Prompt Builder, Flows, permissions, Service Agent and working demo. Confirm the course reviewer expects any additional integrations before marking that planning requirement complete.
