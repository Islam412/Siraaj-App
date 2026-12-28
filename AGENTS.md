# AGENTS — Siraaj App (اقرأ هذا الملف أولاً قبل أي شيء)

> **آخر تحديث:** 2026-12-28 · **الإصدار الحالي:** `2.2.1+14` · **الفرع:** `main`
> **المشروع النشط:** `/run/media/islam/1C95FAA833129ACA/project/Mopile Application/Fultter/Siraaj-App`
> **تنبيه:** مجلد `../Siraaj-App-backup` نسخة أرشيفية قديمة (`1.2.0+3`) للمرجع فقط — لا تعمل فيه.

## 0. اقرأ بهذا الترتيب
1. `AGENTS.md` (هذا الملف).
2. `CHANGES.md` — سجل كل التغييرات حتى آخر إصدار.
3. `docs/ROADMAP.md` — الطلب الكامل للمستخدم + المراحل 1..8 (المرجع التاريخي للخطة).
4. `README.md` و`PLATFORMS.md` — المنصات والتشغيل والبناء.
5. ثم افحص `lib/` و`assets/` و`test/` حسب الحاجة.

## 1. حالة سريعة (مهمة لتفادي إعادة العمل)
- التطبيق Flutter إسلامي: `Riverpod + go_router + shared_preferences` (بدون Hive).
- المنصات: Android / iOS / Linux / Windows / macOS / Web — الكود المشترك في `lib/` والأصول في `assets/`.
- الهوية: `com.siraaj.app` واسم التطبيق `Siraaj`.
- **أوفلاين كامل:** قرآن 114 سورة + تفسير + تلاوات محفوظة + 4 خطوط عربية مضمّنة (Amiri, Noto Naskh, Noto Sans, Droid Kufi) + أحاديث/أذكار/أدعية/قصص/كتب/بودكاست/محاضرات/إذاعة/تقويم/مواقيت/قبلة/زكاة/مسبحة/محاسبة.
- **تلاوات القراء المستقلة (2.2.1+14):** 19 قارئاً لكل منهم تسجيلاته الخاصة المحفوظة أوفلاين (الفاتحة وقصار السور 1/103/108/109/110/112/113/114) = 703 ملفات MP3 بجودة 32kbps أحادي في `assets/audio/reciters/` بأسماء `<reciterId>_<SSS><AAA>.mp3` (مثل `ar.alafasy_001007.mp3`). منطق الاختيار في `lib/features/quran/data/reciter_audio.dart`، وشاشة الاستماع `lib/features/quran_recitation/screens/recitation_screen.dart` وقارئ القرآن `lib/features/quran_reader/screens/quran_reader_screen.dart` تستخدمانه. `safeId` يُبقي النقطة في معرفات القراء. لوحة التحكم تقدر تضيف `audioUrl` لأي قارئ (قوالب `{surah}`/`{ayah}`/`{surahPlain}`/`{ayahPlain}` أو مجلد).
- **بوصلة القبلة الحية (2.2.1+14):** `lib/features/qibla/screens/qibla_screen.dart` تجمع بين `flutter_compass` (مع احتياطي مغناطيسي) على الهاتف، وبث `deviceorientation` على الويب عبر `lib/features/qibla/services/heading_stream*.dart` (conditional import)، مع سحب البوصلة أو `Slider` 0–359° للتدوير اليدوي وزر «تلقائي» للعودة للحساس. العقرب يتجه لعلامة الكعبة ويتحول للأخضر عند المحاذاة (≤5°). دوال الزوايا القابلة للاختبار في `lib/features/qibla/services/qibla_service.dart`: `normalizeDegrees`, `angleDifference`, `relativeQiblaAngle`, `isFacingQibla`.
- **المساعد الذكي** (`lib/features/assistant/`): موديلات مجانية + وضع محلي، **إدخال صوتي**، والأوامر الصوتية/النصية تفتح الأقسام (`افتح التذكيرات`، `open sync`...) وتتحكم في الثيم والأذان وتضيف تذكيرات (`ذكرني بالصلاة على النبي كل ساعة` / `ذكرني كل ساعتين بسبحان الله`). المنطق في `services/assistant_command_service.dart` والربط في `screens/assistant_screen.dart`.
- **حساب المشرف العام (super admin):** البريد `islam@gmail.com` / اسم المستخدم `super` / كلمة المرور `super` — يُنشأ تلقائياً بأول تشغيل (هاش + ملح في `lib/core/auth/auth_service.dart`، لا تُحفظ كلمة المرور نفسها). الحساب القديم `admin` / `admin123` ما زال يُنشأ أيضاً. حساب `super` له كل الصلاحيات دائماً (بما فيها `manage_ui`)، ويدخل بالبريد أو اسم المستخدم.
- **المزامنة متعددة الأجهزة حسب الصلاحيات** (`tools/sync_server.py` + `lib/core/sync/`):
  - خادم Python قياسي (stdlib فقط) يخدم نسخة الويب وخادم المزامنة معاً على نفس المنفذ (افتراضياً 8080) عبر `run.sh`.
  - الحالة محفوظة في `data/sync_state.json` (مستبعد من git).
  - Web يستخدم تلقائياً `origin` الحالي كعنوان مزامنة؛ Android/سطح المكتب يضبط العنوان من شاشة `/sync` (أو `--dart-define=SYNC_URL=...`).
  - `GET /api/health`، `GET /api/state` (يتطلب توكن؛ يخفي هاش/ملح المستخدمين الآخرين إلا لمن لديه `manage_users`)، `POST /api/bootstrap` (تهيئة أولى فقط)، `/api/login`، `/api/signup`، `/api/ops` (يتحقق من الصلاحيات: `manage_content`, `manage_users`, `manage_roles`, `manage_settings`, `manage_ui`).
  - التعديلات المحلية تُحفظ في طابور (`siraaj_sync_outbox_v1`) وتُرسل عند توفر الاتصال؛ يعمل التطبيق كاملاً لو الخادم غير مضبوط أو غير متاح.
- **التذكيرات والأصوات** (`lib/features/reminders/` + `lib/core/notifications/notification_service.dart`):
  - أذان الصلوات الخمس + الصلاة على النبي ﷺ + أذكار مخصصة بفترات متكررة.
  - أصوات مضمّنة: `assets/audio/adhan/adhan_aaqib.mp3` (كامل) + 3 نسخ مشتقة `adhan_short` (مختصر) و`adhan_calm` (هادئ) و`adhan_clear` (واضح) + `salawat_muhammad.mp3`، و4 نغمات `chime_*` + 6 نقرات عدّ `tick_*` في `assets/audio/tones/`، ومنسوخة في `android/app/src/main/res/raw/` و`ios/Runner/` (مع `project.pbxproj`).
  - يُختار صوت الأذان/التذكير من قائمة أصوات الأذان في شاشة التذكيرات، ويُختار صوت التكرار/العدّ ويُحفظ (`siraaj_counter_sound_v1`) في شاشتي المسبحة والأذكار.
  - Android/iOS/macOS: جدولة إشعارات أصلية (`flutter_local_notifications 23.2.0` + `timezone` + `flutter_timezone`). Web/سطح المكتب: محرك مؤقت داخل التطبيق أثناء فتحه فقط.
  - أذونات Android: `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM`, `VIBRATE` + `ScheduledNotificationReceiver`/`ScheduledNotificationBootReceiver`، وأيقونة `ic_stat_siraaj`.
- **تخصيص الواجهة لكل مستخدم بشكل مستقل** (`lib/core/ui/appearance_models.dart` + `appearance_providers.dart` + `lib/features/settings/screens/appearance_screen.dart`):
  - لكل مستخدم تفضيلات منفصلة في SharedPreferences بمفتاح `siraaj_ui_prefs_v1_<userId>`: نمط الثيم (فاتح/داكن/النظام)، لوحة ألوان كاملة (10 لوحات)، لون التمييز (12 لوناً)، الخط (4 خطوط مضمّنة)، حجم الخط (0.8–1.5)، شكل الحواف (4 أنماط: rounded/soft/sharp/pill)، إطار الأيقونة، تقليل الحركة، ترتيب الأقسام، وإخفاء أقسام معينة.
  - **إعدادات المشرف العامة** `uiConfig` (`hiddenRoutes` + `iconOverrides` + إعدادات المظهر: `themeMode`, `paletteIndex`, `accentIndex`, `fontFamily`, `fontScale`, `cornerStyle`, `reducedMotion`, `iconFrameIndex`, `forceAppearance`) تُدار من تبويب «الواجهة والأيقونات» في لوحة التحكم (صلاحية `manage_ui`) وتُزامن لكل الأجهزة. الإخفاء العام يتقدم على تفضيل المستخدم، و`followGlobalAppearance` (افتراضياً مفعّل) / `forceAppearance` يجعلان مظهر المشرف يسري على كل الأجهزة.
- **لوحة التحكم الشاملة + دخول إلزامي:** `/dashboard` يطلب تسجيل دخول جديداً **في كل مرة** (حتى لو وُجدت جلسة محفوظة) لحساب المشرف العام أو أي حساب أنشأه المشرف بدور/صلاحيات مناسبة. تبويب «المحتوى» يدير الآن **23 قسماً** (إضافة/تعديل/حذف): الإعلانات، الأحاديث المضافة، الأذكار المضافة، الكتب، المحاضرات، البودكاست، الإذاعات، القصص، الفيديوهات، روابط التواصل، تصنيفات الأحاديث، مكتبة الأحاديث، تصنيفات الأذكار، مكتبة الأذكار، الأدعية، أسماء الله الحسنى، المحاسبة، الزكاة والصدقات، المدن والمواقيت، القراء، القراءات، كتب التفسير، خطط الختمة. كل الشاشات (الأحاديث، الأذكار، الأدعية، الأسماء، المحاسبة، الزكاة، الصلاة/القبلة للمدن، التسميع للقراء، التفسير، الورد وخطط الختمة) تقرأ المحتوى الديناميكي من `contentProvider`، وتُفتح الروابط الخارجية عبر `url_launcher` (مع بقاء التطبيق يعمل بدون إنترنت).
- **مزامنة المحتوى لكل الأجهزة:** السيرفر يخزّن 20 مجموعة مكتبة (`books`, `lectures`, `podcasts`, `radio`, `stories`, `videos`, `contactLinks`, `hadithCategories`, `hadithLibrary`, `azkarCategories`, `azkarLibrary`, `duas`, `asmaAllah`, `muhasaba`, `zakat`, `cities`, `reciters`, `qiraat`, `tafsirBooks`, `khatamPlans`) ويقدّمها ضمن الحالة العامة (`/api/state` بدون توكن) لتصل إلى الأجهزة التي لم تسجّل الدخول أبداً؛ الكتابة تبقى محمية بـ `manage_content` وطابور أوفلاين. السيرفرات القديمة تُرقّى تلقائياً عند أول مزامنة لحساب يملك `manage_content`.
- **الإصدار 2.2.1+14:** APK وWeb مبنيان فعلياً؛ iOS/macOS يحتاجان macOS + Xcode؛ Windows/Linux desktop يحتاجان أدوات نظامهما.
- **تنظيف:** أُزيلت تحذيرات errors/warnings من `flutter analyze` (باقي ~455 info/deprecation قديمة). أُزيلت حزمة `google_fonts` نهائياً (كل الخطوط محلية عبر `AppText`). `flutter test`: 33 اختباراً ناجحاً.
- **إصلاح تباين الوضع الفاتح (2.2.1+14):** استبدال النصوص/الخلفيات البيضاء الثابتة في الشاشات المتأثرة بـ `AppColors.text/muted/surface/surfaceAlt/border` (فضائل السور، التفسير، المسبحة، الراديو، أسماء الله، الزكاة، التقويم، القصص وتفاصيلها، الأدعية، المحاسبة، الحفظ والتسميع الذكي، تتبع الورد، التجويد، الفيديوهات، البودكاست، الاستماع والقارئ، القبلة، شاشة القرآن).

## 2. قواعد العمل الإلزامية
- لا تحذف أي ميزة موجودة، ولا تعمل rewrite كامل.
- كل شيء يعمل بدون إنترنت؛ المزامنة اختيارية وآمنة عند غيابها/فشلها.
- لا تكتب مفاتيح أو كلمات مرور حقيقية أو `service_role` في الكود. (حساب `super` المطلوب من المستخدم مخزّن كهاش + ملح فقط).
- لا تختلق روابط أو محتوى ديني (آيات/أحاديث/فتاوى/أذكار). الأصوات المضمّنة CC0/مولّدة ومذكورة في `assets/audio/`.
- بعد أي تعديل: `flutter analyze` (0 errors/warnings) و`flutter test` وحدّث `CHANGES.md`.
- قاعدة «مرحلة واحدة ثم توقف» من `docs/ROADMAP.md` **معلّقة** لأن الطلب المباشر الحالي اكتمل/يُستكمل دفعة واحدة.
- لا تطبع أو ترفع توكن GitHub المضمّن في `git remote -v` (الريموت يحتوي توكن). استخدم `git push origin main` بدون إظهار الرابط.

## 3. البنية الحالية المهمة
- `lib/main.dart`: نقطة الدخول؛ يهيّئ الإشعارات والمزامنة، ويتابع الثيم/اللغة/حجم الخط/لون التمييز الخاص بالمستخدم، ويعيد المزامنة وإعادة جدولة التذكيرات عند العودة للتطبيق.
- `lib/core/router/app_router.dart`: المسارات، منها `/assistant`, `/dashboard`, `/reminders`, `/appearance`, `/sync`.
- `lib/core/theme/*`: `app_palette.dart` (لوحات الألوان + `SiraajPalette` ThemeExtension + `AppColors` الديناميكي)، `app_text.dart` (خط ديناميكي `AppText`)، `app_theme.dart` (`AppTheme.build` حسب اللوحة/الحواف/تقليل الحركة).
- `lib/core/notifications/notification_service.dart`: تهيئة وجدولة الإشعارات الأصلية وقنوات الأصوات.
- `lib/core/ui/*`: نماذج التخصيص ومزوّداتها (`GlobalUiConfig`, `UserUiPrefs`, `EffectiveAppearance`, `kAppFeatures`, `effectiveAppearanceProvider`).
- `lib/core/sync/*`: `sync_client.dart` (API + طابور + توكن + عنوان)، `sync_providers.dart` (دورة المزامنة + bootstrap + pull/push + تطبيق `uiConfig` والمحتوى والمستخدمين).
- `lib/core/auth/*` + `lib/core/content/*`: نظام الحسابات والصلاحيات والمحتوى المحلي + hooks للمزامنة ودمج حالة السيرفر مع الحفاظ على الهاشات المحلية.
- `lib/features/admin/screens/admin_dashboard_screen.dart`: لوحة التحكم (نظرة عامة/المستخدمون/الأدوار/المحتوى الشامل/الإعدادات/الواجهة والأيقونات) + زر مزامنة.
- `lib/core/content/content_providers.dart`: كل مجموعات المحتوى القابلة للتعديل والمزامنة (3 مجموعات أساسية + 20 مجموعة مكتبة، انظر أعلاه) مع بذر الافتراضيات من البيانات المضمّنة عبر دوال `defaultMaps()` وطابور مزامنة أوفلاين.
- `lib/features/videos/` + `lib/core/utils/link_launcher.dart`: شاشة الفيديوهات الجديدة وفتح الروابط الخارجية بأمان.
- `lib/features/home/home_screen.dart`: الرئيسية الديناميكية حسب `kAppFeatures` + تفضيلات المستخدم + `uiConfig` العام، مع اختصارات سريعة (منها التذكيرات) وروابط الإعدادات/المزامنة/التخصيص.
- `lib/features/reminders/*`: النماذج (`ReminderSound`, `CounterSound`, `CustomReminder`, `RemindersState`) + المزوّد + شاشة التذكيرات + `widgets/counter_sound_picker.dart` (مُنتقي ومشغّل صوت العدّ).
- `lib/features/settings/screens/appearance_screen.dart`: تخصيص الواجهة لكل مستخدم.
- `lib/features/sync/screens/sync_screen.dart`: حالة المزامنة وعنوان الخادم وتسجيل الدخول/إنشاء حساب/خروج.
- `tools/sync_server.py`: خادم المزامنة + خدمة الويب. لا يستخدم أي مكتبات خارجية.
- الأصول: `assets/icons/*`, `assets/images/app_banner.png`, `assets/images/developer.jpg`, `assets/fonts/*` (Amiri/NotoNaskhArabic/NotoSansArabic/DroidKufi), `assets/audio/adhan/*` (5 ملفات), `assets/audio/tones/*` (4 نغمات + 6 نقرات), `assets/audio/reciters/*` (703 ملفات MP3 لـ 19 قارئاً × 8 سور قصيرة), `assets/audio/surahs/*` و`assets/audio/quran/*` (تلاوات قديمة للفاتحة/قصار السور), `assets/quran/*`.
- الواجهات متجاوبة عبر `lib/core/responsive/responsive.dart`.
- الاختبارات: `test/auth_content_test.dart`, `test/features_test.dart` (تذكيرات/أوامر المساعد/تخصيص الواجهة/عميل المزامنة), `test/offline_test.dart`, `test/qibla_prayer_test.dart` (يشمل زوايا القبلة)، `test/reciter_audio_test.dart` (تعدد القراء و703 ملفات صوتية)، `test/widget_test.dart`.

## 4. التشغيل والبناء والاختبار
**البيئة (Linux):**
```bash
export JAVA_HOME=/home/islam/.cache/siraaj-jdk17
export ANDROID_HOME=/home/islam/Android/Sdk
export PATH="/home/islam/development/flutter/bin:$JAVA_HOME/bin:$PATH"
```
**تشغيل اللاب (Web + خادم المزامنة):**
```bash
cd "/run/media/islam/1C95FAA833129ACA/project/Mopile Application/Fultter/Siraaj-App"
./run.sh                 # build/web + المزامنة على http://127.0.0.1:8080 وفتح المتصفح
./run.sh --no-open       # تشغيل بدون فتح المتصفح
./run.sh --lan           # فتح السيرفر على شبكة الواي فاي (للهواتف: اضبط http://<IP-اللاب>:8080 في شاشة المزامنة)
./run.sh --build         # إعادة بناء web ثم التشغيل
./run.sh --stop          # إيقاف السيرفر
```
- السيرفر: `python3 tools/sync_server.py --host ... --port ... --web-dir build/web --state data/sync_state.json` (يديره `run.sh`، PID في `.run.pid` والسجل في `.run.log`).
- أول اتصال من نسخة ويب يهيّئ الخادم تلقائياً من بيانات الجهاز المحلية (bootstrap). لو الخادم غير مهيّأ يمكن لأي جهاز أول أيضاً أن يهيّئه.
- للهواتف على نفس الشبكة: شغّل `./run.sh --lan` ثم من التطبيق افتح «المزامنة والحساب» واضبط العنوان `http://<IP-اللاب>:8080` وسجّل الدخول (مثلاً `islam@gmail.com` / `super`).
- **الاختبارات:**
```bash
flutter pub get
flutter analyze          # يجب 0 errors/warnings (infos القديمة مسموحة)
flutter test             # 33 اختباراً
```
- **البناء:**
```bash
flutter build apk --release    # -> build/app/outputs/flutter-apk/app-release.apk
flutter build web --release    # -> build/web/
```
- **ملاحظة Android:** `android/app/build.gradle.kts` يثبت `compileSdk = 37` لأن `flutter_local_notifications` 23.2.0 يتطلبها (المنصة `android-37.0` مثبتة في `ANDROID_HOME`). التوقيع حالياً debug keys للتجربة.
- **iOS:** الإعدادات محدثة (Info.plist يتضمن ATS/الشبكة المحلية وأوصاف الميكروفون/الموقع/الكلام، `AppDelegate.swift` يضبط `UNUserNotificationCenter.delegate`، أصوات الإشعارات مضافة إلى `ios/Runner` و`project.pbxproj`)، لكن البناء الفعلي يحتاج macOS + Xcode (`flutter build ipa --release`).
- **macOS/Windows/Linux desktop:** تحتاج أدوات كل نظام لبناء سطح المكتب؛ منطق سطح المكتب يستخدم إشعارات داخل التطبيق أثناء فتحه.

## 5. الإصدارات والنسخ
- الإصدار الحالي: **`2.2.1+14`** (versionName `2.2.1` / versionCode `14`، `web/version.json` = 2.2.1 / 14).
- `releases/`:
  - `Siraaj-2.2.1+14-android-release.apk` (~97MB، APK تجريبي موقّع debug keys).
  - `Siraaj-2.2.1+14-web.zip` (~51MB).
  - `Siraaj-2.2.1+14-source.zip` (المصدر الكامل لكل المنصات + الأدوات + الاختبارات).
  - `README.md` بتفاصيل الملفات والSHA-256.
- نسخة سطح المكتب: `/home/islam/Desktop/Siraaj-2.2.1+14-android-release.apk` (تُحذف النسخ القديمة عند الإصدار الجديد).
- بعد أي إصدار جديد: احذف النسخ القديمة من `releases/` وسطح المكتب، وحدّث `releases/README.md` و`README.md` و`PLATFORMS.md` و`CHANGES.md` و`AGENTS.md`.

## 6. قرارات وقيود مهمة
- **المزامنة السحابية بين شبكات مختلفة** تحتاج خادماً متاحاً علناً (مثلاً VPS/نفق) وتشغيل `tools/sync_server.py` عليه؛ الإعداد الحالي يشغّله على اللاب (محلي/LAN). لا توجد مفاتيح Supabase مضمّنة.
- **الإشعارات على الويب** تعمل بتذكيرات داخل التطبيق أثناء فتحه فقط (لا Service Worker/Web Push)؛ على Android/iOS/macOS تُجدول إشعارات نظام حقيقية.
- **iOS:** بناء IPA يتطلب macOS + Xcode؛ لا يمكن بناؤه على Linux.
- **دخول لوحة التحكم:** يتطلب إدخال بيانات الدخول في كل مرة تُفتح فيها اللوحة، ثم يُتحقق من الصلاحيات (admin/dashboard.view/أي صلاحية إدارة).
- **الصلاحيات:** `admin` role غير قابل للتعديل/الحذف ويحصل على كل الصلاحيات دائماً في العميل والخادم، مع حماية آخر مشرف نشط. كلمات المرور salt + SHA-256. توكنات الجلسات تُلغى عند حذف المستخدم/إيقافه/تغيير كلمة المرور (على السيرفر).
- **الخصوصية:** `/api/state` لا يعرض salt/hash المستخدمين الآخرين إلا لمن يملك `manage_users`، والعميل يحافظ على الهاشات المحلية المعروفة عند دمج حالة ناقصة.
- **المساعد الذكي** يستخدم إنترنت اختيارياً لموديلات مجانية مع وضع محلي؛ لا مفاتيح مكتوبة في الكود.
- **حسابات:** `super` (`islam@gmail.com` / `super`) و`admin` (`admin123`) حسابان افتراضيان للتجربة — يُنصح بتغيير كلمات المرور قبل الاستخدام الحقيقي.
- تفاصيل خطة التطوير التاريخية في `docs/ROADMAP.md`.

## 7. عند إعادة فتح الجلسة / الاستئناف
1. اقرأ هذا الملف و`CHANGES.md` (أعلى قسم).
2. تحقق من `git branch --show-current` (يجب `main`) و`git status` و`git log -3`.
3. شغّل `flutter analyze` و`flutter test`، ثم `./run.sh --no-open` للتحقق من `/api/health` و`build/web/version.json`.
4. أي ميزة جديدة: نفّذها بنفس الأنماط، حدّث الاختبارات والوثائق، أعد البناء إن لزم، commit وpush إلى `origin main` (بدون طباعة التوكن)، ثم اعرض ملخصاً.
