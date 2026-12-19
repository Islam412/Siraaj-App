# منصات التشغيل وحالة النسخ — Siraaj 1.2.0+3

كل المنصات تستخدم نفس الكود المشترك في `lib/` ونفس الأصول في `assets/` ونفس الاختبارات في `test/`.

## أين توجد نسخة كل منصة؟

| المنصة | مجلد المشروع (المصدر/الإعدادات) | ملفات التشغيل داخل المجلد | مكان النسخة الجاهزة بعد البناء | أمر البناء |
|---|---|---|---|---|
| **Android** | `android/` | `android/app/build.gradle.kts`، `android/app/src/main/AndroidManifest.xml`، `android/app/src/main/kotlin/com/siraaj/app/MainActivity.kt` | `releases/Siraaj-1.2.0+3-android-release.apk` (منسوخ) و`build/app/outputs/flutter-apk/app-release.apk` | `flutter build apk --release` |
| **iOS** | `ios/` | `ios/Runner/Info.plist`، `ios/Runner.xcodeproj/project.pbxproj`، `ios/Runner/AppDelegate.swift` | `build/ios/iphoneos/Runner.app` أو `build/ios/ipa/*.ipa` | `flutter build ipa --release` (على macOS + Xcode) |
| **Linux** | `linux/` | `linux/CMakeLists.txt`، `linux/runner/my_application.cc`، `linux/com.siraaj.app.desktop`، `linux/siraaj.png` | `build/linux/x64/release/bundle/` (الملف التنفيذي `siraaj`) | `flutter build linux --release` |
| **Windows** | `windows/` | `windows/CMakeLists.txt`، `windows/runner/main.cpp`، `windows/runner/Runner.rc` | `build/windows/x64/runner/Release/siraaj.exe` | `flutter build windows --release` |
| **macOS** | `macos/` | `macos/Runner/Configs/AppInfo.xcconfig`، `macos/Runner/Info.plist`، `macos/Runner/*.entitlements` | `build/macos/Build/Products/Release/Siraaj.app` | `flutter build macos --release` (على macOS + Xcode) |
| **Web** | `web/` | `web/index.html`، `web/manifest.json` | `build/web/` | `flutter build web --release` |

## هوية التطبيق الموحدة

- الاسم المعروض: **Siraaj**
- المعرف الموحد: **`com.siraaj.app`**
  - Android: `namespace` و`applicationId` = `com.siraaj.app`
  - iOS: `PRODUCT_BUNDLE_IDENTIFIER` = `com.siraaj.app`
  - macOS: `PRODUCT_BUNDLE_IDENTIFIER` = `com.siraaj.app` واسم التطبيق `Siraaj.app`
  - Linux: `APPLICATION_ID` = `com.siraaj.app` و`BINARY_NAME` = `siraaj`
  - Windows: الملف التنفيذي `siraaj.exe` واسم المنتج `Siraaj`
- الإصدار: **1.2.0+3** (versionName 1.2.0 / versionCode 3)

## الأذونات والإعدادات المضافة لكل منصة

- **Android**: `INTERNET`، `ACCESS_NETWORK_STATE`، `ACCESS_FINE_LOCATION`، `ACCESS_COARSE_LOCATION`، `RECORD_AUDIO`، بالإضافة إلى `queries` لفتح الروابط `https` والمكالمات `tel` والبريد `mailto` وخدمة التعرف على الكلام.
- **iOS**: أوصاف استخدام الموقع والميكروفون والتعرف على الكلام (`NSLocationWhenInUseUsageDescription`، `NSMicrophoneUsageDescription`، `NSSpeechRecognitionUsageDescription`) ولغات الواجهة `ar` / `en`.
- **macOS**: entitlements للشبكة (`network.client`) والموقع (`personal-information.location`) والميكروفون (`device.audio-input`) في Debug وRelease، وأوصاف الاستخدام في `Info.plist`.
- **Linux**: ملف سطح مكتب `com.siraaj.app.desktop` وأيقونة `siraaj.png` تُثبَّت داخل حزمة `bundle/share/`.
- **Windows**: بيانات المنتج والشركة والإصدار في `Runner.rc` وعنوان النافذة `Siraaj`.
- **Web**: عنوان ووصف `Siraaj` وmanifest محدث مع أيقونات وألوان.

## حالة البناء الحالية

- `flutter analyze`: 0 أخطاء compile.
- `flutter test`: كل الاختبارات ناجحة.
- **Android APK**: آخر بناء بعد إصلاح شاشتي الأحاديث والأذكار (`flutter build apk --release`) — نسخة جاهزة للتجربة على الموبايل في:
  `releases/Siraaj-1.2.0+3-android-release.apk` (حوالي 119MB، الحزمة `com.siraaj.app`، الإصدار `1.2.0`، versionCode 3، موقّعة بـ debug keys للتجربة).
  كما توجد النسخة الأصلية في `build/app/outputs/flutter-apk/app-release.apk`.
  تم تحديث Android Gradle Plugin إلى `9.1.1` وGradle Wrapper إلى `9.5.0` ليتوافق مع Flutter 3.50.3.
- **Web**: تم بناء `flutter build web --release` بنجاح والنسخة في `build/web/`، وتم تشغيلها محلياً على
  `http://127.0.0.1:8080` عبر خادم HTTP بسيط.
- بناء iOS / Linux / Windows / macOS يحتاج أدوات كل نظام:
  - iOS / macOS: جهاز macOS + Xcode.
  - Linux: `clang` + `cmake` + `ninja-build` + `pkg-config` + `libgtk-3-dev`.
  - Windows: Windows + Visual Studio C++ Build Tools.
  - هذه الأدوات غير متوفرة في بيئة التطوير الحالية، لذلك تم تحديث إعدادات المنصات والتحقق من الكود المشترك بـ `flutter analyze` و`flutter test`.

## الهوية البصرية

- الأيقونة الرئيسية: `assets/icons/app_icon.png` (1024×1024) وتم توليد كل أحجام المنصات منها
  (Android mipmaps + splash، iOS AppIcon + LaunchImage، macOS AppIcon، Windows `.ico`، Web icons/favicon، Linux icon).
- صورة البانر: `assets/images/app_banner.png` (1600×640) وتُستخدم كخلفية لبطاقة الصلاة في الصفحة الرئيسية،
  والأيقونة تظهر بجانب اسم "سراج" في شريط التطبيق.

## ملاحظة مهمة قبل النشر

- نسخة Android الحالية توقّع بـ debug keys (إعداد Flutter الافتراضي في `android/app/build.gradle.kts`). للنشر على Google Play أنشئ keystore وأضف `signingConfig` للإصدار.
