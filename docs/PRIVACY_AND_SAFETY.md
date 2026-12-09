# Privacy and safety decisions

## Data classification
Meals, symptom history, images, medications and other wellness context can reveal highly sensitive health information. Treat them as confidential even if a particular law does not apply.

## Defaults
- No analytics SDK, ad tracker, remote database, photo upload or third-party model call by default.
- Keep meals in a SwiftData store inside the app sandbox. The diary directory is marked for exclusion from device backups and the store uses CloudKit configuration `.none`. No diary export or sync is enabled.
- Ask for access to photos/camera only as needed; separate consent for each external data transfer.
- Individual meals and symptoms can be deleted. The Today tab offers confirmed deletion of all meals and symptom records and clears the optional nickname. The two SwiftData stores are separate transactions: a disk failure could erase one and not the other, and the app must report failure instead of claiming success. This is not secure forensic erasure of underlying flash blocks or historical device backups. Export, account deletion, and broader retention controls are future work.
- Minimize photo metadata, avoid recording precise location, and redact sensitive info from logs and crash reports.
- No real personal health information in repository, issues, CI logs, screenshots or fixtures.
- Keep GitHub Actions permissions minimal; pin action releases to reviewed immutable SHAs for production CI.
- Record model limitations, unrecognized foods and missing portion sizes. Do not silently convert uncertain recognition into confirmed data.

## Medical guardrails
- Food-symptom correlation is not diagnosis or proof of causality.
- Hives may represent allergy; never encourage self-challenges with suspected triggers. Symptoms such as breathing difficulty, throat swelling or fainting require emergency medical care.
- Dietary iron intake is not a blood iron measurement; excess intake is not a diagnosis of excess body levels.
- Collect adequate negative observations and contextual factors before presenting meaningful patterns. Avoid definitive language and explain confounding.

## Implementation gates
Security review, threat modeling, platform privacy disclosures and clinical content review are required before external beta. Legal classification of health functionality is not assumed.
