# Eating Kat

<img src="assets/brand/eating-kat-master.png" width="288" alt="Approved Eating Kat tuxedo-cat logo with cherry blossoms">

[Project progress](progress/STATUS.md) · [Prototype review](progress/REVIEW.md) · [Brand guidelines](docs/BRAND.md) · [Design tokens](assets/brand/tokens.json)

**Eat. Notice. Understand.**

Eating Kat is a privacy-first iOS food and symptom companion. Photograph a meal, confirm its ingredients, record what happens afterward, and explore patterns over time. The product is a personal diary and observational tool, **not a diagnostic device**.

> Status: The foundation branch contains an iPhone SwiftUI target with Today, Meals, and Nutrition, plus a synthetic browser prototype for design review. The native app saves meals on the iPhone and displays offline nutrition estimates. Camera capture is planned.

## Review the browser prototype

With a copy of the repository, open [prototype/index.html](prototype/index.html) in a modern browser or run `python3 -m http.server 8000 --bind 127.0.0.1` from the repository root and visit `http://127.0.0.1:8000/prototype/`. GitHub displays the source file.

1. Open **Today** and select **Log meal**. Choose a sample day and time, give the meal a name, and confirm at least one ingredient.
2. Open **Meals** to filter or edit entries. Open **Symptoms** and select **Check in** to log a symptom or a symptom-free entry.
3. Open **Nutrition** and **Insights** to change the day or time window. Use **Restore sample entries** to reset the demo.

Entries stay in memory and reset on reload. Use fictional entries. The prototype has zero external dependencies, no data upload and no persistent browser storage.

## Meal photo loading

Optional photo review now displays a static placeholder and labeled native progress only while a real selected photo is being opened. Removing or replacing the photo keeps stale completions from taking over. The loader never delays manual meal entry, saves a photo or uploads it to the app's server. On iOS, verify select, replace, remove while loading, invalid selection, manual ingredient entry, VoiceOver, and Reduce Motion. Native build/simulator verification pending.
## SwiftUI visual and accessibility review

Use the original [UI quality checklist](docs/SWIFTUI_QUALITY.md) for device sizes, typography, navigation, loading and failure states. A proposed XCTest checks all five tabs and the empty meal form at accessibility-size text on a disposable simulator with a synthetic diary. This test has not been run in Xcode; do not treat it as release verification.

## iPhone simulator

Open `EatingKat.xcodeproj` in Xcode, select the shared **EatingKat** scheme and an iPhone simulator, then run. The target uses the local Swift package, the approved artwork, and the iOS 17 deployment minimum. Today opens first, and its **View meals** button leads to the Meals tab.

1. In **Meals**, tap **Log meal** and **Add ingredient**. Search the USDA catalog, select the record that matches what you ate, enter grams, and confirm.
2. Use **Enter ingredient manually** for foods outside the catalog. Add the remaining ingredients and tap **Save meal**.
3. Open **Nutrition** to see protein, fiber, and dietary iron estimates for the meal. Partial estimates show ingredient coverage.

Saved meals are available after relaunch. In **Meals**, use **Delete meal** and confirm to remove an entry and its estimates.

GitHub Actions tests the same scheme on an iPhone Simulator. The UI test logs a fictional meal, verifies its estimates after relaunch, deletes it, and checks that it stays deleted after another relaunch.

## SwiftUI UI kit

Import `EatingKatUI` in an Apple-platform target. The package wraps the shared `BrandPalette` in `EatingKatTheme` and provides `DiaryCard`, `DiaryButtonStyle`, and `DiaryNotice`.

```swift
import EatingKatUI
import SwiftUI

DiaryCard {
    Text("Meals")
} content: {
    Button("Log meal", action: openMealSheet)
        .buttonStyle(DiaryButtonStyle())
}
```

The browser components mirror the same token values and interaction patterns in HTML, CSS and JavaScript. See [review evidence and remaining checks](progress/REVIEW.md).

## Planned first release

1. **Meal diary:** Photograph or enter a meal, then correct and confirm identified ingredients. Recognition suggestions must never be silently accepted.
2. **Symptom diary:** Log symptoms, severity, onset and duration, including symptom-free days.
3. **Pattern review:** Show how often symptoms followed particular foods, with time windows, denominators, confounders, and explicit uncertainty. Associations do not prove causation.
4. **Nutrition estimates:** Use verified food composition and confirmed serving sizes to estimate dietary intake. Never infer blood levels or deficiencies from meals.
5. **Privacy controls:** Prefer on-device storage, an optional export, and explicit consent before transmitting any photo or health information.

## Stack and architecture

- **SwiftUI** for the native iOS interface, with **SwiftData** for on-device meals and confirmed portions.
- **Pure Swift domain package** in `Sources/EatingKatCore`, so models and analysis can be built and tested without Xcode.
- **Offline nutrition core** with a bundled USDA Foundation Foods catalog and per-meal estimates for protein, fiber, and iron. See [nutrition data and usage](docs/NUTRITION.md).
- Camera/photo permissions, device encryption behavior, AI vendor selection, food composition source integration, and iOS app signing require separate implementation and review.
- Cloud synchronization is out of scope for the first milestone. No backend and no user accounts are required to use the early prototype.

## Repository layout

```text
EatingKat.xcodeproj/     Native iOS project and shared scheme
EatingKatApp/           SwiftUI app entry point and tab screens
Sources/EatingKatCore/   Pure Swift domain models and observational summary
Sources/EatingKatUI/     Reusable native SwiftUI components
prototype/              Browser-only design review with synthetic fixtures
assets/brand/           Approved master PNG and canonical tokens
Tests/EatingKatCoreTests/ Synthetic unit tests only
docs/                     Product, safety, branding and privacy decisions
.github/workflows/        Swift package and simulator CI
Package.swift             Standalone Swift package for CI and reusable app logic
```

## Development without a local Mac

GitHub Actions runs the Swift package tests on Linux and runs the meal diary test on an iPhone Simulator on macOS, subject to runner availability and account billing. Physical iPhone testing is a separate check.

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
| GitHub CI | Portable Swift tests and iPhone Simulator meal diary test |
| UI kit and five-screen browser prototype | Available on the foundation branch for review |
| SwiftUI app screens and local persistence | Meals and estimates are available after relaunch. Individual meals can be deleted. |
| Meal photography and recognition | Not started |
| Nutrition composition integration | The native picker and Nutrition tab use the bundled USDA catalog. |
| Device tests and App Store preparation | Not started |

The percentages for future progress tracking will come from explicit milestone evidence, rather than arbitrary estimates.

## Brand

**Eating Kat** uses the approved Korean-inspired black-and-white tuxedo-cat mascot, blush pink accents, warm cream background, and playful rounded typography. Tagline: **Eat. Notice. Understand.** The canonical art was approved separately; do not recreate it from memory or substitute a new mascot. The canonical PNG is included byte-for-byte. See [brand rules](docs/BRAND.md).

## License

No license has been chosen yet. Please do not assume the repository is open source.
