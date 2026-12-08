# Photo recognition: local-first intake

Research references, not vendored dependencies:
- [FoodIQ](https://github.com/sulesyy/FoodIQ/tree/467696a87ef7e6b5745ac762c8582a3cb320538b): native Vision/Core ML workflow; hotdog demo only, no declared repository license verified.
- [Theseus food recognition](https://github.com/lannguyen0910/food-recognition/tree/c3f29ffb07b38532bc9e98fce7cb9a6a3802980f): multi-food detection and segmentation architecture; repository MIT, downstream models and data not cleared.
- [AI4Food-NutritionDB](https://github.com/BiDAlab/AI4Food-NutritionDB/tree/2096ac6608d80d2d501d8469c138d2a2883eb93d): hierarchical taxonomy and benchmark design; redistribution rights not established.

Stage 1: system PhotosPicker, temporary downsampled preview, manual visible-food candidate, explicit confirmation, no automatic nutrition mapping. No photo persisted by Eating Kat. PhotosPicker may retrieve iCloud assets through Apple's system service. Input size limit is checked after transfer, not a strict memory bound. No camera or ML inference yet.

Stage 2: select and audit a food-specific Core ML model, including training data rights, weights, dependencies, supported labels, confidence calibration, unknown-food rejection, device latency and diverse meal evaluation. Use Vision on-device. Never infer allergens, hidden ingredients, portion weights or absence of allergens. No external code or weights imported. Test photo cancellation, replacement, corrupt input, large images and manual fallback on simulator/device before release.

## Core ML integration sources (reviewed 2026-12-08)

- [binaryloader/core-ml-model-conversion](https://github.com/binaryloader/core-ml-model-conversion/tree/8308d655015f8dd6475bc3d5e6952f7e7db99e85) (repository MIT): iOS 17 SwiftUI + Vision/Core ML wrapper, PyTorch-to-Core-ML conversion, and quantization examples. MobileNetV2 is a generic image classifier, **not** an approved food-specific model. Conversion scripts and Python packages have not been executed or audited.
- [ihar-shalouski/ios-coreml-demos](https://github.com/ihar-shalouski/ios-coreml-demos/tree/e813ce5c7f13c3c0de352f63f47e73e3db3579ab) (README states MIT; no repository-level license declaration verified): on-device top-five classifications and camera handling. Its build script auto-downloads model assets; **do not import or run this script**. Model rights, checksums and sources must be verified separately.

### Integration contract

A future food-specific model must be placed behind a locally owned Vision/Core ML adapter. The core domain handles candidate labels as *unverified suggestions* with optional confidence evidence; only explicit user confirmation produces a diary ingredient. Invalid scores, empty labels and duplicate class labels are discarded. Confidence is *not* an allergy probability. Missing hidden ingredients cannot be inferred, and visual recognition cannot establish that allergens are absent.

No model, weights, automatic model download, external ML runtime, or camera permissions are introduced in this stage. Keep the current PhotosPicker/manual flow usable if a model is unavailable, fails, or rejects the image. An on-device classifier requires an audited food-specific model, a reproducible model artifact with SHA-256 and rights, latency/memory review, and simulator/device checks prior to enabling inference.
