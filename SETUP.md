# Sanad - Setup

Sanad helps elderly and low-vision people: read printed text aloud (OCR + TTS),
a live magnifier, medicine reminders with a family voice message, and a one-tap
call button. Everything works offline.

## 1. Generate the platform folders

Run inside this folder (it keeps the existing `lib/` and `pubspec.yaml`):

```
flutter create --platforms=android,ios --project-name sanad .
flutter pub get
```

If `pub get` reports a version conflict, run `flutter pub upgrade --major-versions`.

## 2. Android

### `android/app/src/main/AndroidManifest.xml`

Above `<application>`:

```xml
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.VIBRATE"/>

<queries>
    <intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>
    <intent>
        <action android:name="android.intent.action.DIAL"/>
        <data android:scheme="tel"/>
    </intent>
</queries>
```

Inside `<application>` (after the `<activity>` block):

```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```

### `android/app/build.gradle.kts`

```kotlin
android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    defaultConfig {
        minSdk = 23
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

(If your file is `build.gradle` / Groovy: `coreLibraryDesugaringEnabled true`,
`minSdkVersion 23`, and `coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'`.)

## 3. iOS (optional)

`ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Sanad uses the camera to read text and magnify.</string>
<key>NSMicrophoneUsageDescription</key>
<string>Sanad records voice messages for medicine reminders.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Sanad reads text from photos you choose.</string>
<key>LSApplicationQueriesSchemes</key>
<array><string>tel</string></array>
```

In `ios/Podfile` set `platform :ios, '15.5'` (ML Kit requirement), then `cd ios && pod install`.

## 4. Run

```
flutter analyze
flutter test
flutter run            # use a real phone: camera, mic and notifications need it
flutter build apk --release
```

## Notes

- OCR (`google_mlkit_text_recognition`, Latin script) reads English and other Latin-script text. It does not read Arabic.
- Reminders use inexact scheduling, so a notification can arrive a few minutes late. This avoids the exact-alarm permission.
- The app only reads what is printed and plays what the family recorded. It never interprets medicine or suggests doses.
- If you change the app name or package id, `flutter create` already set it; the Dart package name is `sanad`.
