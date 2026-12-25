# AGENTS — Siraaj App

> إلزامي عند فتح هذا المشروع في opencode: اقرأ `CHANGES.md` أولاً لمعرفة آخر التطورات
> والملفات المحذوفة/المضافة، ثم راجع `README.md` لمعرفة المنصات وأوامر البناء والتواصل.

- الكود المشترك لكل المنصات في `lib/`؛ المنصات: android, ios, linux, windows, macos, web.
- الإصدار الحالي: `1.7.0+8`، والهوية الموحدة: `com.siraaj.app` واسم التطبيق `Siraaj`.
- المساعد الذكي الإسلامي: `lib/features/assistant/` (موديلات مجانية + وضع محلي احتياطي) وroute `/assistant`.
- القبلة والمواقيت: مصدر مشترك `lib/core/providers/prayer_providers.dart` (الرئيسية + الصلاة + القبلة) وتصحيح `qibla_service.dart`؛
  حزمة `flutter_compass` للبوصلة، والتقويم الهجري يظهر تحت الميلادي.
- الأوفلاين: `lib/core/offline/offline_quran_service.dart` + `assets/quran/*.json` + `assets/audio/` (القرآن/التفسير/تلاوات محفوظة).
  الخطوط Amiri محلية مع `GoogleFonts.config.allowRuntimeFetching=false`. البودكاست/المحاضرات/الإذاعة/المكتبة/القصص تعمل محلياً.
  المساعد الذكي مسموح له بالإنترنت (موديلات مجانية قوية) مع وضع محلي عند عدم الاتصال. الإصدارات في `releases/`.
- الحسابات والصلاحيات ولوحة التحكم: `lib/core/auth/` + `lib/core/content/` + `lib/features/auth/` + `lib/features/admin/`.
  التطبيق العادي يفتح بدون دخول؛ الدخول للوحة التحكم فقط (`DashboardGate`). حساب المشرف الافتراضي غير معروض على الشاشة.
  `login_screen.dart` للدخول فقط بدون تسجيل، وأي حساب جديد في لوحة التحكم دوره `user` بصلاحيات مشاهدة فقط.
- أماكن مجلدات المنصات ومخرجات البناء لكل منصة في `PLATFORMS.md`.
- الهوية البصرية: حزمة أيقونات موحّدة في `assets/icons/*.png` (17 قسماً + app_icon + assistant) وصورة `assets/images/app_banner.png` (مطبقة على كل المنصات).
- نسخة الموبايل الجاهزة للتجربة: `releases/Siraaj-1.7.0+8-android-release.apk`.
- صفحة التواصل: `lib/features/contact/contact_screen.dart` (المطور: مهندس اسلام حمدى).
- الواجهات متجاوبة عبر `SliverGridDelegateWithMaxCrossAxisExtent` (لا أعمدة ثابتة للشبكات).
- بعد أي تغيير: حدّث `CHANGES.md` وشغّل `flutter analyze` و`flutter test`.
