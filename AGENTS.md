# AGENTS — Siraaj App (اقرأ هذا الملف أولاً قبل أي شيء)

> **آخر تحديث:** 2026-12-25 · **الإصدار الحالي:** `1.9.0+10` (جارٍ التحضير للإصدار التالي) · **الفرع:** `feature/siraaj-v2`
> **المشروع النشط:** `/run/media/islam/1C95FAA833129ACA/project/Mopile Application/Fultter/Siraaj-App`
> **تنبيه:** مجلد `../Siraaj-App-backup` نسخة أرشيفية قديمة (`1.2.0+3`) للمرجع فقط — لا تعمل فيه.

## 0. اقرأ بهذا الترتيب
1. `AGENTS.md` (هذا الملف).
2. `docs/ROADMAP.md` — الطلب الكامل للمستخدم + المتطلبات العرضية + المراحل 1..8 + **خطة المرحلة 1 التفصيلية** وحالة الموافقة.
3. `CHANGES.md` — سجل كل التغييرات حتى آخر إصدار.
4. `README.md` و`PLATFORMS.md` — المنصات والبناء والتواصل.
5. ثم افحص `lib/` و`assets/` و`test/` حسب الحاجة.

## 1. حالة سريعة (مهمة لتفادي إعادة العمل)
- التطبيق Flutter إسلامي: `Riverpod + go_router + shared_preferences` (بدون Hive حالياً — أُزيل في 1.7.0).
- المنصات: Android / iOS / Linux / Windows / macOS / Web — الكود المشترك في `lib/` والأصول في `assets/`.
- الهوية: `com.siraaj.app` واسم التطبيق `Siraaj`.
- **مكتمل حتى 1.7.0+8:** أوفلاين كامل (قرآن 114 سورة + تفسير + صوت محفوظ + خطوط Amiri محلية + أحاديث/أذكار/أدعية/قصص/كتب/بودكاست/محاضرات/إذاعة/تقويم/مواقيت/قبلة/زكاة/مسبحة)، مساعد ذكي بموديلات مجانية + وضع محلي، قبلة حقيقية، لوحة تحكم محلية قديمة وحسابات محلية.
- **تم في 2026-12-25 (تحضير 1.8.0+9):**
  - `run.sh` لتشغيل نسخة الويب على اللاب + فتح المتصفح/`--build`/`--stop`.
  - صورة المطور `assets/images/developer.jpg` مستخدمة في `lib/features/contact/contact_screen.dart`.
  - رفع الإصدار إلى `1.8.0+9` (pubspec + `ios/Flutter/Generated.xcconfig`)، بناء APK وWeb، تحديث `releases/` وسطح المكتب وحذف نسخ 1.7.0+8.
  - تحديث `AGENTS.md` + `docs/ROADMAP.md` + `CHANGES.md` + README/PLATFORMS.
  - فرع git جديد `feature/siraaj-v2` مع commits للأساس والتحضيرات.
- **تم في 2026-12-25 (تحديث 1.9.0+10 — Responsive كامل):**
  - إضافة `lib/core/responsive/responsive.dart` (أدوات Responsive + `CenteredContent` + `ResponsiveAppBarTitle` + `ResponsiveSheetBody`).
  - تحديث كل شاشات التطبيق (30 شاشة) لتعمل من 320px حتى الشاشات العريضة بدون overflow: عناوين متجاوبة، تبويبات/شرائح قابلة للتمرير، شبكات متكيفة، Sheets قابلة للتمرير ومحدودة، حوارات بعرض مقيّد، وتمركز المحتوى.
  - رفع الإصدار إلى `1.9.0+10` (pubspec + `ios/Flutter/Generated.xcconfig`)، إعادة بناء APK وWeb، تحديث `releases/` وسطح المكتب وحذف كل نسخ 1.8.0+9.
  - `flutter analyze`: 0 errors؛ `flutter test`: 10/10 ناجحة؛ إعادة تشغيل خادم اللاب عبر `./run.sh` والتحقق من `version.json` = 1.9.0 / build 10.
- **طلب المستخدم الحالي (2026-12-25 — جارٍ التنفيذ، يتقدم على قاعدة المرحلة الواحدة):**
  - تشغيل المساعد الذكي والتحكم في التطبيق (فتح الأقسام، الثيم، الأذان، إضافة تذكيرات) + إدخال صوتي.
  - حساب أدمن صلاحيات كاملة: `islam@gmail.com` / username `super` / password `super` (هاش+salt في `auth_service.dart`).
  - مزامنة كل الأجهزة حسب صلاحيات الحساب (سيرفر مزامنة محلي `tools/sync_server.py` + عميل `lib/core/sync/` + طابور تعديلات).
  - الأذان + الصلاة على النبي + أذكار مخصصة بتذكيرات متكررة وأصوات متنوعة (`lib/features/reminders/` + `lib/core/notifications/notification_service.dart` + أصول صوتية في `assets/audio/adhan|tones` و`android/app/src/main/res/raw`).
  - إعادة بناء Android + iOS (iOS يحتاج macOS)، حذف الإصدارات القديمة، تشغيل خادم اللاب، تحديث `AGENTS.md` أول كل شات.
  - **الحالة:** جارٍ ربط المزامنة بالواجهة/دورة حياة التطبيق، إعدادات المنصات للإشعارات، واجهة التذكيرات، اختبارات، ثم رفع الإصدار والبناء والإصدار الجديد.
  - **قاعدة المرحلة الواحدة معلّقة مؤقتاً** لحين إتمام هذا الطلب المباشر.
- **التالي:** إكمال الربط والاختبارات وبناء الإصدار الجديد ثم الالتزام بـ git واعرض الملخص.

## 2. قواعد العمل الإلزامية (من طلب التطوير الجديد)
- نفّذ **مرحلة واحدة فقط** ثم قف، واعرض ملخصاً وخطوات التجربة، وانتظر الموافقة.
- قبل المرحلة 1 اعرض خطة (البنية، الجداول، الملفات) وانتظر الموافقة — الخطة جاهزة في `docs/ROADMAP.md` قسم 4.
- اعمل على git branch جديد (الحالي: `feature/siraaj-v2`) واعمل commit بعد كل مرحلة.
- لا تحذف أي ميزة موجودة، ولا تعمل rewrite كامل.
- بعد كل مرحلة: شغّل `flutter analyze` و`flutter test` وحدّث `CHANGES.md`.
- لا تكتب مفاتيح أو كلمات سر في الكود (لا `service_role` في التطبيق نهائياً).
- لا تختلق روابط أو محتوى ديني (آيات/أحاديث/فتاوى/أذكار). لو المصدر ناقص اسأل المستخدم.
- كل شيء يجب أن يعمل لو Supabase غير مضبوط.

## 3. المتطلبات العرضية (ملخص — التفاصيل في `docs/ROADMAP.md` قسم 2)
- **Supabase هو المصدر الرسمي للمحتوى والإعدادات:** مزامنة عند الفتح/الرجوع من الخلفية/عودة الإنترنت/سحب للتحديث + Realtime؛ أوفلاين بآخر نسخة + طابور تعديلات؛ incremental بـ `updated_at`/version + soft delete؛ RLS قراءة عامة للمنشور فقط والمسودات مخفية؛ عدم مسح تخصيص المستخدم؛ تحديث/حذف الملفات المحملة؛ `min_version`/`latest_version` لتنبيه التحديث؛ اختبار جهازين.
- **أوفلاين كامل:** كل الشاشات تعمل في الطيران؛ كل النصوص/الصور/الأيقونات/الخطوط مضمّنة؛ تحميل الكل + تحميل تلقائي Wi-Fi مع الحجم؛ المستخدم يبقى مسجلاً offline؛ طابور تعديلات offline مع تحقق السيرفر من الصلاحيات ومعالجة التعارض (إنشاء الحسابات يحتاج إنترنت)؛ رسائل واضحة + بديل محلي للراديو/البث/YouTube/المساعد السحابي؛ Web PWA + service worker.
- **المراحل:** (1) أساس البيانات Offline-first، (2) حسابات وصلاحيات (`super_admin/admin/editor/user` + أدوار مخصصة + Permissions Matrix + RLS + Edge Function لإنشاء الحسابات + أول super_admin بخطوة موثقة بدون كلمة سر افتراضية)، (3) لوحة `/admin` + CRUD + ترتيب + إعدادات + audit log + Branding (`branding.edit`) + script لتوليد الأيقونة وnative splash، (4) الميديا (رفع/روابط/PDF/YouTube + validation/تقدم/إلغاء/إعادة + تحميل offline)، (5) تحقق الأوفلاين (114 سورة/6236 آية...)، (6) تخصيص واجهة لكل مستخدم، (7) Design system في `lib/core/theme` وتحسين الشاشات (البدء بالرئيسية وقارئ القرآن وعرضهما قبل الباقي)، (8) اختبارات وتوثيق وشرح Supabase وتقليل حجم APK.

## 4. البنية الحالية المهمة
- `lib/main.dart`: نقطة الدخول (`GoogleFonts.config.allowRuntimeFetching = false`).
- `lib/core/router/app_router.dart`: المسارات (منها `/assistant`, `/dashboard`).
- `lib/core/theme/*`: الثيم والخطوط (Amiri).
- `lib/core/offline/offline_quran_service.dart` + `assets/quran/quran_uthmani.json` + `assets/quran/tafsir_muyassar.json` + `assets/audio/` (تلاوات محفوظة).
- `lib/core/providers/prayer_providers.dart` + `lib/features/qibla/services/qibla_service.dart`: مصدر مشترك للموقع/المواقيت/القبلة.
- `lib/core/auth/*` + `lib/core/content/*` + `lib/features/auth/` + `lib/features/admin/screens/admin_dashboard_screen.dart`: نظام الحسابات المحلي القديم ولوحة التحكم (سيُطوّر في المرحلتين 2 و3 مع الحفاظ على عدم كسر التطبيق).
- `lib/features/assistant/services/islamic_ai_service.dart`: سلسلة الموديلات المجانية + dynamic cooldown + وضع محلي.
- `lib/features/contact/contact_screen.dart`: صفحة التواصل وبها صورة المطور `assets/images/developer.jpg` (المطور: مهندس اسلام حمدى).
- `lib/features/*/data/*_data.dart`: المحتوى الحالي hardcoded (المرحلة 1 ستنقله إلى seed).
- الأصول: `assets/icons/*` (17 أيقونة + app_icon + assistant)، `assets/images/app_banner.png`، `assets/fonts/Amiri-*.ttf`.
- الواجهات متجاوبة عبر `SliverGridDelegateWithMaxCrossAxisExtent` (لا أعمدة ثابتة للشبكات) + `lib/core/responsive/responsive.dart` (`Responsive`, `CenteredContent`, `ResponsiveAppBarTitle`, `ResponsiveSheetBody`) في كل الشاشات.
- الاختبارات الحالية: `test/auth_content_test.dart`, `test/offline_test.dart`, `test/qibla_prayer_test.dart`, `test/widget_test.dart` (10 اختبارات ناجحة).
- **ملاحظة:** `flutter analyze` يعطي 0 errors لكن به warnings/infos قديمة (deprecated `withOpacity`/Material deprecation) — لا تكسر بسببها؛ المطلوب 0 أخطاء compile.

## 5. التشغيل والبناء والاختبار
**البيئة (Linux):**
```bash
export JAVA_HOME=/home/islam/.cache/siraaj-jdk17
export ANDROID_HOME=/home/islam/Android/Sdk
export PATH="/home/islam/development/flutter/bin:$JAVA_HOME/bin:$PATH"
```
**تشغيل اللاب (Web):**
```bash
cd "/run/media/islam/1C95FAA833129ACA/project/Mopile Application/Fultter/Siraaj-App"
./run.sh                 # يشغّل build/web على http://127.0.0.1:8080 ويفتح المتصفح
./run.sh --build         # يعيد بناء web ثم يشغّل
./run.sh --stop          # يوقف السيرفر
```
- خادم الويب يديره `run.sh` عبر `python3 -m http.server 8080 --bind 127.0.0.1 --directory build/web` (PID في `.run.pid` والسجل في `.run.log`).
**الاختبارات:**
```bash
flutter pub get
flutter analyze          # يجب 0 errors
flutter test             # كل الاختبارات ناجحة
```
**البناء:**
```bash
flutter build apk --release    # -> build/app/outputs/flutter-apk/app-release.apk
flutter build web --release    # -> build/web/
```
- **iOS:** الإعدادات محدثة (`pubspec.yaml` = `1.9.0+10`, Info.plist يستخدم `FLUTTER_BUILD_NAME/NUMBER`)، لكن البناء الفعلي يحتاج macOS + Xcode (`flutter build ipa --release`) — غير متاح على Linux. نفس الشيء لـ macOS. Windows يحتاج Windows + VS Build Tools. Linux desktop يحتاج clang/cmake/ninja/pkg-config/GTK3.

## 6. الإصدارات والنسخ
- الإصدار الحالي: **`1.9.0+10`** (versionName `1.9.0` / versionCode `10`).
- `releases/`:
  - `Siraaj-1.9.0+10-android-release.apk` (~76.2MB، SHA-256: `2a78f964eb4fdc88931555c44c7d69ca31dbe8df2ae774d3813cdb070cdb4d3e`).
  - `Siraaj-1.9.0+10-web.zip` (~31MB، SHA-256: `7a8127f57442305676f4acd20ea291172429c269780d01616fcd496e7fd24adc`).
  - `Siraaj-1.9.0+10-source.zip` (~18MB، SHA-256: `fc4b9a058cbcffa0ac8ce7506178527e51cd9baa0a4f2c05774983acdf0b5b96`).
  - `README.md` بتفاصيل كل ملف.
- نسخة سطح المكتب: `/home/islam/Desktop/Siraaj-1.9.0+10-android-release.apk` (كل النسخ القديمة بما فيها 1.8.0+9 محذوفة).
- بعد اي إصدار جديد: احذف النسخ القديمة من `releases/` وسطح المكتب، وحدّث `releases/README.md` و`README.md` و`PLATFORMS.md` و`CHANGES.md` بـ SHA الجديد.

## 7. قرارات ومعلومات مهمة
- المساعد الذكي مسموح له بالإنترنت: مفاتيح مجانية اختيارية (Gemini 2.5 Flash / Groq Llama 3.3 70B / OpenRouter `openrouter/free`)، وبدون مفتاح LLM7 `gpt-oss:20b` ثم Pollinations (`openai-fast` / GPT-6 Luna) مع dynamic cooldown ووضع محلي احتياطي. لا مفاتيح مكتوبة في الكود.
- الحساب المحلي القديم: `admin` / `admin123` (يُستبدل في المرحلة 2 بخطوة إعداد موثقة بدون كلمة سر افتراضية؛ لا تعرض بيانات دخول على الشاشة).
- صورة المطور: `assets/images/developer.jpg` (نسخة من صورة المطور الموجودة في مشروع `canadian_institute_app/assets/images/islam_hamdy.jpg`)؛ إن أرسل المستخدم صورة أحدث استبدلها بنفس الاسم.
- `Siraaj-App-backup/AGENTS.md` يشير إلى هذا المشروع النشط.
- تفاصيل خطة المرحلة 1 (Drift، الجداول، الملفات، معايير القبول) في `docs/ROADMAP.md` — **لا تبدأ التنفيذ قبل موافقة المستخدم**.

## 8. عند إعادة فتح الجلسة / الاستئناف
1. اقرأ هذا الملف و`docs/ROADMAP.md` (قسم الحالة + خطة المرحلة 1).
2. تحقق من `git branch --show-current` (يجب `feature/siraaj-v2`) و`git status`.
3. إن وافق المستخدم على المرحلة 1: نفّذ نطاقها فقط، شغّل analyze/test، ابنِ APK/Web، حدّث `CHANGES.md` و`releases/`، اعمل commit، واعرض الملخص وخطوات التجربة ثم توقف.
4. لا تنتقل لمرحلة تالية إلا بموافقة جديدة من المستخدم.
