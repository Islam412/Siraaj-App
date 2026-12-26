# ROADMAP — Siraaj App (خطة التطوير الكاملة + حالة الموافقة)

> آخر تحديث: 2026-12-25
> المشروع النشط: `Siraaj-App/` — الإصدار `1.9.0+10` — الفرع `feature/siraaj-v2`
> مجلد `Siraaj-App-backup/` نسخة أرشيفية قديمة (`1.2.0+3`) للمرجع فقط.

---

## 0. الحالة الحالية

### تم إنجازه قبل خطة التطوير (حتى 1.7.0+8)
- تطبيق Flutter شامل: `Riverpod + go_router + shared_preferences` (بدون Hive حالياً — أُزيل في 1.7.0).
- وضع أوفلاين كامل للقرآن والتفسير والصوت والخطوط والأحاديث والأذكار والأدعية والقصص والمكتبة والبودكاست والمحاضرات والإذاعة والتقويم والمواقيت والقبلة والزكاة والمسبحة.
- لوحة تحكم محلية قديمة (`/dashboard`) وحسابات محلية (SharedPreferences) وصلاحيات مبدئية.
- المساعد الذكي بموديلات مجانية اختيارية + بدون مفتاح + وضع محلي.
- إصدارات Android APK وWeb في `releases/`.

### تم إنجازه في 2026-12-25 (تحضير قبل المرحلة 1 — الإصدار `1.8.0+9`)
- تحديث `AGENTS.md` و`docs/ROADMAP.md` بكل السياق والقواعد لتفادي إعادة العمل عند فتح الجلسة من جديد.
- إنشاء `run.sh` لتشغيل نسخة الويب على اللاب (`http://127.0.0.1:8080`) وفتح المتصفح/إعادة البناء/الإيقاف.
- إضافة صورة المطور إلى `assets/images/developer.jpg` واستخدامها في صفحة التواصل.
- رفع الإصدار إلى `1.8.0+9` (Android + iOS) وإعادة بناء APK وWeb وتحديث `releases/` وحذف النسخ القديمة.
- إنشاء فرع git جديد `feature/siraaj-v2` وcommit للأساس القديم ثم commit للتحضيرات.

### تم إنجازه في 2026-12-25 (تحديث `1.9.0+10` — Responsive كامل)
- إضافة `lib/core/responsive/responsive.dart` وتحديث 30 شاشة لدعم 320px حتى الشاشات العريضة بدون overflow.
- رفع الإصدار إلى `1.9.0+10` وبناء APK وWeb وتحديث `releases/` وسطح المكتب وحذف نسخ `1.8.0+9`.
- `flutter analyze`: 0 errors؛ `flutter test`: 10/10 ناجحة؛ خادم اللاب يعمل عبر `./run.sh`.

### التالي
- **المرحلة 1 (أساس البيانات Offline-first)**: الخطة التفصيلية أدناه — **بانتظار موافقة المستخدم قبل بدء كتابة الكود**.
- بعد موافقة المستخدم على المرحلة 1 فقط، تُنفّذ ثم تتوقف وتعرض الملخص وخطوات التجربة وتنتظر الموافقة قبل المرحلة 2.

---

## 1. القواعد الإلزامية (من طلب المستخدم)

- نفّذ **مرحلة واحدة فقط** ثم قف، واعرض ملخصاً وخطوات التجربة، وانتظر الموافقة.
- قبل المرحلة 1 اعرض خطة (البنية، الجداول، الملفات) وانتظر الموافقة.
- اعمل على git branch جديد (تم: `feature/siraaj-v2`)، وcommit بعد كل مرحلة.
- لا تحذف أي ميزة موجودة، ولا تعمل rewrite كامل.
- بعد كل مرحلة: شغّل `flutter analyze` و`flutter test` وحدّث `CHANGES.md`.
- لا تكتب مفاتيح أو كلمات سر في الكود.
- لا تختلق روابط أو محتوى ديني (آيات، أحاديث، فتاوى، أذكار). لو المصدر ناقص اسأل المستخدم.
- كل شيء يجب أن يعمل لو Supabase غير مضبوط.

---

## 2. المتطلبات العرضية الملزمة لكل المراحل

### أ) المزامنة مع Supabase (المصدر الرسمي للمحتوى والإعدادات)
- يشمل: المحتوى (إضافة/تعديل/حذف/نشر)، إظهار وترتيب الأقسام، الإعلانات، الأدوار والصلاحيات، تعطيل الحسابات.
- المزامنة عند: فتح التطبيق، الرجوع من الخلفية، عودة الإنترنت، السحب للتحديث (Pull-to-refresh).
- Realtime: التغييرات تظهر فوراً أثناء فتح التطبيق واتصاله.
- الجهاز غير المتصل يعمل بآخر نسخة محفوظة ويستلم التغييرات عند أول اتصال.
- مزامنة incremental عبر `updated_at`/رقم إصدار + حذف soft delete (`deleted_at`) حتى يصل الحذف للأجهزة.
- المحتوى المنشور يصل للزوار بدون تسجيل دخول (RLS للقراءة فقط للمنشور)، والمسودات مخفية عنهم.
- تخصيص المستخدم لواجهته لا يمسحه المزامنة.
- الملفات المحملة على الجهاز تتحدث عند تغيرها وتُحذف عند حذفها من الأدمن.
- `min_version` و`latest_version` في الإعدادات لتنبيه تحديث التطبيق.
- اختبار بجهازين: تعديل من الأول يظهر على الثاني متصلاً وبعد عودته من offline.

### ب) العمل الكامل بدون إنترنت
- كل الشاشات تفتح وتعمل في وضع الطيران بدون شاشة فارغة أو تحميل بلا نهاية.
- كل النصوص والصور والأيقونات والخطوط الأساسية مضمّنة من أول تشغيل.
- محتوى الأدمن الجديد يُحفظ تلقائياً عند المزامنة.
- الصوت/الفيديو/الكتب: زر «تحميل الكل» لكل قسم + خيار تحميل تلقائي على Wi-Fi + عرض الحجم.
- المستخدم المسجَّل يظل مسجلاً offline.
- تعديلات المستخدم والأدمن offline (مفضلة، تقدم، تخصيص، محتوى) تُحفظ في قائمة انتظار وتُرفع عند الاتصال مع تحقق السيرفر من الصلاحيات ومعالجة التعارض. إنشاء الحسابات يحتاج إنترنت.
- ما لا يعمل offline (الراديو، البث المباشر، YouTube، المساعد السحابي) يعرض رسالة واضحة وبديلاً محلياً إن وجد.
- Web: PWA مع service worker.

---

## 3. المراحل (8 مراحل)

### المرحلة 1: أساس البيانات (Offline-first) — بانتظار الموافقة
- طبقة Repository بين الشاشات والبيانات.
- قاعدة بيانات محلية (Drift أو Hive مع دعم Web — التوصية: Drift).
- نقل محتوى `*_data.dart` إلى seed يتحمل أول تشغيل مع migrations.
- طبقة مزامنة Supabase (Auth + Postgres + Storage) تعمل حتى لو Supabase غير مضبوط.
- التفاصيل الكاملة في القسم 4 أدناه.

### المرحلة 2: الحسابات والصلاحيات
- أدوار: `super_admin`, `admin`, `editor`, `user` + أدوار مخصصة.
- صلاحيات لكل قسم: `view / create / edit / delete / publish` + إدارة المستخدمين والأدوار.
- الأدمن ينشئ الحسابات ويعطلها ويغير أدوارها.
- الصلاحيات تُفرض على السيرفر بـ RLS وليس بإخفاء الأزرار.
- إنشاء الحسابات عبر Edge Function بدون `service_role` في التطبيق.
- أول `super_admin` يُنشأ بخطوة إعداد موثقة بدون كلمة سر افتراضية.
- التطبيق يعمل للزائر بدون تسجيل دخول.
- شاشة Permissions Matrix في الداش بورد: الصفوف أقسام والأعمدة عرض/إضافة/تعديل/حذف/نشر مع checkboxes و«تحديد الكل» للصف/العمود.
- أقسام المصفوفة: الكتب، المحاضرات، البودكاست، الراديو، القصص، الأدعية، الأذكار، الأحاديث، الرئيسية والإعدادات، هوية التطبيق، الإعلانات، المستخدمين، الأدوار، سجل العمليات.
- الأدمن ينشئ/ينسخ/يعدل/يحذف دوراً ويعطيه للمستخدمين + استثناء صلاحية لمستخدم بعينه (سماح/منع).
- كل مستخدم يرى الأقسام والأزرار المسموحة فقط؛ من ليس له صلاحية لا يدخل `/admin`.
- لا أحد يمنح صلاحية ليست عنده؛ لا يعدل حساب `super_admin` أو دوره إلا `super_admin`؛ لا يمكن حذف/تعطيل آخر `super_admin`.
- جداول: `roles`, `permissions`, `role_permissions`, `user_roles`, `user_permissions` + RLS.
- كل تغيير صلاحيات يُسجل ويُطبق على الأجهزة المتصلة فوراً.
- اختبارات تثبت رفض السيرفر لأي عملية بدون صلاحية (RLS).

### المرحلة 3: لوحة التحكم (`/admin`)
- متجاوبة (sidebar ديسكتوب / drawer موبايل)، RTL، ومحمية بـ route guard.
- إحصائيات + إدارة المستخدمين والأدوار.
- CRUD لكل أقسام المحتوى: الكتب، المحاضرات، البودكاست، الراديو، القصص، الأدعية، الأذكار، الأحاديث — بحث/تصنيفات/مسودة/منشور.
- إظهار/إخفاء وترتيب أقسام الرئيسية + إعدادات عامة + إعلانات داخلية.
- نصوص القرآن للقراءة فقط.
- سجل عمليات الأدمن (Audit log).
- Branding من الداش بورد بصلاحية `branding.edit`:
  - اسم التطبيق الظاهر، اللوجو، البانر، صورة الترحيب، خلفية كارت الصلاة، أيقونات وأسماء وصور كل الأقسام، الأغلفة، النصوص الثابتة، بيانات صفحة التواصل.
  - رفع صورة أو رابط + قص وتغيير حجم ومعاينة + زر استعادة الأصلي.
  - تُخزن على الجهاز لتظهر offline مع fallback للأصول المضمنة.
  - أيقونة التطبيق واسمه على شاشة الجهاز وnative splash لا تتغير عن بعد: script يولّدها لكل المنصات من صورة واسم واحد (`flutter_launcher_icons` و`flutter_native_splash`) وتصل مع إصدار جديد، مع توضيح ذلك في الداش بورد.
  - لا يتغير المعرف `com.siraaj.app`.

### المرحلة 4: الميديا
- الفيديو والصوت: رابط أو رفع ملف من الجهاز.
- الكتب: رابط PDF أو رفع ملف.
- Validation للنوع والحجم + شريط تقدم + إلغاء وإعادة محاولة.
- زر «تحميل للاستخدام بدون إنترنت» للملفات المباشرة + إدارة المساحة والحذف.
- روابط YouTube تعمل online فقط (لا تُنزَّل) مع توضيح في الواجهة.
- على Web تعامل مع اختلاف نظام الملفات.

### المرحلة 5: العمل بدون إنترنت (تحقق واختبارات)
- القرآن والتفسير الميسر والأذكار والأدعية والأحاديث والمواقيت والقبلة والمسبحة والزكاة والتقويم تعمل في وضع الطيران من أول تشغيل.
- مصدر بيانات قرآن وتفسير موثوق ومرخص + التحقق من 114 سورة و6236 آية.
- الخطوط مضمّنة.
- التلاوات: تحميل اختياري بالسورة والقارئ.
- الراديو/البث المباشر/المساعد السحابي تحتاج إنترنت: رسالة واضحة + الوضع المحلي للمساعد.

### المرحلة 6: تخصيص الواجهة لكل مستخدم
- شاشة «المظهر» لكل مستخدم وللزائر مع معاينة حية قبل الحفظ.
- ألوان: ثيمات جاهزة + اختيار حر (أساسي/ثانوي/خلفية/كروت/نص) + تنبيه التباين الضعيف.
- الوضع: فاتح / داكن / أسود AMOLED / تلقائي.
- خطوط عربية مضمنة (Cairo وTajawal وAmiri) + حجم ووزن وتباعد + خط وحجم مستقل للقرآن.
- الشكل: استدارة الحواف، شكل الكروت (مسطح/ظل/إطار)، حجم الأيقونات، الكثافة (مريح/مضغوط).
- الخلفية: لون أو تدرج أو نقشة إسلامية أو صورة من الجهاز.
- الرئيسية: ترتيب/إخفاء الأقسام بالسحب، grid أو list، عدد الأعمدة، اختصارات مفضلة.
- الحركة: تشغيل/تقليل الأنيميشن.
- حفظ أكثر من ثيم شخصي باسم + تصدير/استيراد + استعادة الافتراضي.
- تطبيق فوري على كل الشاشات بدون ألوان/خطوط hardcoded.
- حفظ محلي offline + تزامن مع حساب المستخدم فقط + الأدمن يحدد الافتراضي ومستخدم له الأولوية + القسم المخفي من الأدمن لا يظهر.

### المرحلة 7: التصميم (Design System)
- Design system في `lib/core/theme` (ألوان، مسافات، radius، typography) بالهوية الحالية: أزرق وذهبي.
- مكونات مشتركة: cards/buttons/inputs + حالات loading/empty/error.
- تحسين كل شاشة شاشة: تجاوب، تباين، RTL، animations خفيفة.
- البدء بالرئيسية وشاشة قراءة القرآن وعرضهما على المستخدم قبل الباقي.

### المرحلة 8: الجودة
- Unit/widget tests للصلاحيات والمزامنة والتخزين.
- اختبار وضع الطيران وأداء القوائم وتقليل حجم APK.
- تحديث التوثيق + شرح إعداد Supabase خطوة بخطوة.

---

## 4. خطة المرحلة 1 التفصيلية (Offline-first Data Foundation)

### 4.1 الاختيار التقني: Drift (SQLite) — لماذا؟
- **التوصية: Drift**:
  - قاعدة علائقية كاملة (جداول/علاقات/فهارس/استعلامات فرز وبحث) تناسب 8+ أقسام محتوى + الأدوار والصلاحيات والـ audit log لاحقاً.
  - Migrations مُدارة (`schemaVersion` + `MigrationStrategy`) تلبي طلب نقل `*_data.dart` إلى seed مع migrations.
  - دعم كامل للمنصات: Android/iOS/desktop عبر `sqlite3`، وWeb عبر `sqlite3.wasm` + `drift_worker.js` (IndexedDB) — يُستضاف الملفان في `web/`.
  - Streams/Reactive queries تناسب Riverpod وتحديث الواجهة فوراً بعد المزامنة.
- **بديل مرفوض: Hive**: key-value بدون استعلامات علائقية/فهارس مركبة/joins؛ سيصعّب المصفوفة والصلاحيات وترتيب المحتوى والبحث. كما أن Hive أُزيل سابقاً من المشروع.
- مخاطر: إعداد Drift على الويب يحتاج ملفات WASM؛ سيتم التحقق من `flutter build web --release` مبكراً في أول commit للمرحلة. إن ظهر تعارض مع إصدار Flutter الحالي (3.50.3) نستخدم إعداد `WasmDatabase` الصحيح أو نعود لتخزين Web بديل مع الإبقاء على نفس واجهة Repository (قرار موثق).

### 4.2 البنية المعمارية
```
الشاشات الحالية (بدون حذف أي ميزة)
        │
        ▼
Riverpod Providers (جديدة/موسّعة)
        │
        ▼
Repositories (طبقة واحدة للوصول للبيانات)
 ├── ContentRepository   (sections, books, lectures, podcasts, radio, stories, duas, adhkar, hadith, asma_allah, announcements, app_settings, contact)
 ├── QuranRepository     (غلاف حول OfflineQuranService والأصول الحالية — بدون تكرار النص في DB)
 └── UserStateRepository (هيكل محلي للمفضلة/التقدم لاحقاً — لا يكسر الحالي)
        │
        ▼
AppDatabase (Drift/SQLite)  ◄── SeedLoader (assets/seeds/v1/*.json — أول تشغيل + migrations)
        │
        ▼ (فقط إذا Supabase مضبوط)
SyncEngine (Supabase PostgREST + Realtime + Storage لاحقاً)
 ├── pull incremental (updated_at > cursor)
 ├── soft-delete tombstones (deleted_at)
 ├── sync_outbox (طابور تعديلات offline — هيكل جاهز، يُفعّل مع الصلاحيات في المرحلة 2)
 └── SyncState (idle/syncing/offline/error + lastSyncedAt)
```
- **Supabase اختياري تماماً**: `AppConfig.isSupabaseConfigured` يعتمد على `String.fromEnvironment('SUPABASE_URL')` و`SUPABASE_ANON_KEY` (لا مفاتيح في الكود). لو غير مضبوط: `SyncEngine` no-op بالكامل والتطبيق يعمل من الـ seed المحلي.
- **Supabase Auth**: جدول/تهيئة العميل جاهزة في المرحلة 2، وفي المرحلة 1 نضيف `supabase_flutter` أو عميل REST خفيف؟ القرار: نضيف `supabase_flutter` (يدعم Auth + Realtime + Storage + PostgREST ويحتاج تهيئة آمنة عند غياب المفاتيح) مع تغليفه في `SyncClient` حتى لا يلمس الشاشات. لو أثر على حجم APK/بناء Web يُقاس ويُوثق.
- **Seed**: استخراج نصوص البيانات الحالية كما هي حرفياً من `*_data.dart` إلى JSON في `assets/seeds/v1/` (بدون اختراع أي محتوى). عند أول تشغيل تُكتب داخل Drift بمعرفات ثابتة (slug/uuid ثابت) و`updated_at` ثابت + `is_published=1`. لا يُعاد الكتابة فوق تعديلات الأدمن/المزامنة. يُسجَّل `seed_version` في `app_meta`؛ عند زيادة إصدار الـ seed تُنفّذ migrations/تحديثات إضافية فقط.
- **Quran/Tafsir**: يبقيان في `assets/quran/*.json` (للحجم والأداء) بدون نسخها في SQLite؛ `QuranRepository` يغلّف `OfflineQuranService` والاختبارات الحالية تتحقق من 114 سورة و6236 آية.

### 4.3 جداول قاعدة البيانات المحلية (Drift) — الإصدار 1
أعمدة مشتركة لكل جداول المحتوى (SyncColumns):
`id TEXT PK`, `created_at INTEGER`, `updated_at INTEGER` (UTC ms), `deleted_at INTEGER NULL`, `is_published INTEGER` (0/1), `sort_order INTEGER`, `version INTEGER DEFAULT 1`, `local_dirty INTEGER DEFAULT 0`, `extra_json TEXT NULL`.

| الجدول | الحقول الأساسية | ملاحظات |
|---|---|---|
| `app_meta` | `key PK`, `value` | `schema_version`, `seed_version`, `supabase_last_sync_*` |
| `sections` | `key PK`, `title`, `subtitle`, `icon_path`, `image_url`, `route`, `is_visible`, `sort_order` | ترتيب/إظهار أقسام الرئيسية |
| `books` | `title`, `author`, `description`, `category`, `cover_url`, `file_url`, `pages_count` | من `book_data.dart` |
| `lectures` | `title`, `speaker`, `description`, `category`, `audio_url`, `video_url`, `duration_text` | من `lecture_data.dart` |
| `podcasts` | `title`, `host`, `description`, `category`, `audio_url`, `cover_url` | من `podcast_data.dart` |
| `radio_stations` | `name`, `description`, `category`, `stream_url`, `logo_url`, `is_offline_available` | من `radio_data.dart` |
| `stories` | `title`, `summary`, `body`, `category`, `image_url` | من `stories_data.dart` |
| `duas` | `title`, `text`, `category`, `source`, `repeat_count` | من `dua_data.dart` |
| `adhkar_categories` | `title`, `description`, `icon`, `color_value` | تصنيفات الأذكار |
| `adhkar_items` | `category_id FK`, `text`, `count`, `virtue`, `reference` | من `azkar_data.dart` |
| `hadiths` | `collection`, `title`, `text`, `narrator`, `grade`, `explanation` | من `hadith_data.dart` |
| `asma_allah` | `name`, `meaning`, `explanation` | من `asma_allah_data.dart` |
| `announcements` | `title`, `body`, `image_url`, `is_active`, `starts_at`, `ends_at` | إعلانات داخلية |
| `app_settings` | `key PK`, `value_json`, `updated_at` | عام + `min_version`/`latest_version` |
| `contact_info` | `key PK`, `value` | بيانات صفحة التواصل (بدون كسر الحالي) |
| `sync_state` | `table_name PK`, `last_synced_at`, `cursor` | تتبع incremental |
| `sync_outbox` | `id PK`, `entity`, `entity_id`, `op`, `payload_json`, `base_updated_at`, `attempts`, `last_error`, `status`, `created_at` | طابور offline (يُستخدم في المرحلة 2+) |

**جداول تُضاف في مراحل لاحقة (مخططة الآن ولا تُنشأ في المرحلة 1):**
- المرحلة 2: `profiles`, `roles`, `permissions`, `role_permissions`, `user_roles`, `user_permissions`, `audit_logs`.
- المرحلة 3: `branding_assets`, `sections`/`app_settings` extensions.
- المرحلة 4: `media_files`, `downloads`.
- المرحلة 6: `user_themes`, `user_preferences` (محلية + مزامنة).

### 4.4 مخطط Supabase (Postgres) — المرحلة 1
ملف `supabase/migrations/0001_init.sql` يحتوي:
- نفس جداول المحتوى أعلاه بأعمدة مطابقة (`id text primary key`, `created_at timestamptz default now()`, `updated_at timestamptz default now()`, `deleted_at timestamptz null`, `is_published boolean default false`, `sort_order int default 0`, `version int default 1`).
- Trigger `set_updated_at()` يحدّث `updated_at` ويزيد `version` عند أي UPDATE.
- RLS مفعّل على كل الجداول:
  - `SELECT` لـ `anon, authenticated`: فقط `is_published = true AND deleted_at IS NULL` (المحتوى المنشور فقط).
  - `app_settings` و`sections`/`contact_info`: قراءة عامة للقيم العامة فقط (لا أسرار).
  - لا توجد سياسات INSERT/UPDATE/DELETE لغير الأدمن في المرحلة 1؛ سياسات الأدوار تُضاف في المرحلة 2.
- Seed SQL اختياري في `supabase/seed.sql` مشتق من نفس JSON seed (لإعداد Supabase مباشرة) — بدون بيانات دينية مختلقة.
- `supabase/README.md`: خطوات إعداد مختصرة (إنشاء مشروع، تشغيل migration، وضع `SUPABASE_URL`/`SUPABASE_ANON_KEY` عبر `--dart-define` أو `env.json` غير متتبع في git).
- **لا يوجد `service_role` key في التطبيق نهائياً**.

### 4.5 المزامنة في المرحلة 1
- `SyncTriggers`: عند فتح التطبيق (`init`)، الرجوع من الخلفية (`AppLifecycleState.resumed`)، عودة الإنترنت (connectivity)، والسحب للتحديث (يُربط بالشاشات عبر `refreshIndicator`/hook موجود).
- Pull incremental لكل جدول: `SELECT * WHERE updated_at > last_synced_at ORDER BY updated_at ASC` بدفعات، ثم upsert محلي (بما فيه `deleted_at` كـ tombstone)، ثم تحديث `sync_state.last_synced_at`. الاستعلامات المحلية للواجهة تستبعد `deleted_at IS NOT NULL`.
- Realtime: الاشتراك في تغييرات الجداول أثناء foreground (يعتمد على RLS لإخفاء المسودات) وتطبيق نفس منطق upsert عند وصول الحدث.
- Push (طابور `sync_outbox`): الهيكل والـ API جاهزان، لكن التطبيق الفعلي للتعديلات يتم في المرحلة 2/3 بعد وجود المصادقة والصلاحيات؛ في المرحلة 1 لا توجد تعديلات محتوى من المستخدم.
- `UpdatePolicy`: قراءة `min_version`/`latest_version` من `app_settings` مع cache محلي وقيم افتراضية؛ عرض تنبيه بسيط عند وجود إصدار أحدث (بدون إجبار).
- `SyncStatus` Provider لعرض حالة المزامنة (اختياري/خفيف في الإعدادات).

### 4.6 الملفات المطلوب إضافتها/تعديلها في المرحلة 1
**جديدة:**
- `lib/core/data/config/app_config.dart` — قراءة `SUPABASE_URL`/`SUPABASE_ANON_KEY` من `dart-define` + `isSupabaseConfigured`.
- `lib/core/data/db/app_database.dart` — Drift DB + الجداول + `schemaVersion=1` + `MigrationStrategy`.
- `lib/core/data/db/tables/*.dart` — تعريف الجداول (أو ملف واحد منظم).
- `lib/core/data/db/daos/content_dao.dart` — استعلامات المحتوى والإعدادات.
- `lib/core/data/seed/seed_loader.dart` — تحميل `assets/seeds/v1/*.json` وكتابتها عند أول تشغيل/ترقية seed.
- `lib/core/data/repositories/content_repository.dart` — واجهة القراءة/الكتابة المحلية (streams/futures).
- `lib/core/data/repositories/quran_repository.dart` — غلاف `OfflineQuranService`.
- `lib/core/data/repositories/user_state_repository.dart` — هيكل المفضلة/التقدم (محلي).
- `lib/core/data/sync/sync_engine.dart` — pull/realtime/triggers + no-op عند عدم الإعداد.
- `lib/core/data/sync/sync_models.dart` — `SyncStatus`, `SyncTrigger`, `PullResult`.
- `lib/core/data/providers/data_providers.dart` — مزودات Riverpod للـ DB/Repositories/Sync.
- `lib/core/data/migrations/README.md` — سياسة migrations/seed.
- `assets/seeds/v1/*.json` — بيانات المحتوى المستخرجة من `*_data.dart` (بدون تغيير النصوص).
- `supabase/migrations/0001_init.sql`, `supabase/seed.sql`, `supabase/README.md`.
- `env.example.json` — قالب `dart-define-from-file` بقيم فارغة (لا مفاتيح حقيقية).
- `test/data/seed_parity_test.dart`, `test/data/app_database_test.dart`, `test/data/repository_test.dart`, `test/data/sync_config_test.dart`.
- `web/sqlite3.wasm` و`web/drift_worker.js` (أصول Drift للويب).

**معدّلة:**
- `pubspec.yaml` (+ `drift`, `drift_flutter`/`sqlite3_flutter_libs`, `sqlite3`, `supabase_flutter`؛ dev: `drift_dev`, `build_runner`) + إضافة `assets/seeds/`.
- `lib/main.dart`: تهيئة `AppDatabase` + `SeedLoader` + بدء `SyncEngine` ومراقبة lifecycle.
- شاشات المحتوى (`home_screen`, `book_screen`, `lecture_screen`, `podcast_screen`, `radio_screen`, `stories_screen`, `story_detail_screen`, `dua_screen`, `azkar_screen`, `hadith_screen`, `asma_allah_screen`, ...): القراءة من repo providers بدل استيراد `*_data.dart` مباشرة — مع الحفاظ على نفس الشكل/الميزات.
- `lib/core/auth/*` و`lib/core/content/*`: تبقى كما هي الآن (تُستبدل تدريجياً في المرحلة 2) مع عدم كسرها.
- `lib/core/offline/offline_quran_service.dart`: يبقى؛ يُستدعى عبر `QuranRepository`.
- `CHANGES.md`, `AGENTS.md`, `README.md`, `PLATFORMS.md` (تحديث حالة الإنجاز).

**تُزال بعد التحقق من التكافؤ:**
- قوائم المحتوى المكررة داخل `*_data.dart` التي انتقلت إلى seed (مع إبقاء الثوابت التقنية اللازمة أو نقلها للـ seed). لا تُحذف أي شاشة أو ميزة.

### 4.7 معايير القبول للمرحلة 1
- أول تشغيل: إنشاء DB + seed كل المحتوى الحالي بنفس النصوص والعدد (اختبار parity).
- إعادة التشغيل: لا تكرار للبيانات، ولا تُدهس تعديلات مستقبلية (`updated_at`/`local_dirty`).
- كل الشاشات تعمل offline بدون إنترنت وبشكل مطابق للنسخة الحالية.
- التطبيق يعمل طبيعياً مع `SUPABASE_URL` فارغ (no-op) — اختبار وحدة يثبت ذلك.
- عند ضبط Supabase: pull incremental يكتب/يحدّث/يخفي المحذوف، وrealtime يستقبل التغيير (اختبار تكاملي يدوي بجهازين موثق في نهاية المرحلة).
- `flutter analyze`: 0 أخطاء compile، و`flutter test`: كل الاختبارات ناجحة (القديمة + الجديدة).
- بناء Android APK وWeb ناجح؛ `./run.sh` يخدم النسخة الجديدة.
- commit واحد أو أكثر على `feature/siraaj-v2` بعد إنجاز المرحلة + تحديث `CHANGES.md`.

### 4.8 خطوات التجربة بعد التنفيذ (مقترحة)
1. `./run.sh --build` ثم فتح `http://127.0.0.1:8080`.
2. فتح كل الأقسام والتأكد أن المحتوى كما هو.
3. قطع الإنترنت/وضع الطيران وإعادة فتح التطبيق/الشاشات.
4. (اختياري) ضبط `env.json` بـ Supabase URL/anon key ممنوح من إعداد المستخدم وتشغيل المزامنة.

---

## 5. الحالة والموافقة
- **المرحلة 1: بانتظار موافقة المستخدم.** لم يُكتب أي كود خاص بالمرحلة 1 بعد.
- بعد موافقة المستخدم: يُنفّذ نطاق المرحلة 1 فقط، ثم يتوقف ويُعرض الملخص وخطوات التجربة.
