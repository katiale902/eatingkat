# Product scope — Eating Kat

## Problem
People experiencing food-related discomfort may struggle to recall the exact ingredients, timing, symptom-free meals, and environmental factors that could be relevant in a clinical conversation.

## Primary user journey
1. Log a meal via photo or manual entry and confirm or correct each ingredient, including sauces, cooking oils and possible hidden components.
2. Record symptoms with onset, severity and optional context. Support "no symptoms" observations.
3. Review descriptive patterns with observation counts, follow-up windows, baseline comparisons and explanations of uncertainty.
4. View estimated nutrient intake based on confirmed amounts and food composition records; show coverage/missing data and avoid implying clinical laboratory results.
5. Export a clinician-friendly diary only at the user's request.

## MVP boundaries
- Local-first, iOS-first, no account needed.
- Photos are optional; manual entry always works.
- Do not automatically identify allergens, diagnose disease, or suggest elimination/rechallenge for possible allergy.
- Never label a food as a confirmed trigger based on correlation.
- Never say a user has low iron, low vitamin levels or high blood sodium based on food logging.
- Pattern counting initially supports only *descriptive observations*. Sophisticated confounder-aware analysis requires a separately reviewed design.
- AI suggestions require affirmative ingredient confirmation.
- No real health data, medical records, or secrets in GitHub; tests must use invented records.

## Future (not yet committed)
Broader food catalog coverage, optional photo recognition, reminder preferences, consented exports, nutritional target customization, clinician reports and optional secure sync.

## Definition of done for a future user-facing build
- Real iOS SwiftUI app compiles on an Apple-compatible runner.
- Device and accessibility testing, permission flows and data deletion confirmed.
- Security and privacy review completed.
- Performance and nutritional claims validated, with clear failure/unknown states.
