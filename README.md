# Siraaj (سراج)

![Siraaj Banner](assets/images/app_banner.png)

تطبيق إسلامي يومي متكامل مبني بـ Flutter، يعمل على أندرويد، iOS، لينكس، ويندوز، macOS، والويب.

## المزايا
- **يعمل بالكامل بدون إنترنت (أوفلاين)**: القرآن كاملاً + التفسير الميسر + تلاوات محفوظة + الخطوط + الأحاديث والأذكار والأدعية والقصص والمكتبة والتقويم والمواقيت والقبلة — كلها محلية داخل التطبيق.
- **التطبيق يفتح مباشرة بدون تسجيل دخول** — الدخول فقط للوحة التحكم (بدون عرض بيانات دخول على الشاشة)،
  والـ APK الجديد بحجم ~73MB بعد استبدال الأيقونات القديمة بحزمة أيقونات موحّدة خفيفة.
- **حسابات وصلاحيات ولوحة تحكم كاملة**: تسجيل دخول/حساب جديد، حساب مشرف عام افتراضي (`admin` / `admin123`)،
  أي حساب جديد يكون «مستخدم عادي» يشاهد كل المحتوى فقط، والمشرف يدير المستخدمين والأدوار والصلاحيات
  (إنشاء/تعديل/حذف) والمحتوى (إعلانات، أحاديث، أذكار: إضافة/تعديل/حذف) وإعدادات التطبيق.
- **المساعد الذكي الإسلامي**: محادثة عربية تساعدك في أساسيات الإسلام والأذكار والأدعية، مربوطة بموديلات مجانية
  (Groq / Gemini / OpenRouter `:free`) مع محاولة موديل مجاني بدون مفتاح ووضع محلي احتياطي يعمل بدون إنترنت.
- **مواقيت الصلاة والقبلة الحقيقية**: مصدر مشترك للموقع والمواقيت بين الرئيسية وشاشة الصلاة والبوصلة،
  اتجاه قبلة حقيقي بالبوصلة (flutter_compass + حساب المسافة إلى الكعبة)، وتقويم هجري تحت الميلادي.
- القرآن الكريم (قراءة، تلاوات، تفسير، تجويد، فضائل السور، اختبار وتتبع الحفظ).
- مواقيت الصلاة والقبلة والتقويم الهجري.
- الأذكار، الأدعية، الأحاديث، أسماء الله الحسنى، قصص الأنبياء.
- محاسبة النفس، الزكاة، المسبحة الإلكترونية.
- الراديو، البودكاست، المحاضرات، الكتب.
- الوضع الفاتح/الداكن، وواجهة متجاوبة بالكامل مع جميع الشاشات (30 شاشة) من الهواتف الصغيرة 320px وحتى الأجهزة اللوحية والشاشات المكتبية والويب.
- صفحة **تواصل مع المطور** بكل روابط التواصل والبريد والهاتف مع إمكانية النسخ والفتح المباشر.

## المنصات
الإصدار الحالي: **1.9.0+10** — كل المنصات تستخدم نفس الكود المشترك في `lib/`:

| المنصة | مجلد المصدر | مكان النسخة الجاهزة بعد البناء |
|---|---|---|
| Android | `android/` | `releases/Siraaj-1.9.0+10-android-release.apk` و`build/app/outputs/flutter-apk/app-release.apk` |
| iOS | `ios/` | `build/ios/iphoneos/Runner.app` / `build/ios/ipa/*.ipa` |
| Linux | `linux/` | `build/linux/x64/release/bundle/` (تنفيذي `siraaj`) |
| Windows | `windows/` | `build/windows/x64/runner/Release/siraaj.exe` |
| macOS | `macos/` | `build/macos/Build/Products/Release/Siraaj.app` |
| Web | `web/` | `build/web/` |

المعرف الموحد لكل المنصات: `com.siraaj.app`. التفاصيل الكاملة والأذونات وحالة البناء لكل منصة في
[`PLATFORMS.md`](PLATFORMS.md).

## التشغيل والبناء
```bash
flutter pub get
flutter run

# تشغيل نسخة الويب على اللاب (يفتح المتصفح تلقائياً) على http://127.0.0.1:8080
./run.sh              # يشغّل build/web المبنية
./run.sh --build      # يعيد بناء نسخة الويب أولاً ثم يشغّلها
./run.sh --no-open    # تشغيل السيرفر بدون فتح المتصفح
./run.sh --stop       # إيقاف السيرفر المحلي

# البناء لكل منصة
flutter build apk --release        # Android  -> build/app/outputs/flutter-apk/
flutter build ios --release        # iOS      -> build/ios/ (على macOS + Xcode)
flutter build ipa --release        # iOS IPA  -> build/ios/ipa/  (يحتاج macOS + Xcode)
flutter build linux --release      # Linux    -> build/linux/x64/release/bundle/
flutter build windows --release    # Windows  -> build/windows/x64/runner/Release/
flutter build macos --release      # macOS    -> build/macos/Build/Products/Release/
flutter build web --release        # Web      -> build/web/
```

## الاختبارات
```bash
flutter test
flutter analyze
```

## تواصل مع المطور
**مهندس اسلام حمدى** — مطور التطبيق
(صورة المطور معروضة داخل صفحة التواصل من `assets/images/developer.jpg`.)

| القناة | الرابط / البيانات |
|---|---|
| Portfolio | https://islam-portfolio-phi.vercel.app/ |
| GitHub | https://github.com/Islam412 |
| LinkedIn | https://www.linkedin.com/in/islam-hamdy-62a94826b/ |
| Facebook | https://www.facebook.com/people/Islam-Hamdy/pfbid02FXF5z1XE1H55YmmTCX9WxEZLkw34uY44hGGp6n4fFQngG3QEWLjadRYtEBKde6SBl/ |
| Instagram | https://www.instagram.com/islam_hamdy412 |
| WhatsApp / Phone | 01127782279 |
| Email | islam.124.hamdy@gmail.com |

## آخر التغييرات
راجع [`CHANGES.md`](CHANGES.md) للتفاصيل الكاملة لآخر تحديث.
