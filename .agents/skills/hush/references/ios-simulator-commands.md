# iOS Simulator Commands Reference

Use these commands once `UDID` has been resolved and booted via
`./scripts/boot_iphone.sh`.

## 1. Native Xcode (`*.xcworkspace` / `*.xcodeproj`)

Discover schemes:

```bash
xcodebuild -list
```

Resolve build outputs and bundle identifier without guessing DerivedData paths:

```bash
# Replace -workspace with -project if there is no .xcworkspace
BUILD_SETTINGS=$(xcodebuild \
  -workspace App.xcworkspace \
  -scheme App \
  -sdk iphonesimulator \
  -destination "id=$UDID" \
  -showBuildSettings)

TARGET_BUILD_DIR=$(printf '%s\n' "$BUILD_SETTINGS" | awk -F ' = ' '/TARGET_BUILD_DIR =/ {print $2; exit}')
WRAPPER_NAME=$(printf '%s\n' "$BUILD_SETTINGS" | awk -F ' = ' '/WRAPPER_NAME =/ {print $2; exit}')
BUNDLE_ID=$(printf '%s\n' "$BUILD_SETTINGS" | awk -F ' = ' '/PRODUCT_BUNDLE_IDENTIFIER =/ {print $2; exit}')
APP_PATH="$TARGET_BUILD_DIR/$WRAPPER_NAME"
```

Build, install, and launch:

```bash
xcodebuild \
  -workspace App.xcworkspace \
  -scheme App \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination "id=$UDID" \
  build

xcrun simctl install "$UDID" "$APP_PATH"
xcrun simctl launch "$UDID" "$BUNDLE_ID"
```

## 2. Expo / React Native

- **Expo (dev client / native build)**:
  ```bash
  npx expo run:ios --device "$UDID"
  ```
- **Expo Go**:
  ```bash
  npx expo start --ios
  ```
- **React Native CLI**:
  ```bash
  npx react-native run-ios --udid "$UDID"
  ```

## 3. Flutter

```bash
flutter run -d "$UDID"
```

## 4. Inspection, Debugging & Lifecycle

- **Stream app logs**:
  ```bash
  xcrun simctl spawn "$UDID" log stream --level debug --predicate 'subsystem == "'"$BUNDLE_ID"'"'
  ```
- **Capture screenshot**:
  ```bash
  xcrun simctl io "$UDID" screenshot /tmp/hush-simulator.png
  ```
- **Open a deep link / universal link**:
  ```bash
  xcrun simctl openurl "$UDID" "myapp://example/path"
  ```
- **Grant/reset permissions** (e.g., `camera`, `location`, `photos`):
  ```bash
  xcrun simctl privacy "$UDID" grant location "$BUNDLE_ID"
  ```
- **Terminate or uninstall**:
  ```bash
  xcrun simctl terminate "$UDID" "$BUNDLE_ID"
  xcrun simctl uninstall "$UDID" "$BUNDLE_ID"
  ```
- **Shut down simulator**:
  ```bash
  xcrun simctl shutdown "$UDID"
  ```
