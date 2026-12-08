---
name: eating-kat-design
description: Design and review Eating Kat native SwiftUI screens and browser previews using the approved brand, accessibility, privacy and safe health communication rules.
---

# Eating Kat design

Read docs/BRAND.md, docs/PRIVACY_AND_SAFETY.md and assets/brand/tokens.json before changing UI. Follow the repository's existing iOS 17 minimum and actual SDK availability. Never upgrade targets merely because upstream guidance suggests it.

## Design workflow
1. Define the user's task and the simplest path; use Today, Meals, Symptoms, Nutrition and Insights as the primary navigation.
2. Use shared semantic tokens, native system typography with rounded accents, generous spacing, and the exact approved mascot only. No replacement artwork or unapproved palette changes.
3. Use native Button, NavigationStack, sheets and accessible labels. Prefer 44-point minimum touch targets, Dynamic Type, VoiceOver, visible focus, and text contrast of at least 4.5:1 for normal text.
4. Keep state close to consuming views; separate domain logic and presentation. Use native SwiftUI animations with Reduce Motion alternatives. Use Swift Charts with text summaries and non-color cues.
5. Review empty, loading, error, permission-denied and large-text states. Report actual test evidence and unverified device behavior.

## Health and privacy
Use synthetic data for previews and design reviews. Do not upload meal images, symptom records, credentials or private logs to design services. Require user confirmation of inferred ingredients; distinguish estimates and associations from diagnoses. Do not use shame, calorie pressure or streak penalties. Provide clear emergency guidance for severe allergic symptoms without delaying emergency care.

## External guidance boundary
See docs/DESIGN_SKILLS_REVIEW.md for pinned sources. The local skill is an original, text-only adaptation, not an installation of upstream packages. Do not execute upstream scripts, installers, profiling commands, fetch external assets or add packages without separate review and approval. Do not adopt unverified API claims. No global agent configuration changes.
