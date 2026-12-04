---
name: hush
description: >-
  Use this skill when the user asks to simulate, build, boot, install, launch,
  inspect, or debug an iPhone or iOS app in an iOS Simulator.
---

# Hush — iPhone App Simulator Workflow

Follow this workflow to validate the local environment, detect the iOS project
type, boot an iPhone Simulator, build and install the app, and verify it is
running.

## Steps

1. **Verify Environment Prerequisites**

   Run the environment check script:
   [sim_env_check.sh](./scripts/sim_env_check.sh)

   - If it fails because the host OS is not macOS (`Darwin`) or Xcode is
     missing, switch to **Cloud CI Build Mode** (Step 1b) so the user can build
     a downloadable `.app.zip` artifact on a GitHub Actions `macos-15` runner
     for any cloud simulator.

   **1b. Cloud CI Build Mode (Linux / No Local Xcode)**

   1. Read [cloud-ci-simulator.md](./references/cloud-ci-simulator.md).
   2. Install [build-ios-simulator.yml](./resources/build-ios-simulator.yml) into
      the target app repo using [setup_ci_sim_build.sh](./scripts/setup_ci_sim_build.sh).
   3. If `gh` CLI is installed and authenticated and the user wants to run the
      build now, trigger `gh workflow run ios-simulator-build.yml` and download
      the `ios-simulator-app` artifact for upload to a cloud simulator.
   4. Stop here for Linux hosts (do not invoke `boot_iphone.sh` or
      `xcrun simctl` without macOS).

2. **Detect the Project Type**

   Inspect the workspace root to identify how the iOS app is built:
   - **Native Xcode**: `*.xcworkspace` (prefer over `*.xcodeproj` if both exist)
     or `*.xcodeproj`
   - **Expo / React Native**: `package.json` containing `"expo"` or
     `"react-native"` (and an `ios/` directory or Expo prebuild config)
   - **Flutter**: `pubspec.yaml` with `flutter:` and an `ios/` directory

   Consult [ios-simulator-commands.md](./references/ios-simulator-commands.md)
   for framework-specific build, install, and launch flags.

3. **Select and Boot an iPhone Simulator**

   Run the boot helper script (pass a specific device name like `"iPhone 16"`
   if requested, or omit it to pick the newest available iPhone):
   [boot_iphone.sh](./scripts/boot_iphone.sh)

   Capture the printed `UDID` for all subsequent `xcrun simctl` and build
   commands.

4. **Build, Install, and Launch the App**

   - **Native Xcode**:
     1. List schemes if unknown: `xcodebuild -list`
     2. Build for the simulator using `-sdk iphonesimulator` and
        `-destination "id=$UDID"`.
     3. Resolve `TARGET_BUILD_DIR`, `WRAPPER_NAME`, and
        `PRODUCT_BUNDLE_IDENTIFIER` via `xcodebuild -showBuildSettings`.
     4. Install and launch:
        ```bash
        xcrun simctl install "$UDID" "$APP_PATH"
        xcrun simctl launch "$UDID" "$BUNDLE_ID"
        ```
   - **Expo / React Native / Flutter**: Follow the matching section in
     [ios-simulator-commands.md](./references/ios-simulator-commands.md) using
     `"$UDID"`.

5. **Verify & Inspect Runtime State**

   Confirm the app launched cleanly without crashing:
   - Check running processes or capture a screenshot:
     ```bash
     xcrun simctl io "$UDID" screenshot /tmp/hush-simulator.png
     ```
   - Stream recent app logs if debugging a crash or startup failure (see
     [ios-simulator-commands.md](./references/ios-simulator-commands.md)).
   - Report the booted device name, `UDID`, bundle ID (or scheme/target), and
     screenshot/log findings to the user.
