# منصات التشغيل وحالة النسخ — Siraaj 2.6.0+18

كل المنصات تستخدم نفس الكود المشترك في `lib/` ونفس الأصول في `assets/` ونفس الاختبارات في `test/`.

## أين توجد نسخة كل منصة؟

| المنصة | مجلد المشروع (المصدر/الإعدادات) | ملفات التشغيل داخل المجلد | مكان النسخة الجاهزة بعد البناء | أمر البناء |
|---|---|---|---|---|
| **Android** | `android/` | `android/app/build.gradle.kts`، `android/app/src/main/AndroidManifest.xml`، `android/app/src/main/kotlin/com/siraaj/app/MainActivity.kt` | `releases/Siraaj-2.6.0+18-android-release.apk` (منسوخ) و`build/app/outputs/flutter-apk/app-release.apk` | `flutter build apk --release` |
| **iOS** | `ios/` | `ios/Runner/Info.plist`، `ios/Runner.xcodeproj/project.pbxproj`، `ios/Runner/AppDelegate.swift` | `build/ios/iphoneos/Runner.app` أو `build/ios/ipa/*.ipa` | `flutter build ipa --release` (على macOS + Xcode) |
| **Linux** | `linux/` | `linux/CMakeLists.txt`، `linux/runner/my_application.cc`، `linux/com.siraaj.app.desktop`، `linux/siraaj.png` | `build/linux/x64/release/bundle/` (الملف التنفيذي `siraaj`) | `flutter build linux --release` |
| **Windows** | `windows/` | `windows/CMakeLists.txt`، `windows/runner/main.cpp`، `windows/runner/Runner.rc` | `build/windows/x64/runner/Release/siraaj.exe` | `flutter build windows --release` |
| **macOS** | `macos/` | `macos/Runner/Configs/AppInfo.xcconfig`، `macos/Runner/Info.plist`، `macos/Runner/*.entitlements` | `build/macos/Build/Products/Release/Siraaj.app` | `flutter build macos --release` (على macOS + Xcode) |
| **Web** | `web/` | `web/index.html`، `web/manifest.json` | `build/web/` | `flutter build web --release --no-web-resources-cdn` |

## هوية التطبيق الموحدة

- الاسم المعروض: **Siraaj**
- المعرف الموحد: **`com.siraaj.app`**
  - Android: `namespace` و`applicationId` = `com.siraaj.app`
  - iOS: `PRODUCT_BUNDLE_IDENTIFIER` = `com.siraaj.app`
  - macOS: `PRODUCT_BUNDLE_IDENTIFIER` = `com.siraaj.app` واسم التطبيق `Siraaj.app`
  - Linux: `APPLICATION_ID` = `com.siraaj.app` و`BINARY_NAME` = `siraaj`
  - Windows: الملف التنفيذي `siraaj.exe` واسم المنتج `Siraaj`
- الإصدار: **2.6.0+18** (versionName 2.6.0 / versionCode 18)

## الأذونات والإعدادات المضافة لكل منصة

- **Android**: `INTERNET`، `ACCESS_NETWORK_STATE`، `ACCESS_FINE_LOCATION`، `ACCESS_COARSE_LOCATION`، `RECORD_AUDIO`، `POST_NOTIFICATIONS`، `RECEIVE_BOOT_COMPLETED`، `SCHEDULE_EXACT_ALARM`، `VIBRATE`، `usesCleartextTraffic` لشبكة LAN، مستقبلات `ScheduledNotificationReceiver`/`ScheduledNotificationBootReceiver`، أيقونة إشعار `ic_stat_siraaj`، بالإضافة إلى `queries` لفتح الروابط `https` والمكالمات `tel` والبريد `mailto` وخدمة التعرف على الكلام. `compileSdk = 37` (مطلوب لـ flutter_local_notifications 23). اختيار أيقونة مخصصة يستخدم photo picker ولا يحتاج أذونات تخزين إضافية.
- **iOS**: أوصاف استخدام الموقع والميكروفون والتعرف على الكلام والشبكة المحلية ومكتبة الصور (`NSLocationWhenInUseUsageDescription`، `NSMicrophoneUsageDescription`، `NSSpeechRecognitionUsageDescription`، `NSLocalNetworkUsageDescription`، `NSPhotoLibraryUsageDescription`) مع ATS للشبكة المحلية، `UNUserNotificationCenter.delegate` في `AppDelegate.swift`، وأصوات الإشعارات مضافة إلى الحزمة، ولغات الواجهة `ar` / `en`.
- **macOS**: entitlements للشبكة (`network.client`) والموقع (`personal-information.location`) والميكروفون (`device.audio-input`) في Debug وRelease، وأوصاف الاستخدام في `Info.plist`.
- **Linux**: ملف سطح مكتب `com.siraaj.app.desktop` وأيقونة `siraaj.png` تُثبَّت داخل حزمة `bundle/share/`.
- **Windows**: بيانات المنتج والشركة والإصدار في `Runner.rc` وعنوان النافذة `Siraaj`.
- **Web**: عنوان ووصف `Siraaj` وmanifest محدث مع أيقونات وألوان.

## حالة البناء الحالية

- `flutter analyze`: 0 أخطاء compile و0 warnings (باقي infos قديمة).
- `flutter test`: 41/41 ناجحة (منها اختبارات تلاوات القراء وزوايا القبلة والمظهر وأيقونات الأقسام ومزامنة تفضيلات الحساب وصلاحيات المحتوى والمحتوى الجديد).
- **Android APK**: آخر بناء بعد تحسينات 2.6.0+18 (`flutter build apk --release`) — نسخة جاهزة للتجربة على الموبايل في:
  `releases/Siraaj-2.6.0+18-android-release.apk` (الحزمة `com.siraaj.app`، الإصدار `2.6.0`، versionCode 18، موقّعة بـ debug keys للتجربة).
  كما توجد النسخة الأصلية في `build/app/outputs/flutter-apk/app-release.apk`.
  تم تحديث Android Gradle Plugin إلى `9.1.1` وGradle Wrapper إلى `9.5.0` ليتوافق مع Flutter 3.50.3.
- **Web**: تم بناء `flutter build web --release --no-web-resources-cdn` بنجاح والنسخة في `build/web/` (`version.json` = 2.6.0 / 18) مع تضمين CanvasKit والموارد محلياً بدون CDN، وتم تشغيلها محلياً على
  `http://127.0.0.1:8080` عبر `run.sh` (خدمة الويب + خادم المزامنة).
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


## الحسابات والصلاحيات (1.3.0+4)

- أول تشغيل ينشئ حسابَي مشرف عام: `admin` / `admin123` (البريد `admin@siraaj.app`) وحساب المالك super (`islam@gmail.com` / اسم المستخدم `super` / كلمة المرور `super`) بكل الصلاحيات — يُنصح بتغيير كلمتي المرور قبل الاستخدام الحقيقي.
- أي حساب جديد (تسجيل ذاتي أو من لوحة التحكم بدور «مستخدم عادي») يحصل على صلاحيات **مشاهدة كل المحتوى فقط**: القرآن، الأحاديث، الأذكار، الأدعية، الصلاة، القبلة، الزكاة، وغيرها — بدون صلاحيات إدارة.
- لوحة التحكم (`/dashboard`) تظهر لحساب المشرف فقط (أو لأي دور يُمنح صلاحية `dashboard.view`):
  - **نظرة عامة**: إحصائيات كل البيانات (المستخدمون، النشطون، الأدوار، الصلاحيات، الإعلانات، الأحاديث/الأذكار المضافة والأصلية).
  - **المستخدمون**: إنشاء/تعديل (الاسم، البريد، الدور، كلمة المرور، التفعيل)/حذف.
  - **الأدوار والصلاحيات**: إنشاء أدوار مخصصة، تعديل صلاحيات كل دور، حذف الأدوار (مع نقل المستخدمين لدور مستخدم عادي).
  - **المحتوى**: 23 قسماً قابلة للإضافة/التعديل/الحذف: الإعلانات، الأحاديث والأذكار (المضافة + التصنيفات + المكتبة)، الكتب، المحاضرات، البودكاست، الإذاعات، القصص، الفيديوهات، روابط التواصل، الأدعية، أسماء الله الحسنى، المحاسبة، الزكاة والصدقات، المدن والمواقيت، القراء، القراءات، كتب التفسير، خطط الختمة — كلها تُبذَر من البيانات المضمّنة وتُزامن لكل الأجهزة.
  - **الإعدادات**: تفعيل/إيقاف التسجيل الذاتي، وإدارة حساب المشرف.
  - **الواجهة والأيقونات** (`manage_ui`): إخفاء/إظهار الأقسام عاماً، تغيير أيقوناتها، وتحديد المظهر العام لكل الأجهزة (نمط الثيم، لوحة الألوان، لون التمييز، الخط، حجم الخط، شكل الحواف، إطار الأيقونة، تقليل الحركة، إلزام الجميع بمظهر المشرف) عبر المزامنة.
- كلمات المرور تُخزَّن كـ Salt + SHA-256 عبر حزمة `crypto`، والبيانات محفوظة محلياً في `SharedPreferences`.


## تحديث القبلة ومواقيت الصلاة والتقويم (كان في 1.4.0+5)

- `lib/features/qibla/services/qibla_service.dart`: تصحيح معادلة اتجاه القبلة (كانت تحسب الاتجاه من الكعبة إلى المستخدم بالعكس) — الآن تعطي bearing الصحيح من موقع المستخدم إلى الكعبة.
- `lib/core/providers/prayer_providers.dart`: مصدر واحد مشترك (`prayerProvider`) للموقع ومواقيت الصلاة والتقويم:
  - يحفظ الموقع/المدينة المختارة تلقائياً ويستخدمه في الرئيسية وشاشة الصلاة والقبلة.
  - يحسب الصلاة التالية والعدّاد المتبقي لحظياً (ويتعامل مع ما بعد العشاء بالانتقال لفجر الغد).
  - يحسب اتجاه القبلة والمسافة للكعبة من نفس الموقع.
- `lib/features/home/home_screen.dart`: بطاقة الصلاة تقرأ من المصدر المشترك، وتعرض التاريخ الميلادي وتحته الهجري.
- `lib/features/prayer/screens/prayer_screen.dart`: إعادة تصميم شاشة الصلاة متجاوبة ومربوطة بنفس المصدر (تحديث الموقع، اختيار مدينة، نظام 12/24 ساعة، تمييز الصلاة التالية).
- `lib/features/qibla/screens/qibla_screen.dart`: شاشة قبلة جديدة بالبوصلة الحقيقية (flutter_compass مع fallback للمغناطيسية) تدور مع الهاتف، مؤشر الكعبة الذهبي، تنبيه عند محاذاة القبلة، المسافة للكعبة، واختيار المدينة/تحديث الموقع.
- `lib/features/calendar/screens/calendar_screen.dart`: عرض التقويم الميلادي أولاً وتحتَه التاريخ الهجري (في الترويسة وبطاقة اليوم).
- إضافة `flutter_compass` واختبارات `test/qibla_prayer_test.dart` (اتجاه القبلة من القاهرة/مكة، ترتيب المواقيت، الحالة المشتركة).


## تحديث الأيقونات والواجهة والمساعد (1.5.0+6 / 1.6.0+7)

- **فتح التطبيق بدون تسجيل دخول**: شاشة الدخول مقتصرة على لوحة التحكم فقط، وتم إخفاء التسجيل وبيانات الدخول من الشاشة.
  التطبيق العادي (القرآن، الصلاة، القبلة، المساعد، الأذكار...) يفتح مباشرة منذ أول تشغيل.
- **حزمة أيقونات جديدة موحّدة**: 17 أيقونة أقسام + أيقونة التطبيق الرئيسية (خلفيات متدرجة كحلي/تركواز + ذهبي،
  رسم متجهي نظيف) مطبقة على Android/iOS/macOS/Windows/Web/Linux. حجم `assets/icons` انخفض من ~50MB إلى ~2MB،
  وحجم APK انخفض من ~124MB إلى ~72MB.
- **تحسين الواجهة والثيم العام**: خط Amiri افتراضياً، أزرار/حقول/سنيك بار/انتقالات Cupertino محسّنة،
  بطاقات أقسام جديدة بلمسة متدرجة، اختصارات سريعة (القبلة، الصلاة، المساعد)، عنوان قسم وعدد الأقسام،
  وتذييل إصدار في الإعدادات.
- **المساعد الذكي**: ربط بموديل مجاني بدون مفتاح (LLM7 · gpt-oss:20b) ثم Pollinations كبديل، مع مفاتيح Groq/Gemini/OpenRouter
  المجانية الاختيارية والوضع المحلي عند تعذر الاتصال.
- **القبلة**: حركة انسيابية للبوصلة (TweenAnimationBuilder بأقصر مسار زاوي) مع اهتزاز عند الوصول للاتجاه الصحيح.
- **النسخة الحالية**: 2.6.0+18 — APK في `releases/Siraaj-2.6.0+18-android-release.apk`.


## وضع الأوفلاين الكامل والإصدارات المنشورة

- **محتوى محلي داخل التطبيق**:
  - `assets/quran/quran_uthmani.json`: القرآن كاملاً (114 سورة) مع بيانات السور والآيات.
  - `assets/quran/tafsir_muyassar.json`: التفسير الميسر كاملاً.
  - `assets/audio/quran/` (37 آية) و`assets/audio/surahs/` (8 سور كاملة): تلاوات محفوظة للفاتحة وقصار السور للمصحف/التسميع/البودكاست/المحاضرات/الإذاعة.
  - `assets/audio/reciters/` (703 ملفات MP3، 19 قارئاً × 8 سور قصيرة): تلاوات مستقلة لكل قارئ أوفلاين (الفاتحة وقصار السور).
  - `assets/fonts/`: 4 خطوط عربية محلية (Amiri, Noto Naskh, Noto Sans, Droid Kufi) — أُزيلت حزمة `google_fonts` ولا يتم جلب أي خطوط من الإنترنت.
- **شاشات تعمل أوفلاين بالكامل**:
  - القرآن (`quran_reader`)، التفسير (`tafsir`)، التسميع/الحفظ (`memorization` + `smart_memorization`)، الورد اليومي (`quran_tracker`).
  - البودكاست (`podcast`) والمحاضرات (`lecture`) والإذاعة (`radio`) بقوائم تلاوات محفوظة داخل الجهاز.
  - المكتبة (`books`) بواجهة محلية بدون روابط PDF خارجية، القصص (`stories`) بصور محلية بدون إنترنت، والمساعد الذكي بوضع محلي عند عدم توفر الشبكة.
  - الحديث والأذكار والأدعية والزكاة والتقويم والأسماء الحسنى والمسبحة والمحاسبة والمواقيت والقبلة تعمل محلياً.
- **المساعد الذكي (يُسمح له بالإنترنت)**: موديلات مجانية قوية عند توفر الشبكة: OpenRouter Free Router (`openrouter/free`) / Gemini 2.5 Flash / Groq، مع LLM7 (`gpt-oss:20b`) ثم Pollinations بدون مفتاح، ووضع محلي احتياطي بدون إنترنت.
- **الحزم المنشورة في `releases/`**:
  - `Siraaj-1.9.0+10-android-release.apk` (~73MB) — مبني فعلياً.
  - `Siraaj-1.9.0+10-web.zip` (~31MB) — مبني فعلياً.
  - `Siraaj-1.9.0+10-source.zip` — المصدر الكامل لكل المنصات.
  - تفاصيل كل منصة وأوامر البناء في `releases/README.md`.
- **المنصات التي تحتاج جهازها للبناء**: iOS/macOS (macOS + Xcode)، Windows (Windows + VS Build Tools)، Linux (clang + cmake + ninja + pkg-config + GTK3).


## تحديث 1.8.0+9 (2026-12-25) — سابق

- أُضيف `run.sh` لتشغيل نسخة الويب على `http://127.0.0.1:8080` (`--build` / `--no-open` / `--stop`).
- أُضيفت صورة المطور `assets/images/developer.jpg` في صفحة التواصل.
- أُنشئت وثائق `AGENTS.md` و`docs/ROADMAP.md` للمراحل 1..8.
- استُبدلت جميع مخرجات `1.8.0+9` بمخرجات `1.9.0+10` أدناه.


## تحديث 1.9.0+10 (2026-12-25) — Responsive كامل لكل الشاشات
- إضافة `lib/core/responsive/responsive.dart`: `Responsive` (نقاط توقف 600/1024، حشوات، حدود حوارات/Sheets)، `CenteredContent`، `ResponsiveAppBarTitle`، `ResponsiveSheetBody`.
- تحديث 30 شاشة لدعم 320px حتى الشاشات العريضة بدون overflow: عناوين AppBar بخط واحد ellipsis، شرائط تبويبات/تصنيفات قابلة للتمرير، شبكات متكيفة، Bottom Sheets قابلة للتمرير ومحدودة، حوارات بعرض مقيّد، تمركز المحتوى للشاشات العريضة.
- الإصدار الحالي: **1.9.0+10** (versionName `1.9.0` / versionCode `10`) على Android وiOS (إعدادات iOS جاهزة للبناء على macOS + Xcode).
- المخرجات المبنية:
  - `releases/Siraaj-1.9.0+10-android-release.apk` (~76.2MB) — SHA-256: `2a78f964eb4fdc88931555c44c7d69ca31dbe8df2ae774d3813cdb070cdb4d3e`.
  - `releases/Siraaj-1.9.0+10-web.zip` (~31MB) — SHA-256: `7a8127f57442305676f4acd20ea291172429c269780d01616fcd496e7fd24adc`.
  - `releases/Siraaj-1.9.0+10-source.zip` (~18MB) — SHA-256: `fc4b9a058cbcffa0ac8ce7506178527e51cd9baa0a4f2c05774983acdf0b5b96`.
  - `/home/islam/Desktop/Siraaj-1.9.0+10-android-release.apk`.
  - `build/web/version.json` = `1.9.0` / build `10`.
- حذف نسخ `1.8.0+9` القديمة من `releases/` ومن سطح المكتب.
- `flutter analyze`: 0 أخطاء compile؛ `flutter test`: 10 اختبارات ناجحة.

## تحديث 2.2.0+13 (2026-12-28) — تخصيص واجهة كامل + كل المحتوى من لوحة التحكم + أصوات الأذان والعدّ
- نظام ثيم ديناميكي كامل (`app_palette.dart` + `app_text.dart` + `app_theme.dart`): 10 لوحات ألوان، 12 لون تمييز، 3 أنماط ثيم، 4 خطوط عربية مضمّنة، حجم خط، 4 أشكال حواف، إطارات أيقونات، تقليل الحركة — لكل مستخدم بشكل مستقل + إعدادات مظهر عامة للمشرف تُزامن للجميع (مع `followGlobalAppearance`/`forceAppearance`).
- إزالة `google_fonts` نهائياً واستبدال كل الاستدعاءات بـ `AppText`/`AppColors` (خطوط وألوان محلية 100%).
- لوحة التحكم تدير الآن 23 قسماً من المحتوى: إضافة `hadithCategories/hadithLibrary`, `azkarCategories/azkarLibrary`, `duas`, `asmaAllah`, `muhasaba`, `zakat`, `cities`, `reciters`, `qiraat`, `tafsirBooks`, `khatamPlans` مع شاشات ديناميكية وبذر تلقائي ومزامنة `replace` كاملة.
- أصوات جديدة: 3 نسخ أذان مشتقة (`adhan_short`, `adhan_calm`, `adhan_clear`) و6 نقرات عدّ (`tick_soft/wood/click/bell/drop/deep`) في assets + Android raw + iOS Runner/pbxproj، مع منتقي صوت العدّ المحفوظ في المسبحة والأذكار ومنتقي أصوات الأذان في التذكيرات.
- `flutter analyze`: 0 errors/warnings؛ `flutter test`: 25/25؛ بناء APK (~81MB) وWeb (`version.json` = 2.2.0 / 13).
- المخرجات:
  - `releases/Siraaj-2.2.0+13-android-release.apk` — SHA-256: `b63beaf0f16166c8cb3e4af22870c09042cb7736bb45e71376e09b8a43c7947f`.
  - `releases/Siraaj-2.2.0+13-web.zip` — SHA-256: `e3c0646d2e438b441dd26aa6ee3e566779eb201b8eaa3320361b406641fdf87b`.
  - `releases/Siraaj-2.2.0+13-source.zip` — SHA-256: `058c2adab74b0708962d02969975490781f3aadc4dd323d18d72a538d71e9346`.
  - `/home/islam/Desktop/Siraaj-2.2.0+13-android-release.apk`.
  - `build/web/version.json` = `2.2.0` / build `13`.
- حذف نسخ `2.1.0+12` القديمة من `releases/` ومن سطح المكتب.

## تحديث 2.1.0+12 (2026-12-27) — لوحة تحكم شاملة + فيديوهات + روابط + مزامنة كل المحتوى
- دخول إلزامي للوحة التحكم في كل مرة، مع صلاحيات admin/dashboard.view/أي صلاحية إدارة.
- تبويب المحتوى يدير كل البيانات: إعلانات، أحاديث، أذكار، كتب، محاضرات، بودكاست، إذاعات، قصص، فيديوهات، وروابط تواصل (إضافة/تعديل/حذف).
- قسم فيديوهات جديد `/videos` + شاشات المحتوى تقرأ من المزوّد الديناميكي وتفتح الروابط الخارجية.
- خادم المزامنة والخادم العام `/api/state` ينشران كل مجموعات المحتوى لكل الأجهزة (حتى غير المسجّلة) مع حماية الكتابة بـ `manage_content`.
- `flutter analyze`: 0 errors/warnings؛ `flutter test`: 24/24؛ بناء APK (~78MB) وWeb (2.1.0 / 12).
- المخرجات:
  - `releases/Siraaj-2.2.0+13-android-release.apk` — SHA-256: `dc2b4977a81fe20a089f9972a5c1b1cea7295e0bd2ce3911e347b35ef2890155`.
  - `releases/Siraaj-2.1.0+12-web.zip` — SHA-256: `9b15af65aac3f84fa7bd1f6635942b8171227fd5700b2d972c5fc744e6c68331`.
  - `releases/Siraaj-2.1.0+12-source.zip` — SHA-256: `7122163246e0817aca8bd7ebae36436a9bfdedacd1ba9dc65affb1fb69bcfdbd`.
  - `/home/islam/Desktop/Siraaj-2.1.0+12-android-release.apk`.
  - `build/web/version.json` = `2.1.0` / build `12`.
- حذف نسخ `2.0.0+11` القديمة من `releases/` ومن سطح المكتب.

## تحديث 2.0.0+11 (2026-12-27) — المساعد الصوتي + المزامنة + التذكيرات + التخصيص + super
- حساب المالك super (`islam@gmail.com` / `super`) بكل الصلاحيات + `manage_ui` + حماية الأدوار والمشرفين.
- المساعد: إدخال صوتي + أوامر فتح الأقسام/الثيم/الأذان/إضافة تذكيرات.
- التذكيرات: أذان + صلاة على النبي ﷺ + أذكار مخصصة، بأصوات مضمّنة وإشعارات أصلية على Android/iOS/macOS ومحرك داخل التطبيق على Web/سطح المكتب.
- المزامنة: خادم Python مدمج `tools/sync_server.py` يعمل مع `run.sh` على 8080 (ويب + API) مع صلاحيات وطابور تعديلات وواجهة `/sync`.
- التخصيص: إعدادات مستقلة لكل مستخدم (`/appearance`) + إعدادات المشرف العامة للأيقونات والظهور (`uiConfig`) تُزامن لكل الأجهزة.
- `flutter analyze`: 0 errors/warnings؛ `flutter test`: 20/20؛ بناء APK وWeb جديدين (2.0.0+11).
- المخرجات:
  - `releases/Siraaj-2.2.0+13-android-release.apk` (~80.5MB) — SHA-256: `0e485a4025da4553baad9c523c40ff4afb80668be443f9a87b02f7437c8fa22b`.
  - `releases/Siraaj-2.0.0+11-web.zip` (~33MB) — SHA-256: `521b4ebccd2d11cc8c31ab8ae6db8010711753a63da88e6f161232c0364c47e5`.
  - `releases/Siraaj-2.0.0+11-source.zip` (~25MB) — SHA-256: `4ff9625fd475b4c7a1834828ebcc44a1de516db1a9d85f4000c8f5a51f92cebb`.
  - `/home/islam/Desktop/Siraaj-2.0.0+11-android-release.apk`.
  - `build/web/version.json` = `2.0.0` / build `11`.
- حذف نسخ `1.9.0+10` القديمة من `releases/` ومن سطح المكتب.

## تحديث 2.3.0+15 (2026-12-29)

- **تخصيص المظهر الكامل مع معاينة حية:** ألوان مخصصة (أساسي/تمييز/خلفية/بطاقات/حقول/نص)، خط عناوين، أسلوب الحقول (filled/outlined/underline)، خلفية ثابتة أو متدرجة — لكل مستخدم على حدة مع معاينة فورية (`LiveAppearancePreview`) في `/appearance` ولوحة المشرف.
- **مزامنة تفضيلات الحساب (`userPrefs`):** حفظ/سحب تفضيلات كل حساب عبر الخادم مع منع تعديل تفضيلات حساب آخر، فتنتقل التخصيصات بين الأجهزة وبين الحسابات على الجهاز الواحد.
- **تحرير المحتوى بالصلاحيات:** `manage_content` مطلوبة لكل إضافة/تعديل/حذف للمحتوى عبر `ContentNotifier`.
- **إصلاح تلاوة الآيات:** إعادة تنزيل 703 ملفات تلاوات كاملة لـ 19 قارئاً (إجمالي ~17.6MB) وضبط `ReleaseMode.stop` وإيقاف المشغّل عند تغيير السورة.
- **أوفلاين كامل:** خيار «دون إنترنت» للمساعد مع تراجع سريع محلي، وبناء Web بـ `--no-web-resources-cdn` (CanvasKit محلي).
- **الإصدار:** `2.3.0+15` — `flutter analyze` 0 errors/warnings، `flutter test` 36/36، بناء APK وWeb جديدين.

## تحديث 2.6.0+18 (2026-12-31)

- **زر تبديل اللغة داخل التطبيق:** عربية (RTL) ↔ إنجليزية (LTR) في شريط الرئيسية وقائمة الإعدادات مع حفظ في `siraaj_locale_v1`.
- **ترجمة واجهات الأقسام الأساسية:** الرئيسية، المظهر، القرآن، الأذكار، الأحاديث، أسماء الله، الفيديوهات، أوقات الصلاة، القبلة، أحب الأعمال، السنة (مع بقاء النصوص الدينية عربية).
- **توثيق إنجليزي/عربي بالصور:** `README.md` + `README.ar.md` + `docs/screenshots/`.
- **تحديث الإصدار لكل المنصات:** Android/iOS/macOS/Web `2.6.0 / 18`، Windows/Linux `2.6.0`، Web `version.json` = `2.6.0 / 18`.
- `flutter analyze`: 0 errors/warnings؛ `flutter test`: 41/41؛ بناء APK (115,338,361 بايت) وWeb جديدين.
- SHA-256:
  - APK: `77a126b7a9a72909c8ac39bc8adab298f67913efbd4e20430615c7795561ad34`
  - Web: `8b2f78b22950e6fcdb694829e2211587c01460f73fe7db622f0861fca4b41592`
  - Source: `9c4ece1e87b4f1ae8ff0706e1c67092b8216b3ab38574f70ceac2684b123e99d`

## تحديث 2.5.0+17 (2026-12-31)

- **خلفية صورة لبانر الصلاة:** إظهار `assets/images/app_banner.png` بوضوح خلف بطاقة الصلاة في الرئيسية مع تظليل داكن شفاف يحافظ على قراءة النصوص.
- **أيقونات الأقسام:** المشرف يرفع أيقونة مخصصة من جهازه (تُصغّر وتُضغط وتُزامن كـ data URI بعد تحقق السيرفر)، والمستخدم العادي يختار من 20 أيقونة مضمّنة ثابتة لقسمه الخاص (`UserUiPrefs.iconOverrides`) مع استعادة الافتراضية.
- **قسم «أحب الأعمال إلى الله»:** `/best-deeds` — مواسم رمضان والعشر الأوائل من ذي الحجة ويوم عرفة والعشر الأواخر و«أحب الأعمال» العامة مع أدلة قرآنية ونبوية وكشف تلقائي للموسم الهجري.
- **قسم «تعالوا نعيش على سنة النبي ﷺ»:** `/sunnah` — 7 تصنيفات و50 سنة عملية مع دليل وورد يومي محفوظ محلياً يتجدد كل يوم.
- **أيقونات جديدة:** `assets/icons/best_deeds.png` و`assets/icons/sunnah.png` وإضافتهما لخيارات الأيقونات الثابتة.
- **أذونات iOS:** إضافة `NSPhotoLibraryUsageDescription`.
- **تحديث الإصدار لكل المنصات:** Android `versionName 2.5.0 / versionCode 17`، iOS `MARKETING_VERSION 2.5.0 / build 17`، macOS `2.5.0 / 17`، Windows `2.5.0`، Linux `APPLICATION_VERSION 2.5.0`، Web `2.5.0 / 17`.
- `flutter analyze`: 0 errors/warnings؛ `flutter test`: 38/38؛ بناء APK (115,043,289 بايت) وWeb جديدين.

## تحديث 2.4.0+16 (2026-12-29)

- **خدمة المؤذن (الأذان):** مفعّلة افتراضياً ومجدولة حسب موقع المستخدم/المدينة المختارة (تُعاد الجدولة عند تغيير الموقع أو العودة للتطبيق)، مع عرض الموقع الحالي في شاشة التذكيرات.
- **خدمة الصلاة على النبي ﷺ:** مفعّلة افتراضياً بتذكير متكرر «اللهم صل وسلم على نبينا محمد ﷺ» مع بطاقة تحكم مستقلة (تشغيل/إيقاف، التكرار، الصوت، معاينة، تجربة).
- **أصوات أكثر للاثنين (كلها أوفلاين):** 8 أصوات أذان و5 أصوات للصلاة على النبي ﷺ، مضافة إلى `assets/audio/adhan/` و`android/app/src/main/res/raw/` و`ios/Runner/` مع `project.pbxproj`.
- **إصلاح صوت إشعارات APK:** `android/app/src/main/res/raw/keep.xml` يحمي الأصوات الـ23 من تقليص موارد Android (كانت تُحذف من APK الإصدار)، وتم التحقق من وجودها داخل APK النهائي عبر `aapt2`.
- **صوت فعلي على كل المنصات:** إشعارات أصلية بصوت مختار على Android/iOS/macOS، وتشغيل الصوت محلياً مع التنبيه داخل التطبيق على Web/سطح المكتب.
- **أوفلاين كامل:** كل الصور والأصوات المضمّنة محلية (لا `Image.network` ولا وسائط من الإنترنت)، والراديو يفتح على قسم «أوفلاين» افتراضياً.
- **تحديث الإصدار لكل المنصات:** Android `versionName 2.4.0 / versionCode 16`، iOS `MARKETING_VERSION 2.4.0 / build 16`، macOS `2.4.0 / 16`، Windows `2.4.0`، Linux `APPLICATION_VERSION 2.4.0`، Web `2.4.0 / 16`.
