# Pocket Judge

A Riftbound Judge-focused mobile application with hyperlinked rules and policy documents.

## Building the project

At minimum, you'll need to run `dart run build_runner build` to generate the rest of the models that the database uses.

### iOS

iOS builds require macOS with Xcode and CocoaPods; Flutter does not provide the iOS build command on Windows.

On a Mac, from the project root:

```sh
flutter pub get
dart run build_runner build
cd ios
pod install
cd ..
flutter run
```

The iOS deployment target is 15.6. To create a release IPA, configure signing for the Runner target in Xcode, then run:

```sh
flutter build ipa --release
```

## Privacy Policy

I do not collect any data and I never will. This app has always been free, and it always will be.

# Ownership

As of 04/12/2026, I have taken over active development of this app.