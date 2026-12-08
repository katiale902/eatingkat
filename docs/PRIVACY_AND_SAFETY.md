# Privacy and safety decisions

## Data classification
Meals, symptom history, images, medications and other wellness context can reveal highly sensitive health information. Treat them as confidential even if a particular law does not apply.

## Defaults
- No analytics SDK, ad tracker, remote database, photo upload or third-party model call by default.
- Use on-device storage and OS-level protection in the future iOS app; specify backup/sync and encryption behavior before claiming it is encrypted end-to-end.
- Ask for access to photos/camera only as needed; separate consent for each external data transfer.
- Provide deletion/export flows and clear retention rules before user testing.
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
