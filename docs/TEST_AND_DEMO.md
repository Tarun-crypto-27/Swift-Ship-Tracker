# Verification matrix and demo video
The expected results below are not actual execution evidence. Run in your Salesforce Developer Edition and fill the Actual/Pass column with recorded outcomes. Use only synthetic data. Never record usernames, tokens, real contact information or credentials.

## Verification
| Test | Procedure | Expected result | Actual / pass |
|---|---|---|---|
| T01 | CLI dry-run and deploy | Successful scoped deployment | Pending |
| T02 | Object Manager 4 objects/fields, tabs | Matching API names and private sharing | Pending |
| T03 | Run seed twice | Four demo parcels first time if IDs absent; no duplicates on rerun | Pending |
| T04 | Apex class SwiftShipProjectTest | All methods pass; record measured coverage | Pending |
| T05 | Flow Debug SwiftShip Tracker: parcelId P12345, operation track, confirmed false | success true, In Transit (initial seed), Hyderabad | Pending |
| T06 | Unknown ID (NOT-FOUND), track | success false; no private data | Pending |
| T07 | Update P67890 to Delivered but confirmed false | Denied; no record changed | Pending |
| T08 | Authorized demo operator, P67890 update Delivered, confirmed true, location Visakhapatnam | Success; persisted Delivered, Delivered Date populated, new Delivery event | Pending |
| T09 | Try status change Delivered → Booked | Denied, Delivered remains | Pending |
| T10 | Booking with fictional names, 2.5 kg, confirmation | New SSP ID and sender/receiver/delivery links | Pending |
| T11 | Booking negative weight or no confirmation | Denied; no new parcel | Pending |
| T12 | Agent read-only user without update custom permission | Update denied even if confirmed | Pending |
| T13 | Agent user without record share | Inaccessible parcel result; no details | Pending |
| T14 | Agent verification | Parcel Tracking Agent exists, dedicated user, correct Service Agent type | Pending |
| T15 | Topic verification | Parcel Tracking topic links real SwiftShip Tracker action/Flow | Pending |
| T16 | Conversation preview: track P12345 | Actual status retrieved, not hallucinated | Pending |
| T17 | Preview: update demo parcel P67890 to Delivered after confirm | Verify saved record and action trace | Pending |
| T18 | Prompt Builder preview | Facts preserved; no invented ETA or contact details | Pending |
| T19 | App Launcher: Swift Ship Console | Real data and recent counters; record navigation works | Pending |
| T20 | Email disabled on demo records | No external email sent | Pending |

Flow Debug: Setup > Flows > SwiftShip Tracker > Debug; set input variables; for an actual persisted update turn rollback mode off **only for a synthetic record**, confirm first. To test read restriction use the agent preview user/assigned service user, not admin debug. For tests requiring a pre-update status, run them before the first delivery update. A repeated Delivered → Delivered may confirm the current state but does not create another event unless location/ETA changes.

Quick command to verify records after preview:

```powershell
sf data query --query "SELECT Parcel_ID__c, Status__c, Delivered_Date__c, Current_Location__c FROM Parcel__c WHERE Parcel_ID__c IN ('P12345','P67890')" --target-org SwiftShip
sf data query --query "SELECT Name, Status__c, Event_Time__c, Current_Location__c, Parcel__r.Parcel_ID__c FROM Delivery__c WHERE Parcel__r.Parcel_ID__c = 'P67890' ORDER BY Event_Time__c DESC" --target-org SwiftShip
```

## Suggested 4–6 minute demo script
1. Intro: “My project is Swift Ship Tracker, a Salesforce CRM and Agentforce parcel workflow. I will demonstrate its actual Developer Edition implementation.”
2. Show Object Manager with Parcel, Sender, Receiver and Delivery fields and lookups. Briefly explain relationships and private sharing.
3. Open app, Swift Ship Console, parcel detail, and delivery event history. Show initial fictional parcels.
4. Show Prompt Builder template and active SwiftShip Tracker Flow inputs/action/outputs. Explain the Apex permission checks.
5. Show Agentforce Agent Builder: Parcel Tracking Agent, topic, assigned Flow action and dedicated agent user. Activate if authorized. Enter “Track parcel ID P12345”; show actual preview and trace.
6. Enter “Update delivery status for parcel P67890 to Delivered.” Confirm when asked. Show actual response then refresh Parcels and verify persisted status, Delivered Date and Delivery event. If performed in Flow Debug instead, label that honestly.
7. Optional: show simulated booking using fictional sender and receiver, weight and cities; confirm and show new tracking ID. Show negative tests / test run results.
8. Show native reports or the console counts. Explain opt-in email, failure monitoring and privacy constraints. Conclude with verified outcomes and any pending work. Show GitHub source structure without revealing secrets.

Upload your video on a course-approved platform with evaluator access and copy the real link. No video is supplied because a genuine demonstration requires deployment in your org.

## Evidence folder
Save actual, redacted captures if required: 01-cli-validation, 02-deploy, 03-objects, 04-app, 05-apex-tests, 06-prompt, 07-flow, 08-agent-topic, 09-preview, 10-record-after-update, 11-dashboard. Record test date, expected and actual results. Do not fabricate screenshots or coverage.
