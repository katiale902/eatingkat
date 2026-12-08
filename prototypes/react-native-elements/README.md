# Eating Kat — React Native Elements UI spike

This is a standalone, **non-production design prototype**, built to evaluate [React Native Elements](https://github.com/react-native-elements/react-native-elements). It does **not** replace the SwiftUI app plan or Swift core package in [PR #1](https://github.com/katiale902/eatingkat/pull/1).

## Decision to evaluate

- If Android and web become committed release targets, a React Native UI may reduce duplicated interface work.
- If iOS remains the only target and the team values the native SwiftUI/SwiftData stack, adopting React Native Elements introduces unnecessary complexity.
- The approved tuxedo-cat image cannot be substituted. This prototype uses **typographic branding only** until the exact approved art is uploaded.
- No food recognition, camera, accounts, health data, analytics, third-party API, or persistent storage is included.
- Screens intentionally show **fictional example meals** and are not medical advice.

## Brand tokens

Copied from the approved Eating Kat brand specification (ink #29201D, cream #FFF9F4, blush #FFB8C4, rose #F7798B, white #FFFFFF). Theme values live in `src/theme.ts`; future cross-stack changes must be synchronized with the canonical brand tokens in PR #1.

## Local or hosted preview

```sh
cd prototypes/react-native-elements
npm install
npx expo start --web
```

Expo dependencies must be reviewed and locked before production. This project currently has no checked-in lockfile; the package manifest is intended as a **versioned prototype starting point**, not a verified release.

## What to review

1. Does Eating Kat need an Android or browser release?
2. Do RNE card/input/button components look and behave as intended under the brand theme?
3. Does the selected Expo/React Native/RNE combination pass installation and web rendering tests?
4. Is using a second UI stack worth the maintenance and security cost?

**Do not merge this as an app migration without an explicit architectural decision.**
