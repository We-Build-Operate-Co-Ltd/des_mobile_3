# des

A new Flutter project.

## Run on iOS

The app and its CocoaPods dependencies target iOS 16.0 or later.
Use a Mac with Flutter, Xcode, and CocoaPods installed.
The current iOS scene registration uses the Flutter 3.35.3
`FlutterPluginRegistrant` API and `FlutterSceneDelegate` to support launching
with the iOS 27 SDK. Revisit AppDelegate migration when upgrading Flutter.

```sh
flutter pub get
cd ios
pod install
cd ..
open -a Simulator
flutter devices
flutter run -d <simulator-device-id>
```

With Flutter 3.35.3 and Xcode 27.2, prefer running on a specific simulator:
the generic `flutter build ios --simulator` can fail when Flutter invokes
`lipo -verify_arch` with both `arm64` and `x86_64`.

For a physical iPhone, open `ios/Runner.xcworkspace`, configure the Runner
target's signing team for your Apple developer account, then select the device.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
