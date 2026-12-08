# Photo recognition: local-first intake

Research references, not vendored dependencies:
- [FoodIQ](https://github.com/sulesyy/FoodIQ/tree/467696a87ef7e6b5745ac762c8582a3cb320538b): native Vision/Core ML workflow; hotdog demo only, no declared repository license verified.
- [Theseus food recognition](https://github.com/lannguyen0910/food-recognition/tree/c3f29ffb07b38532bc9e98fce7cb9a6a3802980f): multi-food detection and segmentation architecture; repository MIT, downstream models and data not cleared.
- [AI4Food-NutritionDB](https://github.com/BiDAlab/AI4Food-NutritionDB/tree/2096ac6608d80d2d501d8469c138d2a2883eb93d): hierarchical taxonomy and benchmark design; redistribution rights not established.

Stage 1: system PhotosPicker, temporary downsampled preview, manual visible-food candidate, explicit confirmation, no automatic nutrition mapping. No photo persisted by Eating Kat. PhotosPicker may retrieve iCloud assets through Apple's system service. Input size limit is checked after transfer, not a strict memory bound. No camera or ML inference yet.

Stage 2: select and audit a food-specific Core ML model, including training data rights, weights, dependencies, supported labels, confidence calibration, unknown-food rejection, device latency and diverse meal evaluation. Use Vision on-device. Never infer allergens, hidden ingredients, portion weights or absence of allergens. No external code or weights imported. Test photo cancellation, replacement, corrupt input, large images and manual fallback on simulator/device before release.
