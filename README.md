# وفّرها (Waffirha)

تطبيق Flutter لسوق محلي: خدمات، بيع وشراء، وإيجار، مع محادثة وتفاوض على السعر والموعد.

## التشغيل

يحتاج Flutter 3.32 أو أحدث. من داخل مجلد المشروع:

```bash
flutter create . --platforms=android,ios
flutter pub get
flutter run
flutter test
```

الأمر الأول بيولّد مجلدات أندرويد و iOS فقط، وما بغيّر ملفات `lib`.

## الصور

استبدل الصور المؤقتة في `assets/images` بنفس الأسماء بالضبط:

| الملف | الصورة |
|---|---|
| `printing.jpg` | الطابعة |
| `hall.jpg` | صالة الأفراح |
| `phone.jpg` | الهاتف الأزرق |
| `drill.jpg` | الدريل |

المقاس المناسب: عرض 1200 بكسل، نسبة قريبة من 3:2، وحجم أقل من 300KB.

## الهيكل

```
lib/
  core/       الألوان، الخطوط، الأيقونات، التنسيق العربي، والعناصر المشتركة
  domain/     الكيانات وواجهات الـ repositories
  data/       بيانات تجريبية في الذاكرة
  features/   كل ميزة مع شاشاتها والـ ViewModel الخاص فيها
```

المعمارية: MVVM مع Provider. الشاشات ما بتعرف مصدر البيانات.

## ربط الباك إند

1. اكتب كلاسات جديدة بتطبّق `ListingRepository` و `DealRepository` و `StoreRepository`.
2. بدّل الكلاسات التجريبية في `lib/main.dart`.
3. رجّع `DateTime.now()` في `lib/core/config/app_clock.dart` (الوقت مثبّت على 12 يناير 2027 ليطابق التصميم).
4. احذف زر "التبديل لصاحب الإعلان" من `pending_screen.dart`، لأنه للتجربة على جهاز واحد.

## الرخص

خطوط Noto Sans Arabic و Noto Sans برخصة OFL، وأيقونات Lucide برخصة ISC. نصوص الرخص في `assets/fonts`.
