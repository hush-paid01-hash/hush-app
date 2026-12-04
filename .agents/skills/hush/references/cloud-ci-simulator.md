# Cloud / CI iOS Simulator Build Guide

When working from Linux (or any environment without local Xcode), use GitHub
Actions on a `macos-15` runner to produce a zipped `.app` simulator bundle
ready for upload to any browser-based cloud simulator.

## 1. Install the Workflow in an App Repository

Run the setup script from the target iOS repository root (or pass the repo path):

```bash
/path/to/hush/.agents/skills/hush/scripts/setup_ci_sim_build.sh /path/to/your-ios-app
```

This copies [build-ios-simulator.yml](../resources/build-ios-simulator.yml) to
`.github/workflows/ios-simulator-build.yml` in the target repository.

## 2. Trigger the Build & Download the `.app.zip`

Commit and push `.github/workflows/ios-simulator-build.yml`, then trigger it
manually (or via GitHub CLI if installed and authenticated):

```bash
gh workflow run ios-simulator-build.yml
gh run watch
gh run download --name ios-simulator-app --dir ./dist
```

If specifying a particular Xcode scheme:

```bash
gh workflow run ios-simulator-build.yml -f scheme=MyApp -f configuration=Debug
```

## 3. Run in a Cloud Simulator

Upload the downloaded `*-iphonesimulator.zip` artifact to your preferred cloud
simulator provider (e.g., Appetize.io, BrowserStack, or Sauce Labs), or unzip
and install it on any Mac with:

```bash
unzip dist/*-iphonesimulator.zip -d dist/
xcrun simctl install booted dist/*.app
```
