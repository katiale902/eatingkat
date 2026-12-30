# Eating Kat — approved brand identity (v1.0)

**Brand:** eating kat.  
**Tagline:** Eat. Notice. Understand.

## Locked creative direction
- Korean-inspired kawaii illustration featuring the **approved black-and-white tuxedo cat**, with white paws, rosy cheeks, pink details and ears.
- Warm cream background; black and white primary contrast; blush and rose pink accents.
- Rounded, friendly lowercase wordmark, small heart detail, cherry blossoms, petals, and fork/spoon illustrations.
- Calm, playful app visuals that never obscure medical-context warnings or accessibility needs.

## Reference palette (approximate digital values)
- Ink: `#29201D`
- Cream: `#FFF9F4`
- Blush: `#FFB8C4`
- Rose: `#F7798B`
- White: `#FFFFFF`

**Important:** The approved illustration is the canonical visual reference. The original approved PNG is stored at `assets/brand/eating-kat-master.png`. Use that file for the README and prototype.

## Brand protections
Only change the mascot, wordmark, overall style or primary palette after explicit design review.

## Shared design system
Use `assets/brand/tokens.json` as the canonical palette and `Sources/EatingKatCore/BrandPalette.swift` for Swift consumers. Use cream surfaces, ink text, blush accents, rose decoration and white cards. Rose and blush are not default text colors. Use dark semantic warning/error colors and text labels; never rely on color alone. SwiftUI views can use `EatingKatTheme` from the `EatingKatUI` library.

## Approved interface design and copy

The five-screen Eating Kat prototype was approved on December 8, 2026. Use the [approved revision](https://github.com/katiale902/eatingkat/tree/8f638fd93d59d8043ade3d8788a56540947b1d3de455bfe6d5694c4958a3ce35/prototype) as the reference for Today, Meals, Symptoms, Nutrition, and Insights.

- Keep the approved logo at its original 3:2 aspect ratio. On native Welcome and Today, feather its outer background into the surrounding surface without adding a frame or modifying the master PNG.
- Preserve **Eat. Notice. Understand.** and the Today introduction, **A food diary for noticing how you feel.** Use **Check in** for both symptom and symptom-free entries.
- Use rounded cards and capsule buttons with ink text on blush for primary actions. Keep semantic warning, error, and destructive colors legible.
- Keep labels direct and supportive. Describe nutrition as estimates and symptom timing as an observation. Keep emergency instructions clear.

Use this baseline for future design and copy work. Ask for review before changing the approved visuals, tagline, or core interface wording.
