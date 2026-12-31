# CHANGES — Siraaj App

## 2026-12-31 — تحديث 2.6.0+18 (تبديل اللغة العربية/الإنجليزية داخل التطبيق + توثيق إنجليزي/عربي بالصور)

### 1) دعم اللغتين داخل التطبيق مع زر تبديل دائم
- `lib/core/l10n/app_l10n.dart`: helper خفيف (بدون ARB) يوفّر `context.l10n` و`context.tr` مع خرائط ترجمة لعناوين الشاشات وقوائم الألوان والخطوط والحواف وأنماط الحقول والخلفية.
- `lib/core/providers/settings_provider.dart`: `LocaleNotifier` يحفظ الاختيار في `siraaj_locale_v1` (الافتراضي `ar`)، ويوفّر `toggle()` و`setLocale()` و`ready`.
- `lib/features/home/home_screen.dart`: زر تبديل (`ValueKey('language_toggle')`) في شريط الرئيسية يعرض `EN` عند العربية و`ع` عند الإنجليزية، وبطاقة لغة داخل قائمة الإعدادات (`ValueKey('language_toggle_sheet')`)، وترجمة كاملة لعناصر الرئيسية (بانر الصلاة، التاريخ الميلادي والهجري، الصلاة التالية، الاختصارات، شبكة الأقسام، القائمة، التذييل).
- `lib/core/ui/appearance_models.dart`: `titleEn` و`titleForLocale(bool)` لكل الأقسام الـ21 + تسميات إنجليزية اختيارية لأنماط الثيم والحقول والخلفية وإطارات الأيقونات.
- `lib/core/responsive/responsive.dart`: ترجمة مركزية لعناوين الشاشات في `ResponsiveAppBarTitle`.
- `lib/core/providers/prayer_providers.dart`: أسماء الصلوات والتواريخ الميلادية والهجرية بالإنجليزية (`nextPrayerNameFor`, `gregorianDateLabelFor`, `hijriDateLabelFor`).
- ترجمة واجهات: المظهر بالكامل (`appearance_screen.dart` + `appearance_widgets.dart` بما فيها المعاينة الحية ومنتقي الألوان)، القرآن، الأذكار، الأحاديث، أسماء الله الحسنى، الفيديوهات، أوقات الصلاة، القبلة، أحب الأعمال، والسنة. تبقى النصوص الدينية بالعربية الأصلية.

### 2) التوثيق
- `README.md` إنجليزي كامل و`README.ar.md` عربي كامل بزرّي تبديل لغة، يغطيان القواعد والأدوات والتقنيات والتثبيت وAgile/Waterfall وحالات الاستخدام والمخططات.
- `docs/screenshots/`: 14 صورة حقيقية من التطبيق (الرئيسية، الأقسام، أحب الأعمال، السنة، القرآن، الصلاة، القبلة، الأذكار، الأحاديث، التذكيرات، المساعد، المظهر، لوحة التحكم، الزكاة).

### تحديث الإصدار والاختبارات
- الإصدار: **2.6.0+18** على جميع المنصات (`pubspec.yaml`، Android، iOS، macOS، Windows، Linux، Web، `web/version.json`، تذييل الرئيسية).
- `flutter analyze`: 0 errors / 0 warnings؛ `flutter test`: **41/41** ناجحة (اختبارات جديدة لتبديل اللغة وحفظها واستعادتها وترجمة الأقسام والعناوين واتجاه RTL/LTR).
- إعادة بناء `flutter build web --release --no-web-resources-cdn` و`flutter build apk --release` (versionCode 18 / versionName 2.6.0).
- المخرجات:
  - `releases/Siraaj-2.6.0+18-android-release.apk` — SHA-256: `77a126b7a9a72909c8ac39bc8adab298f67913efbd4e20430615c7795561ad34` (115,338,361 بايت).
  - `releases/Siraaj-2.6.0+18-web.zip` — SHA-256: `8b2f78b22950e6fcdb694829e2211587c01460f73fe7db622f0861fca4b41592` (58,339,245 بايت).
  - `releases/Siraaj-2.6.0+18-source.zip` — SHA-256: `9c4ece1e87b4f1ae8ff0706e1c67092b8216b3ab38574f70ceac2684b123e99d` (70,203,136 بايت).
  - `/home/islam/Desktop/Siraaj-2.6.0+18-android-release.apk`.
  - حُذفت نسخ `2.5.0+17` القديمة من `releases/` ومن سطح المكتب.
  - **GitHub Release:** <https://github.com/Islam412/Siraaj-App/releases/tag/v2.6.0%2B18>.

## 2026-12-31 — تحديث 2.5.0+17 (خلفية بانر الصلاة + رفع أيقونات مخصصة للمشرف واختيار أيقونات ثابتة للمستخدم + أقسام «أحب الأعمال» و«تعالوا نعيش على السنة»)

### 1) خلفية صورة لبانر الصلاة في الرئيسية
- `lib/features/home/home_screen.dart`: صورة `assets/images/app_banner.png` المضمّنة تظهر الآن بوضوح خلف بطاقة الصلاة مع طبقة تظليل داكنة شفافة تحافظ على وضوح النصوص والألوان في الوضعين الفاتح والداكن، دون أي مصدر إنترنت.

### 2) أيقونات الأقسام: رفع مخصص من جهاز المشرف + اختيار ثابت لكل مستخدم
- **مشترك:** `lib/core/ui/app_icon_image.dart` يعرض الأيقونات المضمّنة أو الصور المرفوعة (base64 data URI) مع حد أقصى للحجم `360000` حرف بعد تصغيرها إلى 256px وضغطها.
- **المشرف:** `lib/core/ui/icon_picker_dialog.dart` + لوحة التحكم: زر «رفع أيقونة مخصصة من الجهاز» باستخدام `image_picker` (صورة محلية فقط، بلا إنترنت)، تُحفظ في `GlobalUiConfig.iconOverrides` وتُزامن لكل الأجهزة. السيرفر `tools/sync_server.py` يتحقق من صيغة data URI/base64 وحجمها ويقبل الأيقونات المضمّنة المعروفة.
- **المستخدم العادي:** `UserUiPrefs.iconOverrides` في `lib/core/ui/appearance_models.dart` + شاشة المظهر: زر اختيار أيقونة لكل قسم من **20 أيقونة مضمّنة ثابتة** (`kAppIconOptions`) أو استعادة الافتراضية. الأولوية في الرئيسية: اختيار المستخدم ثم اختيار المشرف ثم الافتراضي. تفضيلات الأيقونات تُزامن ضمن `userPrefs`، والسيرفر يرفض أي أيقونة خارج المجموعة الثابتة (بما فيها data URI).
- **أيقونات جديدة:** `assets/icons/best_deeds.png` و`assets/icons/sunnah.png` (512×512) لقسمي «أحب الأعمال» و«تعالوا نعيش على السنة»، وأُضيفت لخيارات الأيقونات الثابتة.
- **أذونات iOS:** إضافة `NSPhotoLibraryUsageDescription` في `ios/Runner/Info.plist` لاختيار صورة الأيقونة من المعرض.

### 3) قسم «أحب الأعمال إلى الله / أفضل الأعمال» (أوفلاين)
- `lib/features/best_deeds/` + المسار `/best-deeds` في `lib/core/router/app_router.dart`: مواسم قابلة للاختيار (أحب الأعمال عموماً، رمضان، العشر الأوائل من ذي الحجة، يوم عرفة، العشر الأواخر من رمضان) مع كشف تلقائي للموسم الحالي من التاريخ الهجري (`hijri`)، لكل موسم أعمال عملية مذكورة بأدلتها من القرآن والسنة الصحيحة.

### 4) قسم «تعالوا نعيش على سنة النبي ﷺ» (أوفلاين)
- `lib/features/sunnah/` + المسار `/sunnah`: 7 تصنيفات (الاستيقاظ والنوم، الوضوء والصلاة، الطعام والشراب، البيت والأهل، الأذكار اليومية، الأخلاق والمعاملات) تضم **50 سنة عملية** مع شرح مختصر ودليل، وقائمة ورد يومي قابلة للتأشير تُحفظ محلياً في SharedPreferences وتتجدد كل يوم مع شريط تقدم.

### تحديث الإصدار والاختبارات
- الإصدار: **2.5.0+17** على جميع المنصات (`pubspec.yaml`، Android، iOS، macOS، Windows، Linux، Web، `web/version.json`، تذييل الرئيسية).
- `flutter analyze`: 0 errors / 0 warnings؛ `flutter test`: **38/38** ناجحة (اختبارات جديدة للأيقونات الثابتة والمرفوعة، أولوية أيقونة المستخدم، مزامنة تفضيلات الأيقونة، واكتمال محتوى القسمين الجديدين).
- إعادة بناء `flutter build web --release --no-web-resources-cdn` و`flutter build apk --release` (versionCode 17 / versionName 2.5.0).
- المخرجات:
  - `releases/Siraaj-2.5.0+17-android-release.apk` — SHA-256: `9978706a4568779edb708f828f003c6c8f775d91283d3d626c371b24561c6076` (115,043,289 بايت).
  - `releases/Siraaj-2.5.0+17-web.zip` — SHA-256: `dc24c2f2ca63a164262f0675059580362c7f00abb125c2865b87cab792613216` (58,330,218 بايت).
  - `releases/Siraaj-2.5.0+17-source.zip` — SHA-256: `aa232fdce8726f2b28baddf37bea64c9609302cf63bfb585a12f40cd55d6325c` (67,644,838 بايت).
  - `/home/islam/Desktop/Siraaj-2.5.0+17-android-release.apk`.
  - حُذفت نسخ `2.4.0+16` القديمة من `releases/` ومن سطح المكتب.
  - **GitHub Release:** <https://github.com/Islam412/Siraaj-App/releases/tag/v2.5.0%2B17>.

## 2026-12-29 — تحديث 2.4.0+16 (خدمة المؤذن والأذان حسب الموقع + خدمة الصلاة على النبي ﷺ بأصوات متعددة + تشغيل الصوت فعلياً على كل المنصات)

### 1) خدمة المؤذن (الأذان) تعمل فعلياً حسب موقع المستخدم
- **تفعيل افتراضي مع مهاجرة:** `lib/features/reminders/providers/reminders_provider.dart`: خدمة الأذان مفعّلة افتراضياً، ومهاجرة `siraaj_reminders_services_v2` تُفعّل خدمتي الأذان والصلاة على النبي مرة واحدة بعد التحديث، مع طلب أذونات الإشعارات والمنبهات الدقيقة عند الحاجة.
- **جدولة حسب الموقع/المدينة المختارة:** `lib/core/notifications/notification_service.dart`: يُعاد بناء جدول الأذان لأيام قادمة من `PrayerTimeService` حسب خط العرض/الطول والطريقة المختارة في `prayerProvider`، لكل صلاة مفعّلة (الفجر/الظهر/العصر/المغرب/العشاء)، مع إعادة الجدولة تلقائياً عند تغيير الموقع أو المواقيت أو عند العودة للتطبيق.
- **عرض الموقع في الواجهة:** بطاقة «خدمة المؤذن (الأذان)» في `lib/features/reminders/screens/reminders_screen.dart` تعرض موقع الأذان الحالي (المدينة/الدولة أو GPS) وتوضح أن الاختيار يعتمد على مواقيت موقعك.

### 2) خدمة الصلاة على النبي ﷺ بتذكير واضح وصوت مستقل
- **بطاقة مستقلة:** تشغيل/إيقاف، التكرار (حتى 12 ساعة)، اختيار الصوت، معاينة، وتجربة التنبيه. النص: «اللهم صل وسلم على نبينا محمد ﷺ» وعنوان التنبيه «الصلاة على النبي ﷺ».
- **تذكير متكرر حقيقي:** جدولة إشعارات أصلية لكل تكرار (حتى 60 إشعاراً قادماً على iOS/macOS و400 على Android) بصوت الصلاة على النبي المختار، ومحرك المؤقت داخل التطبيق على Web/سطح المكتب.
- **أصوات متعددة للاثنين (كلها أوفلاين):**
  - **8 أصوات أذان:** `adhan` (الكامل عقيق)، `adhan_short` (مختصر)، `adhan_calm` (هادئ)، `adhan_clear` (واضح)، `adhan_fajr` (الفجر بخشوع)، `adhan_warm` (دافئ)، `adhan_echo` (بصدى المسجد)، `adhan_soft` (هادئ للنوم).
  - **5 أصوات للصلاة على النبي ﷺ:** `salawat_voice` (الأصلي)، `salawat_soft` (ناعم)، `salawat_warm` (دافئ)، `salawat_echo` (بصدى)، `salawat_slow` (ترتيل هادئ).
  - المشتقات الجديدة مولّدة محلياً من الأصول المضمّنة CC0 بـ `ffmpeg`، وموجودة في `assets/audio/adhan/` و`android/app/src/main/res/raw/` و`ios/Runner/` مع تسجيلها في `ios/Runner.xcodeproj/project.pbxproj`.
- **فصل قوائم الأصوات:** `ReminderSound.adhanSounds` (8) و`ReminderSound.salawatSounds` (5) منفصلتان تماماً في `lib/features/reminders/models/reminder_models.dart`.
- **إصلاح جذري لاختفاء أصوات الإشعارات من APK الإصدار:** تقليص موارد Android (resource shrinking) كان يحذف ملفات `res/raw/*.mp3|wav` لأن التطبيق يشير إليها بالاسم وقت التشغيل، فلا يجدها `RawResourceAndroidNotificationSound`. أُضيف `android/app/src/main/res/raw/keep.xml` لحماية كل الأصوات الـ23 (8 أذان + 5 صلاة على النبي + 4 نغمات + 6 نقرات)، واختبار `test/features_test.dart` يتحقق من وجود الحماية لكل صوت. (تم التحقق من وجود الملفات داخل APK النهائي.)

### 3) تشغيل الصوت فعلياً على كل المنصات
- `NotificationService.playInAppSound`: تشغيل الصوت المختار محلياً عبر `audioplayers` على Web/سطح المكتب عند حلول وقت الأذان أو التذكير، مع تنبيه داخل التطبيق.
- Android/iOS/macOS: قنوات إشعارات منفصلة لكل صوت (`RawResourceAndroidNotificationSound` على Android واسم الملف الصوتي على iOS/macOS) لضمان خروج الصوت المختار وليس نغمة النظام.
- تدقيق الأوفلاين: كل الصور والأصوات والخطوط محلية (لا `Image.network` ولا مصادر من الإنترنت)، والراديو يفتح على قسم «أوفلاين» افتراضياً، وتتم إضافة الأصول الصوتية الجديدة تلقائياً لنسخة الويب المحلية.

### 4) تحديث الإصدار لكل المنصات
- Android `versionName 2.4.0 / versionCode 16`، iOS `MARKETING_VERSION 2.4.0 / build 16`، macOS `2.4.0 / 16`، Windows `2.4.0`، Linux `APPLICATION_VERSION 2.4.0`، Web `2.4.0 / 16`، و`web/version.json` محدث.

### الاختبارات
- تحديث `test/features_test.dart`: التحقق من 8 أصوات أذان و5 أصوات صلاة على النبي وفصلهما، ومن وجود كل ملفات الأصوات المضمّنة في `assets/` و`android/app/src/main/res/raw/` و`ios/Runner/`.
- `flutter analyze`: 0 errors / 0 warnings؛ `flutter test`: **36/36** ناجحة.
- `flutter build web --release --no-web-resources-cdn` (`version.json` = 2.4.0 / 16) و`flutter build apk --release`.
- المخرجات:
  - `releases/Siraaj-2.4.0+16-android-release.apk` — SHA-256: `46d50297f806b3a5a1086f6a7c744621ff424f7c0591a200fd8e3f9b6e001c8b` (الحجم: 114,387,638 بايت).
  - `releases/Siraaj-2.4.0+16-web.zip` — SHA-256: `f8b2eb6fcb1fcfecf949c5f90c87b4720bc2ab55e589eec5252ea8820067765f`.
  - `releases/Siraaj-2.4.0+16-source.zip` — SHA-256: `f98ebae1dd8805d1a5dd5e76d285dafd1dda6b77313035a7c7cde660b61cc468`.
  - `/home/islam/Desktop/Siraaj-2.4.0+16-android-release.apk`.
  - حُذفت نسخ `2.3.0+15` القديمة من `releases/` ومن سطح المكتب.
  - **GitHub Release:** <https://github.com/Islam412/Siraaj-App/releases/tag/v2.4.0%2B16> — تُرفع المرفقات الثلاثة تباعاً مع التحقق من تطابق الأحجام وبصمات SHA-256.

## 2026-12-29 — تحديث 2.3.0+15 (تحكم كامل بالمظهر مع معاينة حية + تحرير المحتوى بالصلاحيات + مزامنة تفضيلات الحساب + إصلاح توقف التلاوة + أوفلاين كامل)

### 1) تخصيص المظهر الكامل مع معاينة حية (مستخدم + مشرف)
- `lib/core/ui/appearance_models.dart`: إضافة ألوان مخصصة كاملة (`primaryColor`, `accentColor`, `backgroundColor`, `surfaceColor`, `fieldColor`, `textColor`)، خط العناوين (`headingFontFamily`)، أسلوب الحقول (`inputStyle`: filled/outlined/underline)، ونمط الخلفية (`backgroundStyle`: solid/gradient) إلى `GlobalUiConfig` و`UserUiPrefs` و`EffectiveAppearance`، مع قراءة/كتابة آمنة للألوان (hex أو int) وتجاهل القيم غير الصالحة.
- `lib/features/settings/widgets/appearance_widgets.dart`: جديد — منتقي ألوان كامل (`SiraajColorPickerDialog` لون مخصص/لوحة جاهزة)، بطاقات تحكم الألوان والخطوط والحقول والخلفية (`AppearanceExtraControls`)، ومعاينة حية فورية (`LiveAppearancePreview`) تُظهر الثيم والألوان والخطوط والحقول قبل الحفظ.
- `lib/features/settings/screens/appearance_screen.dart` و`lib/features/admin/screens/admin_dashboard_screen.dart`: ربط المعاينة الحية وكل عناصر التحكم لكل مستخدم وفي تبويب «الواجهة والأيقونات» للمشرف (صلاحية `manage_ui`)، مع بقاء تخصيص كل حساب مستقلاً عن الآخرين.
- `lib/core/theme/app_palette.dart` + `app_theme.dart` + `app_text.dart` + `lib/main.dart`: تطبيق الألوان المخصصة على اللوحة، خلفية متدرجة على مستوى التطبيق (`backgroundStyle: gradient`)، أسلوب الحقول الثلاثة، خط العناوين، وتتبّع لون النص المناسب لألوان التمييز الفاتحة (`AppColors.onPrimary`).
- تحسين تباين الوضع الفاتح في 37 ملف واجهة (استبدال ثوابت `Colors.white` النصية/الخلفية بألوان `AppColors` الديناميكية) وضبط `foregroundColor` للأشرطة إلى `AppColors.onPrimary`.

### 2) تحرير المحتوى والصورة بالصلاحيات
- `lib/core/content/content_providers.dart`: فرض صلاحية `manage_content` على كل إضافة/تعديل/حذف/استبدال للمحتوى عبر `ContentNotifier(canManage: ...)` وربطه بمزوّد الصلاحيات للجلسة الحالية، مع استثناء تحديثات المزامنة الواردة من الخادم (`applyRemoteContent`) حتى لا تُرفض بيانات الخادم.

### 3) مزامنة تفضيلات المظهر لكل حساب وجهاز
- `tools/sync_server.py`: إضافة مجموعة `userPrefs` مع تطهير الحقول والألوان، السماح لكل حساب بتعديل تفضيلاته فقط (`forbidden: cannot modify another account's prefs`)، وإرجاع تفضيلات الحساب الحالي فقط في `/api/state`، وحفظها ضمن نسخة bootstrap.
- `lib/core/sync/sync_providers.dart` + `lib/core/ui/appearance_providers.dart`: `UserUiNotifier` يرسل تفضيلات الحساب إلى طابور المزامنة عند كل تغيير، ويطبّق تفضيلات الخادم عند السحب (`applyRemote`)، مع دعم المزامنة بين الحسابات على نفس الجهاز (مفتاح منفصل لكل `userId`).

### 4) إصلاح توقف تلاوة الآيات قبل انتهائها
- إعادة تنزيل وتشفير جميع ملفات `assets/audio/reciters/*.mp3` الـ703 من مصادر everyayah لكل قارئ (كانت نسخ كثيرة مبتورة/صامتة في الإصدار السابق)، والتحقق من سلامة المدد (إجمالي ~17.6MB، 32kbps أحادي 22050Hz).
- `lib/features/quran_reader/screens/quran_reader_screen.dart`: ضبط `ReleaseMode.stop` وإيقاف المشغّل قبل تحميل سورة جديدة لمنع تداخل التشغيل/التوقف المبكر.

### 5) أوفلاين كامل للمساعد والويب
- `lib/features/assistant/services/islamic_ai_service.dart`: إضافة خيار «وضع العمل دون إنترنت» محفوظ محلياً (`assistant_offline_only`) للإجابة الفورية من المعرفة المحلية، وتراجع تلقائي سريع إلى المساعدة المحلية عند أي خطأ شبكة مع تهدئة مؤقتة للمزوّدات البعيدة وتقصير المهل الزمنية.
- `lib/features/assistant/screens/assistant_screen.dart`: مفتاح تشغيل الوضع المحلي في إعدادات المساعد.
- `run.sh`: بناء الويب بـ `--no-web-resources-cdn` لتضمين CanvasKit وكل موارد الويب محلياً دون CDN.
- تدقيق موارد الشبكة: كل المحتوى الأساسي (القرآن، التفسير، الخطوط، الأيقونات، الأصوات، التلاوات) محلي، والمزامنة والمساعد البعيد اختياريان ويعملان بأمان عند غياب الإنترنت.

### الاختبارات
- اختبارات جديدة: تسلسل ألوان/خطوط/حقول/خلفية المظهر ودمجها مع مظهر المشرف، مزامنة تفضيلات الحساب عبر طابور المزامنة وتطبيقها من الخادم دون إعادة إرسال، رفض تحرير المحتوى بدون `manage_content` وقبوله بالصلاحية.
- اختبار تكامل خادم المزامنة: sanitize لـ `uiConfig`/`userPrefs`، منع تعديل تفضيلات حساب آخر، منع `uiConfig` بدون `manage_ui`، وعدم إرجاع `userPrefs` للزوار.
- `flutter analyze`: 0 errors / 0 warnings؛ `flutter test`: **36/36** ناجحة.
- `flutter build web --release --no-web-resources-cdn` (`version.json` = 2.3.0 / 15) و`flutter build apk --release` (103,451,398 بايت).
- المخرجات:
  - `releases/Siraaj-2.3.0+15-android-release.apk` — SHA-256: `c8bfe582536dc9025ac9f7b2a63369cb173d168f54055236444b57199424f9ef`.
  - `releases/Siraaj-2.3.0+15-web.zip` — SHA-256: `4aa0463ec21cda9429c387dd853d3eb847882ebed8fc2c2514043fcf5a029d0a`.
  - `releases/Siraaj-2.3.0+15-source.zip` — SHA-256: `16bb96a73311fb5c30f56446a0f8f4dac4f1006bf5434949c36f3459afe3ae74`.
  - `/home/islam/Desktop/Siraaj-2.3.0+15-android-release.apk`.
  - حُذفت نسخ `2.2.1+14` القديمة من `releases/` ومن سطح المكتب.
  - **GitHub Release:** <https://github.com/Islam412/Siraaj-App/releases/tag/v2.3.0%2B15> — تم رفع الملفات الثلاثة كمرفقات والتأكد من تطابق أحجامها وبصمات SHA-256.

## 2026-12-28 — تحديث 2.2.1+14 (تلاوات مستقلة لكل قارئ + قبلة حية + إصلاح تباين الوضع الفاتح)

### 1) تلاوات القرآن: كل قارئ له صوته الخاص (لا مزيد من الصوت الواحد للجميع)
- إضافة `lib/features/quran/data/reciter_audio.dart`: تحديد 19 قارئاً، السور القصيرة المضمّنة (1، 103، 108، 109، 110، 112، 113، 114)، مسار كل آية `<reciterId>_<SSS><AAA>.mp3`، وقائمة مسارات الآيات للسورة، ودعم قوالب `audioUrl` من لوحة التحكم (`{surah}`, `{ayah}`, `{surahPlain}`, `{ayahPlain}` أو رابط مجلد).
- تنزيل وضغط 703 ملفات MP3 (19 قارئاً × 37 آية، 32kbps أحادي 22050Hz) في `assets/audio/reciters/` (~15MB) من تسجيلات everyayah المختلفة لكل قارئ، وإضافتها إلى `pubspec.yaml` (ترقية `ar.minshawi` من مجلد `Minshawy_Murattal_128kbps` عند نقص بعض الآيات في المصدر القديم).
- إعادة بناء `lib/features/quran_recitation/screens/recitation_screen.dart`: قائمة السور الـ114 كاملة من `OfflineQuranService.surahList()`، اختيار القارئ، تشغيل تسلسلي لآيات السورة من ملفات القارئ المختار فقط، إيقاف/متابعة، إعادة، تكرار السورة، الآية السابقة/التالية، وتشغيل صوتي لأي سورة عبر `audioUrl` من لوحة التحكم عند عدم توفر ملفات محلية.
- تحديث `lib/features/quran_reader/screens/quran_reader_screen.dart`: تشغيل الآية من ملفات القارئ المختار (وليس العفاسي للجميع)، وقراءة قائمة القراء من `contentProvider` مع الاحتفاظ بقائمة `RecitersData` كاحتياط.
- إصلاح `ReciterAudio.safeId` للحفاظ على النقطة في معرفات القراء (`ar.alafasy`) وإصلاح `ayahAssetPaths` عند `fromAyah > ayahCount`.
- إضافة `test/reciter_audio_test.dart`: التحقق من 19 قارئاً × 8 سور، اختلاف محتوى الملفات بين القراء، صحة المسارات والقوالب، ووجود 703 ملفات على القرص فعلاً.

### 2) القبلة: العقرب يتحرك مع اتجاه القبلة
- `lib/features/qibla/screens/qibla_screen.dart`: ربط بوصلة الجهاز (`flutter_compass` + احتياطي مغناطيسي) وبث اتجاه الويب `deviceorientation` (conditional imports في `lib/features/qibla/services/heading_stream*.dart`)، مع **سحب البوصلة** أو **Slider 0–359°** لتدويرها يدوياً على الكمبيوتر/المتصفح وزر «تلقائي» للعودة للحساس.
- رسم عقرب سهمي واضح من المركز إلى علامة الكعبة الذهبية، ويتحول للأخضر مع نص «أنت تواجه القبلة الآن» عند المحاذاة (فرق ≤ 5°)، مع تدوير انسيابي بأقصر مسار زاوي.
- إضافة دوال زوايا قابلة للاختبار في `QiblaService`: `normalizeDegrees`, `angleDifference`, `relativeQiblaAngle`, `isFacingQibla` واستخدامها في الشاشة والرسام، مع اختبارات عبور 0/360 في `test/qibla_prayer_test.dart`.

### 3) إصلاح النصوص غير المرئية في الوضع الفاتح (الافتراضي)
- استبدال الألوان البيضاء الثابتة (`Colors.white`/`white70`/`white54`) التي كانت تظهر على خلفيات فاتحة بألوان متكيفة `AppColors.text/muted/surface/surfaceAlt/border` في: فضائل السور، التفسير، المسبحة، الراديو، أسماء الله الحسنى، الزكاة، التقويم، القصص وتفاصيل القصة، الأدعية، المحاسبة، الحفظ، التسميع الذكي، تتبع الورد (بما فيه تدرج البطاقات غير المحددة)، التجويد، الفيديوهات، البودكاست، الاستماع للقرآن، قارئ القرآن، القبلة، وشاشة القرآن.
- الحفاظ على الأبيض فقط على الخلفيات الداكنة/الملونة (الـ AppBar، التدرجات، الشارات، الحوارات الداكنة).

### الاختبارات والبناء
- `flutter analyze`: 0 errors / 0 warnings (~455 info/deprecation قديمة).
- `flutter test`: **33/33** اختباراً ناجحاً.
- `flutter build web --release` (`version.json` = 2.2.1 / 14) و`flutter build apk --release` (حوالي 97MB).
- المخرجات:
  - `releases/Siraaj-2.2.1+14-android-release.apk` — SHA-256: `e03f24bdba76213e4644234449160bdf13af4fa35e4e740458d09c676e18bb07`.
  - `releases/Siraaj-2.2.1+14-web.zip` — SHA-256: `e13316397f909f7b372c73f079edaeba11498d1ad9c9fd3481c572fa1ca77d87`.
  - `releases/Siraaj-2.2.1+14-source.zip` — SHA-256: `510f3007622c365b54ef3991da8fcda9f5f04b379328571d9bb77a4c853b1260`.
  - `/home/islam/Desktop/Siraaj-2.2.1+14-android-release.apk`.
  - حُذفت نسخ `2.2.0+13` القديمة من `releases/` ومن سطح المكتب.
  - **GitHub Release:** <https://github.com/Islam412/Siraaj-App/releases/tag/v2.2.1%2B14> — تم رفع الملفات الثلاثة كمرفقات والتأكد من تطابق أحجامها وبصمات SHA-256 مع الملفات المحلية.

## 2026-12-28 — تحديث 2.2.0+13 (تخصيص واجهة كامل + كل المحتوى من لوحة التحكم + أصوات الأذان والعدّ)

### نظام مظهر ديناميكي كامل (ألوان/شكل/أسلوب/خطوط)
- `lib/core/theme/app_palette.dart`: 10 لوحات ألوان كاملة (`kColorPaletteOptions`)، 12 لون تمييز، 4 أنماط حواف (`rounded/soft/sharp/pill`)، 4 خطوط (`Amiri`, `NotoNaskhArabic`, `NotoSansArabic`, `DroidKufi`)، `SiraajPalette` كـ `ThemeExtension`، ورموز `AppColors` ديناميكية مع `AppColors.apply(palette)`.
- `lib/core/theme/app_text.dart`: خط ديناميكي موحّد `AppText` و`AppText.amiri(...)`/`AppText.theme(...)`.
- `lib/core/theme/app_theme.dart`: `AppTheme.build(palette:, radius:, reducedMotion:)` يبني الثيم الفاتح/الداكن حسب اللوحة والحواف وتقليل الحركة.
- ترحيل شامل لكل `Color(0xFF...)` و`GoogleFonts.amiri` في `lib/` إلى `AppColors`/`AppText`، وإزالة حزمة `google_fonts` و`GoogleFonts.config.allowRuntimeFetching` نهائياً (كل الخطوط محلية).
- إضافة الخطوط: `NotoNaskhArabic-Regular.ttf`, `NotoSansArabic-Regular.ttf`, `DroidKufi-Regular.ttf`, `DroidKufi-Bold.ttf` إلى `assets/fonts/` و`pubspec.yaml`.

### تخصيص مستخدم + إعدادات مظهر عامة للمشرف (تُزامن لكل الأجهزة)
- `appearance_models.dart`: توسيع `GlobalUiConfig` بحقول `themeMode`, `paletteIndex`, `accentIndex`, `fontFamily`, `fontScale`, `cornerStyle`, `reducedMotion`, `iconFrameIndex`, `forceAppearance` + `hasAppearanceOverride`؛ توسيع `UserUiPrefs` بنفس الحقول + `followGlobalAppearance`؛ إضافة `EffectiveAppearance.resolve(user, global)` لدمج تفضيل المستخدم مع إعداد المشرف.
- `appearance_providers.dart`: `effectiveAppearanceProvider`، محدّثو المظهر للمستخدم، وتعديلات المستخدم اليدوية تُوقف متابعة المظهر العام.
- `main.dart`: يحسب `EffectiveAppearance` ويطبّق اللوحة/الخط/الحواف/تقليل الحركة/`textScaler` على كل التطبيق.
- شاشة `/appearance`: اختيار نمط الثيم، لوحة الألوان، لون التمييز، الخط، حجم الخط، شكل الحواف، إطار الأيقونة، تقليل الحركة، متابعة مظهر المشرف، ترتيب/إخفاء الأقسام.
- لوحة التحكم: بطاقة «المظهر العام» كاملة ضمن تبويب الواجهة والأيقونات (صلاحية `manage_ui`) مع خيار إلزام الجميع (`forceAppearance`)، و`tools/sync_server.py` يتحقق من صحة كل حقول المظهر في `sanitize_ui_config`.

### لوحة التحكم تدير كل محتوى التطبيق (23 قسماً) + شاشات ديناميكية
- إضافة دوال بذر `defaultMaps()` لمصادر البيانات: `hadithDefaultCategoryMaps`, `hadithDefaultLibraryMaps`, `azkarDefaultCategoryMaps`, `azkarDefaultLibraryMaps`, `duaDefaultMaps`, `asmaAllahDefaultMaps`, `muhasabaDefaultMaps`, `zakatDefaultMaps`, `citiesDefaultMaps`, `recitersDefaultMaps`, `qiraatDefaultMaps`, `tafsirDefaultMaps`, `quranTrackerDefaultPlanMaps`.
- توسيع `ContentState`/`ContentNotifier` بـ 13 مجموعة جديدة: `hadithCategories`, `hadithLibrary`, `azkarCategories`, `azkarLibrary`, `duas`, `asmaAllah`, `muhasaba`, `zakat`, `cities`, `reciters`, `qiraat`, `tafsirBooks`, `khatamPlans` مع تحميل/بذر/حفظ محلي، `saveItem`/`deleteItem`، ولقطات `replace` للمزامنة.
- `tools/sync_server.py` و`sync_providers.dart`: إضافة المجموعات الجديدة إلى `LIBRARY_COLLECTIONS` والبذر التلقائي للسيرفرات القديمة عند أول مزامنة لحساب يملك `manage_content`.
- تحديث الشاشات لتقرأ من `contentProvider` مع الاحتفاظ بالبيانات المضمّنة كاحتياط: `hadith_screen` (تصنيفات/مكتبة + المضافة)، `azkar_screen`، `dua_screen`، `asma_allah_screen`، `muhasaba_screen`، `zakat_screen` (مع نافذة تفاصيل الفروق)، `prayer_screen`/`qibla_screen` (المدن)، `quran_tracker_screen` (خطط الختمة)، `recitation_screen` (القراء)، `tafsir_screen` (كتب التفسير).
- لوحة التحكم: تبويب المحتوى يعرض 23 قسماً مع أزرار إضافة/تعديل/حذف ونماذج حقول لكل مجموعة، وتحديث إحصائيات النظرة العامة لتعتمد على المحتوى الديناميكي.

### أصوات التكرار والعدّ + أصوات الأذان الإضافية
- توليد 6 نقرات WAV متناغمة (`tick_soft`, `tick_wood`, `tick_click`, `tick_bell`, `tick_drop`, `tick_deep`) في `assets/audio/tones/`.
- اشتقاق 3 نسخ أذان من الأذان الأصلي CC0 (`adhan_aaqib.mp3`): `adhan_short.mp3` (مختصر)، `adhan_calm.mp3` (هادئ)، `adhan_clear.mp3` (واضح).
- نسخ كل الملفات الجديدة إلى `android/app/src/main/res/raw/` و`ios/Runner/` وإضافة مراجعها إلى `ios/Runner.xcodeproj/project.pbxproj`.
- `reminder_models.dart`: توسيع `ReminderSound.all` بالأصوات الجديدة + `adhanSounds`/`adhanIds`، وإضافة `CounterSound.all` و`byId`.
- `widgets/counter_sound_picker.dart`: حفظ صوت العدّ (`siraaj_counter_sound_v1`) وتشغيل معاينة/نقرات، وربطه بشاشتي المسبحة (`tasbih_screen`) والأذكار (`azkar_list_widget`) مع زر تغيير الصوت.
- شاشة التذكيرات تستخدم قائمة أصوات الأذان (4 نسخ + الصلاة على النبي).

### الاختبارات والإصدار 2.2.0+13
- اختبارات جديدة: `EffectiveAppearance` والإعداد العام للمظهر، أصوات الأذان الجديدة و`CounterSound`، بذر وCRUD المجموعات الجديدة (مدينة/دعاء/تصنيفات وأحاديث وأذكار...).
- اختبار تكامل فعلي لخادم المزامنة: bootstrap، ظهور المجموعات الجديدة في `/api/state` العام، `replace`/`upsert` للمدن والأدعية و`uiConfig` بصلاحية المشرف، و401 للتوكن غير الصالح.
- `flutter analyze`: 0 errors / 0 warnings (495 info/deprecation قديمة)؛ `flutter test`: 25/25 ناجحة.
- رفع الإصدار إلى `2.2.0+13` في `pubspec.yaml` و`web/version.json` ونص الإصدار في الرئيسية.
- بناء Web (`build/web/version.json` = 2.2.0 / 13) وAndroid APK (~81MB، versionName 2.2.0 / versionCode 13).
- المخرجات وتحديث `releases/` وسطح المكتب وحذف نسخ `2.1.0+12`:
  - `releases/Siraaj-2.2.0+13-android-release.apk` — SHA-256: `b63beaf0f16166c8cb3e4af22870c09042cb7736bb45e71376e09b8a43c7947f`.
  - `releases/Siraaj-2.2.0+13-web.zip` — SHA-256: `e3c0646d2e438b441dd26aa6ee3e566779eb201b8eaa3320361b406641fdf87b`.
  - `releases/Siraaj-2.2.0+13-source.zip` — SHA-256: `058c2adab74b0708962d02969975490781f3aadc4dd323d18d72a538d71e9346`.
  - `/home/islam/Desktop/Siraaj-2.2.0+13-android-release.apk`.

## 2026-12-27 — تحديث 2.1.0+12 (لوحة تحكم شاملة لكل المحتوى + فيديوهات + روابط قابلة للتعديل + مزامنة لكل الأجهزة)

### دخول إلزامي للوحة التحكم في كل مرة
- `DashboardGate` يطلب تسجيل الدخول من جديد في كل مرة تُفتح فيها لوحة التحكم، حتى لو كانت هناك جلسة محفوظة في الذاكرة/التخزين للمزامنة.
- يُسمح بالدخول لحساب المشرف العام أو أي حساب أنشأه المشرف بدور لديه `dashboard.view` أو أي صلاحية إدارة؛ الحسابات بدون صلاحية تُرفض برسالة واضحة وتُسجَّل خروجها.
- تسجيل الدخول المحلي يجلب توكن المزامنة في الخلفية مع إعادة محاولة عند تأخر تهيئة السيرفر (409) دون تعطيل الدخول المحلي أو الأوفلاين، ويُلغى التوكن إذا تغيّرت الجلسة أثناء الطلب.

### لوحة تحكم شاملة لكل بيانات التطبيق
- إضافة مجموعات محتوى جديدة قابلة للتعديل ومزامنة في `ContentNotifier`/`ContentState`: `books`, `lectures`, `podcasts`, `radio`, `stories`, `videos`, `contactLinks`؛ تُبذَر تلقائياً من البيانات المضمّنة عند أول تشغيل أو ترقية، وتُحفظ محلياً لكل مجموعة.
- تبويب «المحتوى» يعرض الآن 10 أقسام مع أزرار إضافة/تعديل/حذف: الإعلانات، الأحاديث، الأذكار، الكتب (روابط القراءة/التحميل/الغلاف)، المحاضرات والبودكاست (صوت/فيديو/رابط خارجي)، الإذاعات (روابط البث والبديل)، القصص (نص/فيديو/صورة مصغرة)، الفيديوهات (رابط الفيديو والتصنيف والمدة)، وروابط التواصل (تعديل/حذف/إضافة روابط جديدة).
- بطاقات «نظرة عامة» تعرض عدادات الكتب والمحاضرات والبودكاست والإذاعات والقصص والفيديوهات وروابط التواصل.
- شاشات التطبيق تقرأ المحتوى من `contentProvider` بدلاً من القوائم الثابتة: المكتبة، المحاضرات، البودكاست، الإذاعة، القصص وتفاصيلها، صفحة التواصل.
- دعم فتح الروابط الخارجية (YouTube/PDF/بث/روابط) عبر `lib/core/utils/link_launcher.dart` مع رسالة واضحة عند عدم توفر الإنترنت.
- إضافة قسم «الفيديوهات» `/videos` (`lib/features/videos/`) إلى الرئيسية وكتالوج `kAppFeatures` وإعدادات التخصيص.
- زر «قراءة الكتاب» و«تحميل» في صفحة الكتاب يفتحان الروابط القابلة للتعديل من لوحة التحكم، وعرض النص الإضافي للقصة إن وُجد.

### مزامنة كل المحتوى لكل الأجهزة (بما فيها الأجهزة غير المسجّلة)
- `tools/sync_server.py`: إضافة مجموعات المكتبة إلى `CONTENT_COLLECTIONS` وتخزينها في `sync_state.json`؛ `/api/state` العام يعرضها بدون توكن (بينما تبقى الكتابة محمية بتوكن وصلاحية `manage_content`).
- دعم عملية `replace` لاستبدال قائمة كاملة (إضافة/تعديل/حذف مضمون)، مع الحفاظ على `None` للمجموعات غير الموجودة في ملفات الحالة القديمة (حتى تُرقّى تلقائياً عند أول مزامنة لحساب يملك `manage_content` دون الكتابة فوق البيانات المحلية).
- `SyncController` يطبّق مجموعات المكتبة القادمة من السيرفر في كل الأجهزة حتى بدون تسجيل دخول، ويُهيّئ المجموعات الناقصة على السيرفرات القديمة تلقائياً؛ `SyncClient.fetchState` بعد انتهاء التوكن يعيد جلب الحالة العامة بدلاً من إيقاف تحديث المحتوى.
- `AuthNotifier` يطبّق مجموعات المكتبة أيضاً فور تسجيل الدخول عبر السيرفر.

### الاختبارات والتحقق
- اختبارات جديدة في `test/auth_content_test.dart` (بذر كل مجموعات المكتبة، إضافة/تعديل/حذف فيديو وكتاب ومحاضرة ورابط تواصل، وتطبيق المحتوى البعيد مع الحفاظ على المحلي عند غياب المجموعة).
- اختبار واجهة `DashboardGate` في `test/widget_test.dart`: يظل يطلب الدخول مع وجود جلسة محفوظة، ورفض الحسابات بدون صلاحية لوحة التحكم.
- اختبار تكامل فعلي لخادم المزامنة: ترقية حالة قديمة بدون مكتبة، `replace` للكتب/الفيديوهات/الروابط، ظهورها في `/api/state` العام، الرفض لغير صاحب `manage_content`، و401 للتوكن غير الصالح.
- `flutter analyze`: 0 errors / 0 warnings (باقي 489 info/deprecation قديمة).
- `flutter test`: 24/24 ناجحة.

### الإصدار 2.1.0+12
- رفع الإصدار في `pubspec.yaml` و`ios/Flutter/Generated.xcconfig` إلى `2.1.0` / `12`، وتحديث نص الإصدار في إعدادات الرئيسية.
- بناء Web (`flutter build web --release` — `version.json` = 2.1.0 / 12) وAndroid APK (`flutter build apk --release` — ~78MB).
- تحديث `releases/`: `Siraaj-2.1.0+12-android-release.apk`، `Siraaj-2.1.0+12-web.zip`، `Siraaj-2.1.0+12-source.zip`، وحذف نسخ `2.0.0+11`، ونسخ APK إلى `/home/islam/Desktop/Siraaj-2.1.0+12-android-release.apk`.
  - SHA-256: APK `dc2b4977a81fe20a089f9972a5c1b1cea7295e0bd2ce3911e347b35ef2890155`، Web `9b15af65aac3f84fa7bd1f6635942b8171227fd5700b2d972c5fc744e6c68331`، Source `7122163246e0817aca8bd7ebae36436a9bfdedacd1ba9dc65affb1fb69bcfdbd`.
- تحديث `AGENTS.md` و`README.md` و`PLATFORMS.md` و`releases/README.md`.

## 2026-12-27 — تحديث 2.0.0+11 (المساعد الصوتي + المزامنة + التذكيرات + التخصيص + حساب super)

### حساب المشرف العام الجديد
- إضافة حساب `super` بالبريد `islam@gmail.com` وكلمة المرور `super` (اسم المستخدم `super`) إلى `lib/core/auth/auth_service.dart` مع هاش SHA-256 + ملح (`siraaj_super_seed_salt_v1`) — لا تُحفظ كلمة المرور نفسها.
- الحساب يُنشأ تلقائياً بأول تشغيل حتى لو وُجد حساب `admin` القديم، ويدخل بالبريد الإلكتروني أو اسم المستخدم.
- دور `admin` يحصل دائماً على كل الصلاحيات (بما فيها الصلاحية الجديدة `manage_ui`) في العميل والخادم، ولا يمكن تعديله/حذفه، مع حماية آخر مشرف نشط.
- `Permissions.manageUi = 'manage_ui'` مع `PermissionInfo` لعرضها في لوحة التحكم.

### المساعد الذكي: أوامر التحكم + الإدخال الصوتي
- `AssistantCommandService` يفهم أوامر عربية/إنجليزية لفتح الأقسام (`افتح التذكيرات`، `open sync`، `اذهب إلى قارئ القرآن`...) والتحكم في الثيم (`فعل/أوقف الوضع الليلي`، `بدل الثيم`) والأذان (`شغل الأذان`، `أوقف تنبيهات الصلاة`) وإضافة تذكيرات (`ذكرني بالصلاة على النبي كل ساعة`، `ذكرني كل ساعتين بسبحان الله`).
- تكامل الأوامر مع شاشة المساعد والإدخال الصوتي (speech) مع تنفيذ مباشر داخل التطبيق.

### التذكيرات والأصوات (أذان + صلاة على النبي + أذكار مخصصة)
- إضافة `lib/features/reminders/` (النماذج `ReminderSound`, `CustomReminder`, `RemindersState` + المزوّد `RemindersNotifier` + شاشة `/reminders`) وربطها من الرئيسية وشاشة الصلاة.
- أذان الصلوات الخمس حسب الموقع/المواقيت + تذكيرات متكررة للصلاة على النبي ﷺ + أذكار مخصصة بفترات (دقيقة/ساعات) مع تخصيص الصوت لكل تذكير.
- أصوات مضمّنة: `assets/audio/adhan/adhan_aaqib.mp3`، `assets/audio/adhan/salawat_muhammad.mp3`، و4 نغمات (`chime_soft/golden/warm/calm`) في `assets/audio/tones/` ومنسوخة في `android/app/src/main/res/raw/` و`ios/Runner/`.
- `lib/core/notifications/notification_service.dart`: تهيئة `flutter_local_notifications 23.2.0` + `timezone` + `flutter_timezone`، جدولة إشعارات أصلية على Android/iOS/macOS (7 أيام للأذان + التذكيرات المتكررة)، ومحرك مؤقت داخل التطبيق على Web/سطح المكتب أثناء فتحه.
- Android: `android/app/build.gradle.kts` (desugaring + multiDex + `compileSdk = 37`)، `AndroidManifest.xml` (أذونات الإشعارات والاهتزاز وإعادة الجدولة + مستقبلات `flutter_local_notifications`)، وأيقونة إشعار `ic_stat_siraaj`.
- iOS: `AppDelegate.swift` يضبط `UNUserNotificationCenter.delegate`، وإضافة الأصوات إلى `ios/Runner` و`project.pbxproj`، وتحديث `Info.plist` لشبكة LAN/ATS وأوصاف الاستخدام.

### المزامنة متعددة الأجهزة حسب الصلاحيات
- خادم `tools/sync_server.py` (Python stdlib فقط): يخدم ملفات `build/web` + API المزامنة على نفس المنفذ: `/api/health`, `/api/state`, `/api/bootstrap`, `/api/login`, `/api/signup`, `/api/ops`، الحالة في `data/sync_state.json` (مستبعد من git).
- `run.sh` يشغّل سيرفر المزامنة بدلاً من `http.server`، مع `--lan` لفتحه على الشبكة المحلية.
- تحقق صلاحيات على السيرفر لكل عملية (`manage_content`, `manage_users`, `manage_roles`, `manage_settings`, `manage_ui`)، إخفاء salt/hash المستخدمين الآخرين عن غير أصحاب `manage_users`، إلغاء التوكنات عند الحذف/الإيقاف/تغيير كلمة المرور، وقبول bootstrap للتهيئة الأولى فقط.
- عميل `lib/core/sync/` (`SyncClient` + `SyncController`): عنوان الخادم (Web تلقائي = origin، أو حفظ يدوي/`SYNC_URL`)، توكن الجلسة، طابور تعديلات محلية coalescing، مزامنة دورية/عند العودة للتطبيق/يدوية، تهيئة الخادم من بيانات الجهاز عند أول اتصال، تطبيق المحتوى والمستخدمين والأدوار والإعدادات و`uiConfig` القادمة من السيرفر مع الحفاظ على الهاشات المحلية.
- شاشة `/sync` («المزامنة والحساب»): حالة الاتصال/الToggle/التعديلات المعلّقة/النسخة/آخر مزامنة/الخطأ، عنوان الخادم، تسجيل دخول/إنشاء حساب/خروج، وشرح العمل بدون إنترنت.
- ربط تسجيل الدخول المحلي في `AuthNotifier` بجلب توكن السيرفر في الخلفية، ودعم تسجيل الدخول/إنشاء الحساب عبر السيرفر للأجهزة الجديدة.

### تخصيص الواجهة لكل مستخدم + تحكم المشرف العام بالأيقونات والظهور
- `lib/core/ui/appearance_models.dart`: كتالوج الأقسام `kAppFeatures` (بما فيها التذكيرات)، خيارات الأيقونات `kAppIconOptions`، ألوان التمييز `kAccentOptions`، إطارات الأيقونات `kIconFrameOptions`، `GlobalUiConfig` (`hiddenRoutes`, `iconOverrides`) و`UserUiPrefs`.
- `lib/core/ui/appearance_providers.dart`: `globalUiConfigProvider` (تعديل يتطلب `manage_ui` + حفظ + دفع `uiConfig` للسيرفر + تطبيق القادم منه) و`userUiPrefsProvider` (مفتاح لكل مستخدم `siraaj_ui_prefs_v1_<userId>` فلا تتأثر تفضيلات مستخدم بآخر).
- الوضع الداكن أصبح لكل مستخدم (`isDarkMode_<userId>`) بدلاً من مفتاح عام واحد.
- شاشة `/appearance` («تخصيص الواجهة»): الوضع الداكن، لون التمييز، حجم الخط، إطار الأيقونات، ترتيب الأقسام، إخفاء/إظهار الأقسام للمستخدم، إعادة الضبط، بطاقة الحساب ورابط المزامنة.
- `lib/features/home/home_screen.dart`: الأقسام أصبحت ديناميكية من الكتالوج + تفضيلات المستخدم + الإعداد العام (ترتيب/إخفاء/استبدال أيقونات/إطارات/ألوان)، الاختصارات السريعة تشمل التذكيرات، وروابط الإعدادات تشمل التخصيص والمزامنة والتذكيرات، والإصدار `2.0.0`.
- `lib/features/admin/screens/admin_dashboard_screen.dart`: تبويب جديد «الواجهة والأيقونات» (محمي بـ `manage_ui`): إخفاء/إظهار كل قسم عاماً، تغيير أيقونته من الخيارات، إعادة الافتراضي، وإعادة ضبط الكل — والتغييرات تُزامن لكل الأجهزة عبر `uiConfig`.
- `lib/main.dart`: يطبّق لون التمييز على الثيم (`_withAccent`)، حجم الخط واللغة والوضع الداكن لكل مستخدم، ويهيّئ الإشعارات والمزامنة ويستأنفها عند العودة للتطبيق.

### إصلاحات وتنظيف
- إزالة عدد كبير من التحذيرات/الحقول/الاستيرادات غير المستخدمة من شاشات: `dua_data`, `dua_screen`, `home_screen`, `qibla_screen`, `memorization_screen`, `smart_memorization_screen`, `quran_reader_screen`, `recitation_screen`, `reminders_screen`, `hadith_screen` (استعادة `muted` بعد تنظيف نطاقها)، `admin_dashboard_screen`, `app_router`, `auth_providers`.
- إصلاح `NotificationService.init` ليتشارك مستقبل تهيئة واحداً بين المستدعين المتزامنين.

### الاختبارات والتحقق
- تحديث `test/auth_content_test.dart` لحسابَي `admin` و`super` (بما فيها الدخول بالبريد/اسم المستخدم والصلاحيات الكاملة).
- إضافة `test/features_test.dart`: نماذج التذكيرات والأصوات، محلل أوامر المساعد، `GlobalUiConfig` و`UserUiPrefs` واستقلال التفضيلات لكل مستخدم، وعميل المزامنة (تطبيع العنوان/مسح الجلسة/coalescing للطابور/401).
- اختبار تكامل فعلي لخادم المزامنة (تهيئة، منع bootstrap مكرر، دخول super/admin، تسجيل مستخدم، رفض صلاحيات، خصوصية الهاشات، تعطيل التسجيل، حماية الأدوار والمشرفين، SPA fallback).
- `flutter analyze`: 0 errors / 0 warnings (باقي 487 info/deprecation قديمة).
- `flutter test`: 20/20 ناجحة.

### الإصدار 2.0.0+11
- رفع الإصدار في `pubspec.yaml` و`ios/Flutter/Generated.xcconfig` إلى `2.0.0` / `11`.
- بناء Android APK (`flutter build apk --release` — 80.5MB) وWeb (`flutter build web --release` — `version.json` = 2.0.0 / 11).
- تحديث `releases/`: `Siraaj-2.0.0+11-android-release.apk`، `Siraaj-2.0.0+11-web.zip`، `Siraaj-2.0.0+11-source.zip`، وحذف كل نسخ `1.9.0+10`، ونسخ APK إلى سطح المكتب `/home/islam/Desktop/Siraaj-2.0.0+11-android-release.apk`.
  - SHA-256: APK `0e485a4025da4553baad9c523c40ff4afb80668be443f9a87b02f7437c8fa22b`، Web `521b4ebccd2d11cc8c31ab8ae6db8010711753a63da88e6f161232c0364c47e5`، Source `4ff9625fd475b4c7a1834828ebcc44a1de516db1a9d85f4000c8f5a51f92cebb`.
- تحديث `AGENTS.md` و`README.md` و`PLATFORMS.md` و`releases/README.md`.
- iOS/macOS يحتاجان macOS + Xcode لبناء النسخ الأصلية؛ Windows/Linux desktop يحتاجان أدوات نظامهما. المزامنة عبر الإنترنت بين شبكات مختلفة تحتاج خادماً متاحاً علناً (الحالي يعمل على اللاب LAN).

## 2026-12-25 — دعم الريسبونسيف الكامل لكل الشاشات + الإصدار 1.9.0+10

### دعم الشاشات الصغيرة والكبيرة (Responsive) لكل الشاشات
- إضافة `lib/core/responsive/responsive.dart` يحتوي أدوات مشتركة: `Responsive` (نقاط التوقف 600/1024، الحشوات، حدود عرض الحوارات والـ Bottom Sheets)، `CenteredContent`، `ResponsiveAppBarTitle` (عنوان شريط علوي بخط واحد مع ellipsis)، و`ResponsiveSheetBody` (Bottom Sheet قابلة للتمرير ومحدودة العرض والارتفاع).
- تحديث كل شاشات التطبيق (30 شاشة) لتعمل من عرض 320px وحتى الشاشات العريضة/الويب بدون overflow أو نصوص مقصوصة:
  - **القرآن والعلوم القرآنية**: `quran_screen`, `quran_reader_screen`, `tafsir_screen`, `tajweed_screen`, `fadael_screen`, `quran_recitation/screens/recitation_screen`, `quran_memorization/screens/memorization_screen`, `quran_memorization/screens/smart_memorization_screen`, `quran_tracker_screen`.
  - **العبادات والمواقيت**: `prayer_screen`, `qibla_screen`, `azkar_screen` + `azkar_list_widget`, `hadith_screen`, `dua_screen`, `asma_allah_screen`, `zakat_screen`, `calendar_screen`, `tasbih_screen`, `muhasaba_screen`.
  - **المحتوى**: `assistant_screen`, `book_screen` (المكتبة والقارئ), `lecture_screen`, `podcast_screen`, `radio_screen`, `stories_screen`, `story_detail_screen`.
  - **الحساب والتواصل**: `home_screen`, `login_screen`, `contact_screen`, `admin_dashboard_screen`.
- أبرز الإصلاحات: شريط عنوان متجاوب في كل الشاشات، شرائط تبويبات/تصنيفات قابلة للتمرير أفقيًا بدل الارتفاعات الثابتة، شبكات بسيطة/عرض كروت متكيف (`mainAxisExtent`/`childAspectRatio`) مع تمركز المحتوى بعرض أقصى، Bottom Sheets محدودة الارتفاع وقابلة للتمرير، حوارات بعرض مقيّد حسب الشاشة، أزرار وعناوين بحدود `maxLines`/`ellipsis`، ودعم كامل للشاشات العريضة عبر تمركز المحتوى في الرئيسية والإدارة والتواصل والمكتبة والمحتوى.
- تحديث رقم الإصدار الظاهر في إعدادات الرئيسية من `1.6.0` إلى `1.9.0`.

### الإصدار 1.9.0+10 (Android + iOS)
- رفع الإصدار في `pubspec.yaml` إلى `1.9.0+10` وتحديث `ios/Flutter/Generated.xcconfig` إلى `1.9.0` / `10` (iOS Info.plist يقرأ القيم من Flutter build name/number).
- إعادة بناء Android APK (`flutter build apk --release`) وWeb (`flutter build web --release` — `version.json` = 1.9.0 / build 10).
- تحديث `releases/` وحذف كل نسخ `1.8.0+9` من `releases/` ومن سطح المكتب، ونسخ APK الجديد إلى `/home/islam/Desktop/Siraaj-1.9.0+10-android-release.apk`.
- تحديث `releases/README.md` و`README.md` و`PLATFORMS.md` و`AGENTS.md` و`docs/ROADMAP.md` بالإصدار الجديد.
- `flutter analyze`: 0 أخطاء compile — `flutter test`: 10 اختبارات ناجحة.
- إعادة تشغيل خادم اللاب عبر `./run.sh` والتحقق من `version.json` = 1.9.0 / build 10.
- iOS: لا يمكن بناء IPA فعلياً على Linux (يحتاج macOS + Xcode)؛ الإعدادات والإصدار محدثان وجاهزان للبناء هناك.

## 2026-12-25 — تحديث التوثيق والتشغيل وصورة المطور والإصدار 1.8.0+9

### توثيق وسياق دائم لـ opencode
- إعادة كتابة `AGENTS.md` بالكامل ليشمل: حالة المشروع الحالية، مواقع الملفات المهمة، أوامر التشغيل والبناء والاختبار، قرارات المشروع، ملخص المتطلبات العرضية، والمراحل 1..8، وإشارة واضحة لخطوة الاستئناف التالية.
- إضافة `docs/ROADMAP.md`: الطلب الكامل (المزامنة مع Supabase، الأوفلاين الكامل، المراحل 1..8، الصلاحيات والمصفوفة) + **خطة المرحلة 1 التفصيلية** (اختيار Drift مع دعم Web، البنية المعمارية، الجداول المحلية وSupabase، ملفات المرحلة، معايير القبول) + حالة الموافقة.
- تحديث `Siraaj-App-backup/AGENTS.md` ليشير إلى أن المجلد نسخة أرشيفية قديمة (`1.2.0+3`) وأن المشروع النشط في `../Siraaj-App` (`1.8.0+9`) مع منع العمل داخل الأرشيف.
- إنشاء فرع git جديد `feature/siraaj-v2` مع commit للأساس (`1.7.0+8`) ثم commit للتحضيرات.

### فايل تشغيل اللاب
- إضافة `run.sh` في جذر المشروع:
  - `./run.sh` يشغّل نسخة `build/web` على `http://127.0.0.1:8080` ويفتح المتصفح تلقائياً.
  - `./run.sh --build` يعيد بناء نسخة الويب ثم يشغّلها.
  - `./run.sh --no-open` للتشغيل بدون فتح المتصفح، و`./run.sh --stop` لإيقاف السيرفر.
  - يدير PID في `.run.pid` والسجل في `.run.log` (مضافان إلى `.gitignore`).

### صورة المطور
- إضافة `assets/images/developer.jpg` (صورة المطور مهندس اسلام حمدى) واستخدامها كصورة دائرية بإطار ذهبي في صفحة التواصل `lib/features/contact/contact_screen.dart` مع fallback تلقائي للحرف «إ» عند عدم توفر الصورة.

### الإصدار 1.8.0+9 (Android + iOS)
- رفع الإصدار في `pubspec.yaml` إلى `1.8.0+9` وتحديث `ios/Flutter/Generated.xcconfig` إلى `1.8.0` / `9` (iOS Info.plist يقرأ القيم من Flutter build name/number).
- إعادة بناء Android APK (`flutter build apk --release`) وWeb (`flutter build web --release` — `version.json` = 1.8.0 / build 9).
- تحديث `releases/`:
  - `Siraaj-1.8.0+9-android-release.apk` (~76.1MB / ~73MB معروض، SHA-256: `7f1b18d94169663ad19c83f93cdfdeea27df06122fa058f3049bb337e9f8c379`).
  - `Siraaj-1.8.0+9-web.zip` (~31MB).
  - `Siraaj-1.8.0+9-source.zip` (~18MB).
  - حذف نسخ `1.7.0+8` من `releases/` ومن سطح المكتب، ونسخ APK الجديد إلى `/home/islam/Desktop/Siraaj-1.8.0+9-android-release.apk`.
- تحديث `README.md` و`PLATFORMS.md` و`releases/README.md` بالإصدار الجديد وطريقة التشغيل عبر `run.sh`.
- `flutter analyze`: 0 أخطاء compile (تحذيرات/infos قديمة) — `flutter test`: 10 اختبارات ناجحة.
- iOS: لا يمكن بناء IPA فعلياً على Linux (يحتاج macOS + Xcode)؛ الإعدادات والإصدار محدثان وجاهزان للبناء هناك.

## 2026-12-19 — وضع الأوفلاين الكامل + تصدير كل الإصدارات — الإصدار 1.7.0+8

### عمل التطبيق بالكامل بدون إنترنت
- **القرآن والتفسير محلياً**:
  - إضافة `assets/quran/quran_uthmani.json` (114 سورة كاملة) و`assets/quran/tafsir_muyassar.json` (التفسير الميسر كامل).
  - خدمة `lib/core/offline/offline_quran_service.dart` لتحميل السور والآيات والتفسير من الأصول المحلية.
  - تحديث شاشات: قارئ القرآن (`quran_reader`), التفسير (`tafsir`), التسميع (`memorization`), التسميع الذكي (`smart_memorization`),
    وقارئ التلاوة (`recitation`) لتعمل من البيانات المحلية بدون أي طلبات API.
- **تلاوات صوتية محفوظة**: إضافة 37 ملف تلاوة آية (`assets/audio/quran/`) و8 سور كاملة (`assets/audio/surahs/`)
  للفاتحة وقصار السور، وتشغيلها عبر `AssetSource`.
- **الخطوط أوفلاين**: تعطيل جلب Google Fonts (`GoogleFonts.config.allowRuntimeFetching = false`) والاعتماد على
  خطي Amiri المضمّنين في `assets/fonts/`.
- **البودكاست والمحاضرات والإذاعة**:
  - قوائم تلاوات محفوظة تعمل بدون إنترنت في `podcast_data.dart` / `lecture_data.dart` / `radio_data.dart`.
  - إعادة تصميم شاشتي البودكاست والمحاضرات بمشغّل صوت محلي (تشغيل/إيقاف/شريط تقدم) بدون `CachedNetworkImage` أو روابط خارجية.
  - شاشة الإذاعة تبدأ بقسم «أوفلاين» (8 تلاوات محفوظة)، مع بقاء محطات البث المباشر كخيار يتطلب إنترنت.
- **المكتبة والقصص**: إزالة الاعتماد على الشبكة في أغلفة الكتب وصور القصص (واجهات وأغلفة محلية)،
  وقارئ كتب محلي بدون روابط PDF خارجية، وقصص تعمل بالقراءة أوفلاين.
- **تنظيف الاعتماديات**: حذف الحزم غير المستخدمة: `dio`, `cached_network_image`, `syncfusion_flutter_pdfviewer`,
  `flutter_animate`, `flutter_svg`, `hive`, `hive_flutter`, `permission_handler`, `timezone`, `diff_match_patch`،
  وحذف خدمة `quran_api_service.dart`.
- **المساعد الذكي (إنترنت مسموح)**: تحديث الخيارات المجانية القوية: OpenRouter `openrouter/free`، Gemini 2.5 Flash،
  Groq Llama 3.3 70B، وبدون مفتاح: LLM7 `gpt-oss:20b` ثم Pollinations، مع وضع محلي كامل عند انقطاع الإنترنت.
  - إضافة انتظار ذكي (dynamic cooldown): قراءة مدة إعادة الضبط من رد المزوّد (مثل «retry in 25 seconds» / «Retry after 10s»)
    بدلاً من مدة ثابتة، وتوضيح أن Pollinations Anonymous هو GPT-6 Luna (قوي، رد واحد/45 ثانية لكل شبكة).

### الاختبارات والإصدارات
- إضافة `test/offline_test.dart` (التحقق من 114 سورة، النص، التفسير، وربط ملفات الصوت المحفوظة).
- `flutter analyze`: 0 errors — `flutter test`: 10 اختبارات ناجحة.
- **تصدير كل الإصدارات إلى `releases/`**:
  - `Siraaj-1.7.0+8-android-release.apk` (~73MB) + نسخة سطح المكتب.
  - `Siraaj-1.7.0+8-web.zip` (~31MB).
  - `Siraaj-1.7.0+8-source.zip` (المصدر الكامل لكل المنصات).
  - `releases/README.md` يوضح كل ملف وأوامر البناء لكل منصة.
- رفع الإصدار إلى **`1.7.0+8`** وحذف نسخة `1.6.0+7` القديمة.
- إعادة بناء الويب `build/web/` ويعمل على `http://127.0.0.1:8080`.

## 2026-12-19 — فتح بدون تسجيل + أيقونات جديدة + تحسين الواجهة + المساعد المجاني — الإصدار 1.6.0+7

### فتح التطبيق بدون تسجيل دخول
- `lib/main.dart`: إزالة بوابة الدخول — التطبيق يفتح مباشرة على الرئيسية.
- `lib/core/auth/dashboard_gate.dart` (جديد) + `app_router.dart`: كل الأقسام متاحة بدون تسجيل، و`/dashboard` فقط يمر بـ
  `DashboardGate` (شاشة دخول المشرف ثم لوحة التحكم). لا توجد صلاحيات تحجب الأقسام عن المستخدم العادي.
- `lib/features/auth/screens/login_screen.dart`: أصبحت شاشة دخول لوحة التحكم فقط (بدون تسجيل حساب جديد وبدون عرض
  بيانات الدخول الافتراضية)، مع زر «العودة للتطبيق» ورسالة توضيحية.
- `admin_dashboard_screen.dart`: زر تسجيل خروج من لوحة التحكم.
- `home_screen.dart`: إزالة قائمة الحساب والدخول/الخروج، ووضع زر أيقونة لوحة التحكم في الشريط العلوي وإعدادات.

### حزمة أيقونات جديدة لكل التطبيق
- توليد 17 أيقونة موحّدة عالية الجودة (512px، خلفية متدرجة كحلي/تركواز + ذهبي + رسم متجهي نظيف) لكل الأقسام:
  القرآن، القبلة، الصلاة، المسبحة، الأذكار، الأحاديث، الإذاعة، البودكاست، المحاضرات، الكتب، أسماء الله،
  الزكاة، التقويم، القصص، الأدعية، محاسبة النفس، والمساعد الذكي.
- أيقونة تطبيق رئيسية جديدة (1024px) تم توليد جميع مقاسات المنصات منها: Android mipmaps + splash، iOS AppIcon +
  LaunchImage، macOS AppIcon، Windows ico، Web icons/favicon، Linux siraaj.png.
- تقليل حجم `assets/icons` من ~50MB إلى ~2MB وحجم APK من ~124MB إلى **~72MB**.

### تحسين الواجهة وتجربة المستخدم
- `lib/core/theme/app_theme.dart`: ثيم فاتح/داكن محسّن (خط Amiri افتراضياً، ألوان موحّدة، أزرار وحقول وسنيك بار
  وانتقالات Cupertino، حواف موحّدة).
- الرئيسية: بطاقات أقسام جديدة بتدرج خفيف وظل/إطار وحواف 20، اختصارات سريعة (القبلة/أوقات الصلاة/المساعد)،
  عنوان قسم «أقسام التطبيق» مع عدد الأقسام، وأيقونات أوضح.
- إعدادات: تذييل الإصدار + خيارات لوحة التحكم.

### المساعد الذكي والقبلة
- `islamic_ai_service.dart`: محاولة موديل مجاني بدون مفتاح أولاً: **LLM7 (`gpt-oss:20b`)** ثم **Pollinations** مع
  تهيئة تهدئة (cooldown) عند تجاوز الحصة، ثم الوضع المحلي؛ مع بقاء مفاتيح Groq/Gemini/OpenRouter الاختيارية.
- `qibla_screen.dart`: بوصلة متحركة بسلاسة (`_SmoothQiblaCompass` + TweenAnimationBuilder بأقصر فرق زاوي 260ms)
  واهتزاز عند الوصول لمحاذاة القبلة (±5°).

### الاختبارات والنسخة
- `flutter analyze`: 0 errors — `flutter test`: 8 اختبارات ناجحة.
- APK جديد **1.6.0+7** (74.5MB خام / ~72MB معروض) في `releases/Siraaj-1.6.0+7-android-release.apk` و
  `/home/islam/Desktop/Siraaj-1.6.0+7-android-release.apk`، وحذف نسخة `1.4.0+5` و`1.5.0+6`.
- إعادة بناء الويب `build/web/` ويعمل على `http://127.0.0.1:8080`.

## 2026-12-19 — القبلة الحقيقية + ربط مواقيت الصلاة + الهجري تحت الميلادي — الإصدار 1.4.0+5

### القبلة الحقيقية
- إصلاح `lib/features/qibla/services/qibla_service.dart`: معادلة الاتجاه كانت تحسب bearing من الكعبة للمستخدم (نتيجة خاطئة مثل 224° من القاهرة)؛ تم تصحيحها لتحسب bearing من المستخدم إلى الكعبة (≈136° من القاهرة).
- إعادة كتابة `lib/features/qibla/screens/qibla_screen.dart`:
  - استخدام مستشعر البوصلة الحقيقي عبر `flutter_compass` (اتجاه الهاتف الحقيقي من الشمال) مع fallback لمستشعر المغناطيسية عند عدم توفره.
  - بوصلة تتحدث لحظياً مع دوران الهاتف، مؤشر ذهبي للكعبة على الاتجاه الصحيح، تنبيه أخضر عند محاذاة القبلة (فرق ≤ 5°)، زاوية القبلة من الشمال، والمسافة إلى الكعبة.
  - اختيار المدينة وتحديث الموقع الحالي من نفس شاشة القبلة، مع نصائح المعايرة (حركة 8) وتصميم متجاوب فاتح/داكن.
- إضافة اعتماد `flutter_compass: ^0.8.1`.

### ربط مواقيت الصلاة بين الرئيسية وشاشة الصلاة
- `lib/core/providers/prayer_providers.dart` (جديد): مصدر واحد مشترك (`prayerProvider`) للموقع والمواقيت:
  - يقرأ/يحفظ الموقع والمدينة المختارة يدوياً في SharedPreferences ويشاركها بين الرئيسية والصلاة والقبلة.
  - يحسب المواقيت (أم القرى) ويعيد حساب الصلاة التالية والعدّاد كل ثانية، مع الانتقال تلقائياً لفجر اليوم التالي بعد العشاء.
  - يوفّر `qiblaDirection` و`distanceToKaaba` وتواريخ ميلادية/هجرية جاهزة.
- إعادة كتابة `lib/features/prayer/screens/prayer_screen.dart` لتقرأ من `prayerProvider`: تصميم متجاوب فاتح/داكن، قائمة الصلوات الست مع تمييز الصلاة التالية، اختيار مدينة أو تحديث الموقع، ونظام 12/24 ساعة.
- تحديث `lib/features/home/home_screen.dart`: بطاقة الصلاة (الصلاة التالية/العدّاد/الوقت) والتاريخ تقرأ من نفس `prayerProvider`، وتحديث الموقع من الإعدادات يؤثر فوراً على شاشة الصلاة والقبلة والعكس.

### التقويم الهجري تحت الميلادي
- `lib/features/home/home_screen.dart`: بطاقة الصلاة تعرض التاريخ الميلادي وتحتَه التاريخ الهجري.
- `lib/features/calendar/screens/calendar_screen.dart`: ترويسة الشهر وبطاقة اليوم تعرضان الشهر/اليوم الميلادي أولاً وتحته الهجري.

### الاختبارات والنسخة
- إضافة `test/qibla_prayer_test.dart` (4 اختبارات: اتجاه القبلة من القاهرة ومكة، ترتيب المواقيت، الحالة المشتركة والتقويمان).
- `flutter analyze`: 0 errors — `flutter test`: 8 اختبارات ناجحة.
- رفع الإصدار إلى **1.4.0+5** وبناء APK جديد (124.9MB) وحذف نسخة `1.3.0+4` القديمة، والنسخة الجديدة في
  `releases/Siraaj-1.4.0+5-android-release.apk` و`/home/islam/Desktop/Siraaj-1.4.0+5-android-release.apk`.
- إعادة بناء نسخة الويب (`build/web/`) وتعمل على `http://127.0.0.1:8080`.

## 2026-12-19 — حسابات وصلاحيات ولوحة تحكم كاملة + الإصدار 1.3.0+4

### نظام الحسابات والصلاحيات
- `lib/core/auth/auth_models.dart`: تعريف صلاحيات المشاهدة لكل الأقسام
  (`view_quran`, `view_hadith`, `view_azkar`, `view_assistant`, ...) وصلاحيات الإدارة
  (`dashboard.view`, `manage_users`, `manage_roles`, `manage_content`, `manage_settings`)،
  نماذج `AppUser` و`AppRole` و`AppSettings`.
- `lib/core/auth/auth_service.dart`: تخزين محلي في `SharedPreferences` مع تشفير كلمات المرور
  (Salt + SHA-256 عبر حزمة `crypto`)، إنشاء حساب مشرف افتراضي عند أول تشغيل
  (`admin` / `admin123` — `admin@siraaj.app`)، أدوار أساسية (مشرف عام / مستخدم عادي).
- `lib/core/auth/auth_providers.dart`: إدارة حالة الدخول، تسجيل الدخول/الخروج/التسجيل،
  إنشاء/تعديل/حذف المستخدمين، إعادة تعيين كلمة المرور، الأدوار والصلاحيات، الإعدادات،
  وحمايات (عدم حذف/إيقاف النفس، والإبقاء على مشرف نشط واحد على الأقل).
- **أي حساب جديد** يحصل تلقائياً على دور «مستخدم عادي» بصلاحيات **مشاهدة كل المحتوى فقط**
  ولا يستطيع الوصول لإدارة المستخدمين/الأدوار/المحتوى/الإعدادات أو لوحة التحكم.
- `lib/core/auth/permission_gate.dart` + حماية كل مسارات التطبيق في `app_router.dart`
  حسب الصلاحية، وإخفاء كروت الأقسام غير المصرح بها في الرئيسية.

### شاشة الدخول والتسجيل
- `lib/features/auth/screens/login_screen.dart`: تصميم جديد متجاوب (فاتح/داكن) بهوية سراج،
  تبويب دخول/حساب جديد، تحقق من الحقول، إظهار/إخفاء كلمة المرور، تلميح حساب المشرف لأول تشغيل،
  واحترام إعداد إيقاف التسجيل الذاتي.
- `lib/main.dart`: بوابة دخول (AuthGate) تعرض شاشة البداية ثم الدخول أو التطبيق حسب الجلسة.

### لوحة التحكم الكاملة (للمشرف)
- `lib/features/admin/screens/admin_dashboard_screen.dart` بتبويبات:
  - **نظرة عامة**: ملخص **كل البيانات** (المستخدمون/النشطون/الأدوار/الصلاحيات، الإعلانات،
    الأحاديث والأذكار المضافة، أقسام وعدد الأحاديث والأذكار الأصلية) وملخص الأدوار وصلاحياتها.
  - **المستخدمون**: إضافة/تعديل/حذف/تفعيل/إيقاف/تغيير الدور/إعادة تعيين كلمة المرور.
  - **الأدوار والصلاحيات**: إنشاء/تعديل/حذف أدوار مخصصة مع مربعات اختيار لكل الصلاحيات.
  - **المحتوى**: إضافة/تعديل/حذف إعلانات وتذكيرات، أحاديث مضافة، وأذكار مضافة.
  - **الإعدادات**: تفعيل/إيقاف التسجيل الذاتي وإدارة حساب المشرف.
- `lib/core/content/content_providers.dart`: تخزين المحتوى المضاف محلياً (إعلانات/أحاديث/أذكار)
  مع عمليات إضافة وتعديل وحذف.
- ربط المحتوى بالتطبيق:
  - الإعلانات تظهر في الصفحة الرئيسية (`home_screen.dart`) فوق شبكة الأقسام.
  - الأحاديث المضافة تظهر كقسم «أحاديث مضافة» في شاشة الأحاديث.
  - الأذكار المضافة تظهر كقسم «أذكار مضافة» في شاشة الأذكار.
- `home_screen.dart`: شريط علوي جديد يعرض اسم المستخدم ودوره، قائمة حساب (لوحة التحكم/التواصل/الخروج)،
  وتصفية الكروت حسب صلاحيات الدور.

### الاختبارات والنسخة
- إضافة `test/auth_content_test.dart`: اختبار إنشاء المشرف وتشفير كلمة المرور، صلاحيات
  المستخدم العادي للمشاهدة فقط، منع الإدارة له، إنشاء/حذف الأدوار، ودورة إنشاء/تعديل/حذف المحتوى.
- `flutter analyze`: 0 errors — `flutter test`: All tests passed.
- رفع الإصدار إلى **`1.3.0+4`** وبناء APK جديد (124.8MB خام / 120MB معروض) وحذف نسخة `1.2.0+3`
  القديمة، والنسخة الجديدة في `releases/Siraaj-1.3.0+4-android-release.apk`
  و`/home/islam/Desktop/Siraaj-1.3.0+4-android-release.apk`.
- إعادة بناء نسخة الويب (`build/web/`) وتشغيلها على `http://127.0.0.1:8080`.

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
