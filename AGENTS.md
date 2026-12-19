# AGENTS — Siraaj App

> إلزامي عند فتح هذا المشروع في opencode: اقرأ `CHANGES.md` أولاً لمعرفة آخر التطورات
> والملفات المحذوفة/المضافة، ثم راجع `README.md` لمعرفة المنصات وأوامر البناء والتواصل.

- الكود المشترك لكل المنصات في `lib/`؛ المنصات: android, ios, linux, windows, macos, web.
- الإصدار الحالي: `1.2.0+3`، والهوية الموحدة: `com.siraaj.app` واسم التطبيق `Siraaj`.
- المساعد الذكي الإسلامي: `lib/features/assistant/` (موديلات مجانية + وضع محلي احتياطي) وroute `/assistant`.
- أماكن مجلدات المنصات ومخرجات البناء لكل منصة في `PLATFORMS.md`.
- الهوية البصرية: أيقونة `assets/icons/app_icon.png` وصورة `assets/images/app_banner.png` (مطبقة على كل المنصات).
- نسخة الموبايل الجاهزة للتجربة: `releases/Siraaj-1.2.0+3-android-release.apk`.
- صفحة التواصل: `lib/features/contact/contact_screen.dart` (المطور: مهندس اسلام حمدى).
- الواجهات متجاوبة عبر `SliverGridDelegateWithMaxCrossAxisExtent` (لا أعمدة ثابتة للشبكات).
- بعد أي تغيير: حدّث `CHANGES.md` وشغّل `flutter analyze` و`flutter test`.
