# مزرعتي (Mazr3ty) — صفحة تحميل تطبيق الأندرويد

صفحة ويب أحادية (Single-Page Landing Website) مبنية باستخدام **Flutter Web** لتحميل أحدث إصدار APK من تطبيق **مزرعتي** مباشرة عبر **Supabase**.

## البنية المعمارية (Clean Architecture)

- **State Management:** `flutter_bloc` (`ReleaseCubit` + Dart 3 `sealed class ReleaseState`)
- **Dependency Injection:** `get_it` (`lib/core/di/injection_container.dart`)
- **Layers:** `presentation -> domain -> data`
  - `domain/` خالٍ تماماً من أي استيراد لـ Flutter (`package:flutter`)
  - `data/` يتعامل مع `SupabaseClient` (`app_releases` و Supabase Storage) ويحوّل جميع الاستثناءات إلى `Failure`
  - `core/` يحتوي على الإعدادات، الألوان، النصوص، أدوات التحميل على الويب، ومنسّقات الحجم والتاريخ

## إعداد Supabase وملف البيئة (`.env`)

1. نفّذ محتوى الملف [`supabase/schema.sql`](supabase/schema.sql) في **Supabase SQL Editor** لإنشاء جدول `app_releases`، وتفعيل RLS، وإنشاء حاوية التخزين `app-releases`.
2. ارفع ملف APK (مثال: `mazr3ty-v1.0.0.apk`) إلى حاوية التخزين `app-releases`.
3. أضف سجل الإصدار في جدول `app_releases` متضمناً `version_name` و `build_number` و `file_size_bytes` و `release_date` و `release_notes` و `apk_path`.
4. انسخ `.env.example` إلى `.env` (أو عدّل `.env` الموجود محلياً والمستبعد من Git) وأضف **Publishable Key** (أو `anon` key):

```env
SUPABASE_URL=https://wbjprkngzjcseisallfg.supabase.co
SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_OR_ANON_KEY
SUPABASE_APK_BUCKET=app-releases
SUPABASE_USE_SIGNED_URL=false
```

> **تنبيه أمني مهم:** في تطبيقات **Flutter Web** يتم تضمين ملف `.env` ضمن حزمة الويب التي تصل إلى المتصفح، لذلك **يُحظر تماماً** وضع مفتاح `service_role` أو `sb_secret_...` داخل `.env`. استخدم فقط **Publishable Key** (`sb_publishable_...`) أو **Anon Key** العام مع تفعيل سياسات RLS في `supabase/schema.sql`.

## التشغيل والبناء (Flutter Web)

بعد ضبط `.env` يمكنك التشغيل مباشرة:

```bash
flutter run -d chrome
```

أو تمرير القيم عبر `--dart-define` (تتجاوز قيم `.env`):

```bash
flutter build web --release \
  --dart-define=SUPABASE_URL=https://wbjprkngzjcseisallfg.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

### خيارات إضافية

- `SUPABASE_APK_BUCKET`: اسم حاوية Storage (الافتراضي: `app-releases`).
- `SUPABASE_USE_SIGNED_URL`: اضبطه على `true` إذا كانت الحاوية خاصة (Private) وتحتاج روابط موقّتة.

## الاختبارات

```bash
flutter analyze
flutter test
```
