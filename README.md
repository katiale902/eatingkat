# Eating Kat

> Approved master logo: `assets/brand/eating-kat-master.png` (binary upload pending).

[Project progress](progress/STATUS.md) · [Brand guidelines](docs/BRAND.md) · [Design tokens](assets/brand/tokens.json)

**Eat. Notice. Understand.**

Eating Kat is a privacy-first iOS food and symptom companion. Photograph a meal, confirm its ingredients, record what happens afterward, and explore patterns over time. The product is a personal diary and observational tool, **not a diagnostic device**.

> Status: Foundation under development. No app release, camera model, nutritional diagnosis, or real health-data integration exists yet.

## Planned first release

1. **Meal diary:** Photograph or enter a meal, then correct and confirm identified ingredients. Recognition suggestions must never be silently accepted.
2. **Symptom diary:** Log symptoms, severity, onset and duration, including symptom-free days.
3. **Pattern review:** Show how often symptoms followed particular foods, with time windows, denominators, confounders, and explicit uncertainty. Associations do not prove causation.
4. **Nutrition estimates:** Use verified food composition and confirmed serving sizes to estimate dietary intake. Never infer blood levels or deficiencies from meals.
5. **Privacy controls:** Prefer on-device storage, an optional export, and explicit consent before transmitting any photo or health information.

## Stack and architecture

- **SwiftUI** for the native iOS interface, with **SwiftData** planned for on-device records.
- **Pure Swift domain package** in `Sources/EatingKatCore`, so models and analysis can be built and tested without Xcode.
- Camera/photo permissions, device encryption behavior, AI vendor selection, food composition source integration, and iOS app signing require separate implementation and review.
- Cloud synchronization is out of scope for the first milestone. No backend and no user accounts are required to use the early prototype.

## Repository layout

```text
Sources/EatingKatCore/   Pure Swift domain models and observational summary
Tests/EatingKatCoreTests/ Synthetic unit tests only
docs/                     Product, safety, branding and privacy decisions
.github/workflows/        Portable Swift package CI
Package.swift             Standalone Swift package for CI and reusable app logic
```

## Development without a local Mac

GitHub is our source of truth while a Mac is unavailable. GitHub Actions can run Swift package tests on Linux, subject to runner availability and account billing. **Linux package CI is not an iOS app build.** The real SwiftUI application, photo capture and device permissions will need an Apple-compatible build/test environment in a later phase.

## Security and data-handling rules

- Never commit real meal photos, symptoms, medical records, credentials or personal exports.
- Keep fixtures entirely synthetic. Do not enable health-data uploads or third-party AI processing by default.
- `.gitignore` reduces accidental commits; it is not a security boundary. Use secret scanning, code review, and account controls.
- Design all symptom conclusions as *observed associations*. Do not recommend unsafe elimination/rechallenge, especially when hives or other possible allergy symptoms occur.
- See [privacy and safety decisions](docs/PRIVACY_AND_SAFETY.md) and [product scope](docs/PRODUCT_SPEC.md).

## Progress

| Milestone | Status |
| --- | --- |
| Repository and product definition | Proposed in first foundation PR |
| Domain models and synthetic unit tests | Proposed in first foundation PR |
| GitHub CI | Configured; execution pending |
| SwiftUI screens and local persistence | Not started |
| Meal photography and recognition | Not started |
| Nutrition composition integration | Not started |
| Device tests and App Store preparation | Not started |

The percentages for future progress tracking will come from explicit milestone evidence, rather than arbitrary estimates.

## Brand

**Eating Kat** uses the approved Korean-inspired black-and-white tuxedo-cat mascot, blush pink accents, warm cream background, and playful rounded typography. Tagline: **Eat. Notice. Understand.** The canonical art was approved separately; do not recreate it from memory or substitute a new mascot. See [brand rules](docs/BRAND.md). Assets will be added only when the exact approved file can be transferred safely.

## License

No license has been chosen yet. Please do not assume the repository is open source.
