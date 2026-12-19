# CHANGES — Siraaj App

## 2026-12-19 — المساعد الذكي + تحسين الواجهة + .gitignore + الإصدار 1.2.0+3

### ملف `.gitignore`
- تحديث `.gitignore` الشامل لمشروع Flutter/Android/iOS/macOS/Linux/Windows/Web:
  مخرجات البناء والذاكرة المؤقتة، ملفات IDE، مفاتيح وkeystores، ملفات البيئة، و`releases/` وملفات APK/AAB/IPA.

### المساعد الذكي الإسلامي (جديد)
- `lib/features/assistant/services/islamic_ai_service.dart`:
  - ربط **مجاني أولاً** يدعم: Groq (مجاني) → Gemini (مجاني) → OpenRouter `:free` عند إضافة مفتاح من إعدادات المساعد
    (المفاتيح تُحفظ في `SharedPreferences` على الجهاز فقط ولا تُكتب في الكود).
  - محاولة موديل مجاني **بدون مفتاح** (Pollinations) مع مهلة قصيرة.
  - وضع محلي احتياطي يجيب بالعربية عن أساسيات الإسلام والوضوء والصلاة والصيام والزكاة والحج وفضل القرآن
    والأذكار والأدعية والأحاديث والقبلة والمسبحة، ويوجّه لأقسام التطبيق، مع تنبيه أن الفتاوى الدقيقة لأهل العلم.
- `lib/features/assistant/screens/assistant_screen.dart`: شاشة محادثة عربية متجاوبة (فاتح/داكن) بواجهة فقاعات،
  مؤشر كتابة، اقتراحات جاهزة، زر مسح المحادثة، حفظ سجل المحادثة محلياً، وورقة إعدادات لإدخال مفاتيح الموديل المجاني.
- إضافة الكارت في الرئيسية (`home_screen.dart`) + اختصار في الإعدادات + Route `/assistant` (`app_router.dart`)
  + أيقونة جديدة `assets/icons/assistant.png`.

### تحسين الواجهة وتجربة المستخدم
- توحيد تجربة الوضع الفاتح/الداكن في شاشات المساعد والأحاديث والأذكار، وتحسين التباعد والأحجام للموبايل،
  وإضافة أيقونة المساعد واقتراحات سريعة لبدء المحادثة بسهولة.

### نسخة الموبايل
- رفع الإصدار إلى **`1.2.0+3`** وبناء APK جديد (`flutter build apk --release` — 124.0MB بمعاينة القياس).
- حذف النسخة القديمة `1.1.0+2` من `releases/` وسطح المكتب، والنسخة الجديدة في:
  `releases/Siraaj-1.2.0+3-android-release.apk` و`/home/islam/Desktop/Siraaj-1.2.0+3-android-release.apk`.
- إعادة بناء نسخة الويب (`build/web/`) التي تعمل على `http://127.0.0.1:8080`.

## 2026-12-19 — إصلاح واجهة الموبايل لشاشتي الأحاديث والأذكار

### المشكلة
- في شاشتي **الأحاديث النبوية** و**أذكار اليوم** كانت القائمة الجانبية بعرض ثابت (`280` و`250` بكسل)
  داخل `Row`، فعلى الموبايل كان المحتوى يُضغط في مساحة ضيقة جداً وتتكسر الحروف العربية عمودياً
  وتختفي النصوص/الأزرار.

### الحل
- **الأحاديث (`lib/features/hadith/screens/hadith_screen.dart`)**:
  - استخدام `LayoutBuilder`: على الشاشات أقل من `760px` تتحول القائمة الجانبية إلى شريط أقسام
    أفقي قابل للتمرير (Pills) أعلى الشاشة، والمحتوى يأخذ العرض كاملاً.
  - على التابلت/الديسكتوب تبقى القائمة الجانبية بعرض `300` بشكل منظم.
  - تصميم متجاوب بالكامل للكروت: `Wrap` لشارات الحديث/المصدر، أحجام خطوط ومسافات أصغر للموبايل،
    ألوان واضحة في الوضعين الفاتح والداكن، وربط زر تبديل الوضع بثيم التطبيق العام (Riverpod).
- **الأذكار (`lib/features/azkar/screens/azkar_screen.dart` و`widgets/azkar_list_widget.dart`)**:
  - نفس النمط المتجاوب: شريط أقسام أفقي على الموبايل + قائمة جانبية على الشاشات الكبيرة.
  - إصلاح التباين والألوان للوضع الفاتح/الداكن (نص واضح على خلفية واضحة)، وتصميم كروت
    الأذكار والعداد والأزرار بشكل متجاوب، مع حفظ عدادات الأذكار فعلياً في `SharedPreferences`.
- إعادة بناء `flutter build apk --release` ونسخ الـ APK المحدث إلى
  `releases/Siraaj-1.1.0+2-android-release.apk` و`/home/islam/Desktop/`، وإعادة بناء نسخة الويب
  (`build/web/`) التي تُخدم على `http://127.0.0.1:8080`.

## 2026-12-19 — الهوية البصرية (أيقونة + صورة) وبناء APK للتجربة

### الأيقونة والصورة
- تصميم أيقونة تطبيق جديدة بهوية Siraaj (أزرق ليلي/تركواز + ذهبي): هلال ونجمة ثمانية، مصحف مفتوح،
  فوانيس، ونقشة إسلامية هندسية.
- تصميم صورة بانر عريضة (1600×640) للمسجد والهلال والفوانيس تُستخدم كخلفية لبطاقة الصلاة في الرئيسية.
- تطبيق الأيقونة على كل المنصات:
  - Android: جميع `mipmap-* / ic_launcher.png` + شاشة البداية `drawable-nodpi/launch_logo.png` مع خلفية كحلية.
  - iOS: جميع أحجام `AppIcon.appiconset` + `LaunchImage` + خلفية كحلية في `LaunchScreen.storyboard`.
  - macOS: جميع أحجام `AppIcon.appiconset`.
  - Windows: `windows/runner/resources/app_icon.ico` (أحجام متعددة حتى 256).
  - Web: `web/icons/Icon-*.png` و`web/favicon.png`.
  - Linux: `linux/siraaj.png` (256) وتُثبَّت مع desktop entry.
  - الأصل عالي الدقة: `assets/icons/app_icon.png` (1024) و`assets/images/app_banner.png` (1600×640).
- `lib/features/home/home_screen.dart`: إضافة الأيقونة بجانب اسم "سراج" في شريط التطبيق،
  واستخدام البانر كخلفية لبطاقة الصلاة مع تدرج داكن للحفاظ على وضوح النص.

### نسخة الفون (Android APK) والتشغيل
- تحديث Android Gradle Plugin إلى `9.1.1` و Gradle Wrapper إلى `9.5.0` لتوافق Flutter 3.50.3.
- بناء `flutter build apk --release` بنجاح: APK بحجم ~118MB (يشمل كل الأصول) باسم
  `com.siraaj.app` إصدار `1.1.0` (versionCode 2)، وتم نسخه إلى:
  `releases/Siraaj-1.1.0+2-android-release.apk` (موقّع بـ debug keys للتجربة).
- إعادة بناء نسخة الويب `flutter build web --release` بعد تحديث الأيقونة والصورة، وتشغيلها محلياً
  على `http://127.0.0.1:8080` من مجلد `build/web`.

## 2026-12-19 — تحديث منصات التشغيل والإصدار 1.1.0+2

### الإصدار والهوية
- رفع الإصدار في `pubspec.yaml` إلى `1.1.0+2` (ينعكس تلقائياً على Android/iOS/macOS/Windows/Web).
- توحيد الاسم الظاهر `Siraaj` والمعرف `com.siraaj.app` في كل المنصات.

### Android (`android/`)
- `AndroidManifest.xml`: إضافة أذونات `ACCESS_NETWORK_STATE` و`RECORD_AUDIO` بجانب الإنترنت والموقع،
  وإضافة `queries` لفتح `https` و`tel` و`mailto` وخدمة التعرف على الكلام (مطلوبة لـ `url_launcher` و`speech_to_text`).

### iOS (`ios/`)
- `Runner/Info.plist`: إضافة `NSMicrophoneUsageDescription` و`NSSpeechRecognitionUsageDescription`،
  تحديث `CFBundleName` إلى `Siraaj`، وإضافة `CFBundleLocalizations` (`ar`, `en`).

### macOS (`macos/`)
- `Runner/Configs/AppInfo.xcconfig` + `Runner.xcodeproj` + `Runner.xcscheme`: اسم المنتج `Siraaj.app`،
  توحيد معرف الاختبارات `com.siraaj.app.RunnerTests`، وتحديث حقوق النشر.
- `Info.plist`: أوصاف الموقع والميكروفون والتعرف على الكلام + تصنيف التطبيق Education.
- `DebugProfile.entitlements` و`Release.entitlements`: إضافة `network.client` و`personal-information.location`
  و`device.audio-input`.

### Linux (`linux/`)
- إضافة `linux/com.siraaj.app.desktop` و`linux/siraaj.png` (أيقونة 256px من `assets/icons/app_icon.png`).
- `CMakeLists.txt`: تثبيت ملف سطح المكتب والأيقونة داخل `share/applications` و`share/icons/hicolor/256x256/apps/com.siraaj.app.png`.

### Windows (`windows/`)
- `runner/Runner.rc`: تحديث `CompanyName` و`FileDescription` و`LegalCopyright` و`ProductName` إلى بيانات Siraaj
  (المطور Eng. Islam Hamdy)، مع بقاء الملف التنفيذي `siraaj.exe`.

### Web (`web/`)
- تحديث وصف الصفحة في `index.html`، وإضافة `categories` وتغيير `orientation` إلى `any` في `manifest.json`.

### التوثيق
- إضافة `PLATFORMS.md` يوضح مكان مجلدات كل منصة وأوامر البناء ومكان النسخة الجاهزة بعد البناء وحالة البناء الحالية.

## 2026-12-19

### تحسين الاستجابة (Responsive) لكل الشاشات
- تحويل شبكات العرض من أعمدة ثابتة إلى `SliverGridDelegateWithMaxCrossAxisExtent` في:
  القرآن، أسماء الله الحسنى، الكتب، المحاضرات، البودكاست، الإذاعة، قصص الأنبياء،
  الورد اليومي، الزكاة والصدقات، وشبكة آيات التسميع — فتتأقلم تلقائياً مع الهاتف
  والتابلت والشاشات المكتبية.
- `lib/features/quran/quran_screen.dart`: خلفية متوافقة مع الوضع الفاتح/الداكن،
  وإزالة رسالة "قيد التطوير" من الانتقال بين الصفحات.
- حذف النسخة القديمة المكررة غير المستخدمة `lib/features/zakat/zakat_screen.dart`
  (الشاشة الرسمية في `screens/zakat_screen.dart`).

### صفحة التواصل مع المطور
- `lib/features/contact/contact_screen.dart`: تنفيذ صفحة كاملة بدلاً من الشاشة المؤقتة، تشمل:
  - اسم المطور: **مهندس اسلام حمدى** وصورته الرمزية ودوره ونبذة ترحيبية.
  - بطاقات تواصل متجاوبة (عمود واحد على الهاتف، عمودان على التابلت، ثلاثة على الشاشة المكتبية):
    Portfolio، GitHub، LinkedIn، Facebook، Instagram، واتساب، الهاتف، البريد الإلكتروني.
  - فتح الروابط خارجياً عبر `url_launcher` مع رسالة عند التعذر، ونسخ الهاتف/البريد إلى الحافظة.
  - دعم الوضع الفاتح والداكن والخط العربي Amiri.
- `lib/features/home/home_screen.dart`: إضافة زر في شريط التطبيق وصفحة الإعدادات للانتقال إلى `/contact`.

### تحديث المنصات (Android / iOS / Linux / Windows / macOS / Web)
- إضافة منصات جديدة عبر Flutter: `windows/` · `macos/` · `web/` (مع `web/manifest.json` واسم Siraaj).
- توحيد هوية التطبيق من الاسم القديم `sabeel`:
  - Android: `namespace` و`applicationId` أصبحا `com.siraaj.app` ونقل `MainActivity.kt` إلى `com/siraaj/app/`.
  - iOS: تحديث `PRODUCT_BUNDLE_IDENTIFIER` إلى `com.siraaj.app`.
  - Linux: `BINARY_NAME = siraaj` و`APPLICATION_ID = com.siraaj.app` وعنوان النافذة `Siraaj`.
  - macOS / Windows / Web: اسم العنوان Siraaj وبيانات manifest محدثة.
- إضافة مجلدات الأصول المطلوبة في `pubspec.yaml` مع `.gitkeep`.

### حذف النسخ القديمة والملفات غير المستخدمة
- حذف مخرجات البناء القديمة `build/` والذاكرة المؤقتة القديمة `.dart_tool/`.
- حذف الشاشات المؤقتة القديمة غير المرتبطة (13 سطر "قيد التطوير") لكل من: azkar، books، hadith، lectures، muhasaba، podcast، prayer، qibla، radio، tasbih.
- حذف النسخ المكررة/المكسورة القديمة: `asma_allah/asma_allah_screen.dart`، `hijri_calendar/hijri_calendar_screen.dart`، `quran/data/quran_data.dart`، `quran/data/quran_screen.dart`، `quran/models/quran_memorization.dart`.
- حذف الملفات الغريبة: `CardThemeData`، `assets/fonts/Amiri-Regular.ttf.1`، `assets/fonts/pubspec.yaml`.

### الاختبارات والتحقق
- تحديث `test/widget_test.dart` لاختبار صفحة التواصل (الاسم، الهاتف، البريد، الروابط).
- `flutter pub get` ناجح.
- `flutter test` → ناجح (All tests passed).
- `flutter analyze` → 0 أخطاء compile (تبقى تحذيرات/infos قديمة عن `withOpacity` و`flutter/material.dart` فقط).
- `flutter build web --release` → ناجح (`build/web`).
- تعذر بناء Linux/Android محلياً لعدم توفر أدوات النظام (cmake/clang/ninja/JDK)، والكود المشترك تم فحصه بواسطة analyzer والاختبارات.
