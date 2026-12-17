# Smart Q Flutter (Owner / Staff / Doctor / Mechanic / Admin)

Non-customer mobile app for Smart Q queue system.

## Setup

```bash
flutter create . --project-name smart_q_flutter
flutter pub get
```

Set API URL in `lib/core/api/api_config.dart` (ngrok or server).

Demo login: any email/password → OTP **123456**

## Git

```bash
git init
git add .
git commit -m "Initial Smart Q Flutter app"
git branch -M main
git remote add origin https://github.com/YOUR_USER/smart-q-flutter.git
git push -u origin main
```

## Build APK (testing)

```bash
flutter pub get
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk

# smaller split APKs:
flutter build apk --split-per-abi
```

Install on phone:
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

Or copy the APK to the phone and open it (enable Install unknown apps).

## Android cleartext / ngrok

If using HTTP (not HTTPS), set in `android/app/src/main/AndroidManifest.xml`:

```xml
<application
    android:usesCleartextTraffic="true"
    ...>
```

ngrok HTTPS does not need this.
