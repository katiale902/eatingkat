# Offline nutrition estimates

Eating Kat bundles 13 food records from the USDA FoodData Central **Foundation Foods** JSON release dated October 29, 2026. The subset covers common ingredients such as oats, berries, yogurt, greens, and chickpeas. It includes specific raw, dry, and prepared records so the app can show the user exactly what they are selecting.

- [FoodData Central downloads](https://fdc.nal.usda.gov/download-datasets/) and [source archive](https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_foundation_food_json_2026-10-29.zip)
- Archive SHA-256: `dd414cc9f1a132626bad354ef6655972c78b44aff14f16114dc899708663c579`
- [USDA licensing and attribution](https://fdc.nal.usda.gov/api-guide/#licensing). FoodData Central data are published under CC0 1.0.
- [Bundled catalog](../Sources/EatingKatCore/Resources/foundation-foods.json)

The catalog preserves the USDA food ID, description and nutrient amounts per 100 g for protein (1003, g), total dietary fiber (1079, g), and iron (1089, mg). A missing amount stays unavailable. A zero in the USDA record stays zero. Source: U.S. Department of Agriculture, Agricultural Research Service, FoodData Central.

## Using the Swift core

Load `FoodDataCentralCatalog.bundled()` once. Show the options in `catalog.foods` and ask the user to confirm the food record and edible weight in grams. Store those values in the ingredient's optional `ConfirmedNutritionPortion`. The catalog does not infer a match from ingredient text. If the user changes the ingredient, confirm its catalog match and grams again.

Call `catalog.estimate(for: meal)` for meal-level estimates. For each nutrient, show **Unavailable** when `knownAmount` is missing. When only some ingredients have usable values, label the sum as partial and show the count, for example **Fiber estimate from 1 of 2 ingredients**. Display iron as estimated dietary intake. Blood iron is measured separately.

Calculations use bundled food data and in-memory meal records. Food lookups require no network access or account. The approved browser prototype still uses sample values. The native food picker and Nutrition tab use the catalog for the current session. Manual ingredients can be logged without estimates. Diary persistence is future work.
