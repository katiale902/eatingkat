# SwiftUI UI quality checklist

Keep the approved warm Eating Kat visual identity. The app currently requests a light appearance; do not claim full dark mode support until the palette and contrast are separately designed and verified.

## Local verification

Use a disposable iOS simulator, English locale, fictional names and a fresh test diary. Never capture screenshots of a real health diary. Run the existing EatingKat scheme, including `MealPersistenceTests/testLargeTextNavigationAndMealEntryAccessibility`. Use Xcode's Test navigator and examine the actual audit findings. The test is proposed, not a passing Xcode build.

| Area | Manual acceptance check |
| --- | --- |
| Navigation | Open Today, Meals, Symptoms, Nutrition, Insights; active tab is obvious; returning does not unexpectedly alter diary content. |
| Text and layout | Check small and large iPhones at default and accessibility text sizes; controls and warnings remain readable, no horizontal clipping, forms can scroll. |
| Loading and error | Select and cancel a photo, use manual entry without a photo, test denied speech permission and failed loading; no stale preview, infinite spinner or fake saved status. |
| Accessibility | VoiceOver announces controls, information and errors in sensible order; decorative graphics hidden; test Reduce Motion and adequate contrast. |
| Persistence | Add and remove fictional meals and symptoms, relaunch, verify exact retained/deleted entries; cancel confirmation without data loss. |
| Privacy | No health data in logs, screenshots, test fixtures, analytics or support packets. |

Record simulator model, iOS version, commit, checks passed/failed/not run, and remediation. Accessibility audits supplement, not replace, manual VoiceOver or device testing.

## Learning references
- [Apple SwiftUI documentation](https://developer.apple.com/documentation/swiftui)
- [SwiftUI Accessibility: Beyond the basics](https://developer.apple.com/videos/play/wwdc2021-10119/)
- [Demystify SwiftUI](https://developer.apple.com/videos/play/wwdc2021-10022/)
- [About SwiftUI](https://github.com/Juanpe/About-SwiftUI) is a historical resource index (2019–2022); consult current Apple SDK docs before adopting APIs.

This is an original checklist, not copied text or a dependency.
