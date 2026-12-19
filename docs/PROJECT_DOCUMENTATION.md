# Swift Ship Tracker — Project documentation
Prepared for the SmartBridge Salesforce Platform Developer project. Author: Malla Tarun (course participant). Source package is an assisted implementation to be validated and understood by the participant.

## Purpose and scope
Swift Ship Tracker centralizes courier shipments and sender/receiver information in Salesforce. It supports booking, parcel identification, tracking, status transitions, delivery event logging, opt-in notifications and a Salesforce Lightning console. Agentforce connects conversation to actual Flow actions in the Developer Edition demonstration. Benefits are fewer repetitive updates, centralized records, and a verifiable workflow. It does not provide courier GPS hardware, a third-party carrier integration or guaranteed real-world delivery time.

## Users and needs
| Role | Need | Design |
|---|---|---|
| Admin | Configure and monitor safely | Salesforce Setup, project permsets, Apex jobs, Flow and Agentforce settings |
| Delivery operator | Create/track/update shipments | Swift Ship Operator; Lightning tabs, console and Flows |
| Support staff | Resolve tracking queries | Read-only access to permitted parcel records; standard Cases can be used separately |
| Customer | Know shipment progress | Restricted Agentforce preview with synthetic records; production Experience Cloud identity/sharing is future setup |
| Delivery manager | Monitor workload/performance | LWC counts and native report/dashboard instructions below |

## Architecture
```mermaid
flowchart TD
  A[Lightning Console / authorized operator] --> B[Parcel and related objects]
  C[Agentforce preview] --> D[SwiftShip Tracker Flow]
  C --> E[SwiftShip Book Parcel Flow]
  D --> F[SwiftShipParcelAction]
  E --> G[SwiftShipBookingAction]
  F --> B
  G --> B
  B --> H[Parcel lifecycle trigger]
  H --> I[Delivery event history]
  H --> J[Opt-in queued email]
  D --> K[Grounded response prompt]
```
The prompt is a response-formatting asset; it does not write data. Apex uses user-mode operations, and the record trigger creates related history inside a successful transaction.

## Data dictionary
The standard Name field is Text on each custom object, consistent with the objects already built. Parcel_ID is a unique external text ID (not an Auto Number) so both sample IDs P12345/P67890 and generated SSP IDs work.
| Object | Fields and types |
|---|---|
| Sender__c | Name; Phone__c (Phone), Email__c (Email), Address__c (Text Area), City__c and State__c (Text 50), Pin_Code__c (Text 10) |
| Receiver__c | Same contact fields; Sender__c (lookup Sender) |
| Parcel__c | Parcel_ID__c (unique external Text 40), Status__c (restricted picklist), Weight__c (Number 8,2), Estimated_Delivery_Date__c and Delivered_Date__c (Date), Current_Location__c (Text 120), Sender__c and Receiver__c (lookups), Send_Email_Notifications__c (Checkbox default false) |
| Delivery__c | Parcel__c, Sender__c (lookups), Status__c (picklist), Current_Location__c (Text 120), Estimated_Delivery_Date__c (Date), Event_Time__c (DateTime) |

Sender 1:N Receiver; Sender 1:N Parcel; Receiver 1:N Parcel; Parcel 1:N Delivery; Sender 1:N Delivery. Delivery holds event snapshots, not an independently authoritative current status. Parcel is the authoritative current state. Current location is manually reported, not live GPS.

Lifecycle: Booked → Dispatched → In Transit → Out for Delivery → Delivered. Forward skips are permitted if the actual operation warrants it. Cancellation is permitted before delivery. Terminal Delivered/Cancelled cannot reopen, and backwards transitions are rejected. ETA remains unknown until entered by an operator.

## Automation and use
- Insert Parcel generates an SSP tracking ID if absent; duplicates are rejected by the unique field. A manual booking can also explicitly enter a unique ID, provide sender/receiver lookups and weight.
- Booking Flow accepts fictional names, origin/destination and weight; creates links and returns generated ID. It requires permission, explicit confirmation and user-mode DML. For this compact exercise, booking creates new sender/receiver rows rather than deduplicating contacts.
- Tracker Flow looks up Parcel_ID and optionally performs a confirmed authorized status update. It returns success, message, status, location and ETA. Queries and writes respect sharing, object and field permissions.
- Trigger appends Delivery event on initial creation or status/location/ETA/sender change. Marks delivered date. Opt-in email enqueues messages for sender on booking/status changes and receiver on delivery if valid addresses exist. Disabled by default and in all seed records. Enable only after verified consent, sandbox deliverability and approved email configuration.
- Console presents actual recently modified accessible records (max 200); counts reflect that subset, not org-wide volumes. Search filters the subset. Use object tabs and native reports for all permitted records.
- Flex prompt uses a grounded tracking message. Agentforce calls the real active Flows; preview is not an external service endpoint.

## Security
Objects set private internal sharing. No broad customer data access; no public record-sharing configuration shipped. Operator has create/read/edit but not delete or view-all; permissions are additive, so existing profile grants must be reviewed. Agent Read grants only parcel safe-field read; Agent Demo Updates adds update custom permission and edit fields; Agent Demo Booking grants limited create/read for synthetic booking. Explicit confirmation is a UX safeguard, **not** identity verification. The service user must have only synthetic-record access in the demonstration.

Role hierarchy design (configure only if required and compatible): create Swift Ship Delivery Manager under appropriate admin role, then Swift Ship Delivery Agent; assign named staff. Configure record-level sharing only for the staff/agent group and records they are responsible for. Use customer identity and authenticated Experience Cloud user sharing sets or equivalent relationship-based sharing for actual customer access. Do not grant System Context Without Sharing to accommodate a missing permission. Field-level security must hide contact info and addresses from customer and agent read permission sets. Support-staff access to Cases and scoped parcels should be configured through the appropriate existing profiles and permission sets if licensed. Review profile grants and audit trail. Native role/profile creation, sharing rules for real users, customer identity, Experience Cloud publication and org-specific user licenses are not pre-deployed by this package.

## Native reports and dashboard (org-dependent UI setup)
1. Setup > Report Types if no standard custom-object report type exists > New Custom Report Type > Primary Object Parcels > label Swift Ship Parcels > choose Reports category > Deployed. Include tracking ID, status, weight, ETA, delivered date and location. A second report type can use Deliveries.
2. Reports > New Report > Parcels or Swift Ship Parcels. Filter All Time and the permitted record set; group by Status; add record count. Save as **Swift Ship Parcel Status** in a private/project reports folder.
3. Build **Swift Ship Delivery Trends**, group by Created Date (week/month) and Status. Add delivered date and estimated delivery date to assess on-time performance rather than guessing.
4. Dashboards > New Dashboard > **Swift Ship Operations Dashboard**, select the project folder and an appropriate running user (or dynamic viewer if available). Add status report as bar/donut chart and delivery trends as a chart. Use role-scoped visibility. The console already ships with a limited live KPI view, but native report/dashboard assets must be created/retrieved separately because report type, folder sharing and running users depend on org.
5. If deploying/retrieving report/dashboard metadata, use exact folder/API names and inspect results to avoid unrelated reports.

## Maintenance, monitoring and troubleshooting (Phase 5)
| Symptom | Check | Resolution |
|---|---|---|
| Deployment failure | Setup Deployment Status / CLI error | Fix specified component, validate again; don't ignore errors |
| Object/tab exists | Object Manager API name and tab | Retain it; use existing-org manifest and matching schema |
| Parcel not found | Tracking ID, sharing, record and FLS | Correct ID, share only authorized records |
| Flow inactive / failure | Setup Flows, failed/paused interviews, debug | Verify input/output mapping, permissions; activate revised version |
| AI response invented | Agent topic trace; Flow message | Refine instructions, map grounded output, retest |
| Agent user denied | User license, permission set, FLS and OWD | Use compatible least-privilege grants; do not grant org-wide access |
| Email not received | Opt-in flag, deliverability, Apex Jobs, address | Verify consent and authorized test address; inspect job/debug logs |
| Delivery records out of sync | Parcel current state and latest event | Reconcile from actual source; do not fabricate history |
| Console empty | Operator assignment, sharing, query | Verify app visibility and records |
| Metadata change | Setup Audit Trail, Git history | Review/validate scoped diff, retain backup and test evidence |

Weekly: review Salesforce Apex Jobs, Flow errors and Agentforce preview traces; ensure records are accurate and avoid unneeded sensitive log collection. On a change, validate metadata, run tests in a safe org, confirm scope, deploy, record the commit and perform smoke tests. Keep backups of metadata and appropriate data separately.

## Conclusion (complete after testing)
Swift Ship Tracker demonstrates how Salesforce metadata, secure Apex, Flow automation and Agentforce can support a parcel management workflow. The designed solution centralizes the shipment lifecycle, logs status changes and supports guided conversations grounded in actual records. Deployment and Agentforce validation in the target Developer Edition are necessary to verify these outcomes. Production deployment would additionally require authenticated customer identity, channel security, consent management, robust notification monitoring and scaling tests.
