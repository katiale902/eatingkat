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

**Important:** The approved illustration is the canonical visual reference. It has not been committed to GitHub in this foundation PR. Do not substitute a newly generated cat or claim a newly drawn vector is identical. Await transfer of the exact approved asset.

## Brand protections
Only change the mascot, wordmark, overall style or primary palette after explicit design review.

## Shared design system
Use `assets/brand/tokens.json` as the canonical palette and `Sources/EatingKatCore/BrandPalette.swift` for Swift consumers. Use cream surfaces, ink text, blush accents, rose decoration and white cards. Rose and blush are not default text colors. Use dark semantic warning/error colors and text labels; never rely on color alone. Future SwiftUI views must consume shared tokens rather than inventing colors. The original PNG must be uploaded unchanged before embedding it in README.
