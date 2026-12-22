<p align="center"><img src="docs/banner.png" alt="DarsVaqti" width="720"></p>

# DarsVaqti — ustozlar uchun dars jadvali va eslatma

Ustoz darslarini bir marta kiritadi, ilova har bir dars boshlanishidan oldin eslatadi.
Ilova to'liq oflayn ishlaydi: ma'lumotlar faqat telefonda saqlanadi, internet va akkaunt
talab qilinmaydi.

*A lesson schedule and reminder app for teachers. Flutter, Clean Architecture, offline-first.*

**Google Play:** [uz.darsvaqti.app](https://play.google.com/store/apps/details?id=uz.darsvaqti.app)
· **Maxfiylik siyosati:** [sunnatillo01.github.io/darsvaqti-privacy](https://sunnatillo01.github.io/darsvaqti-privacy/)

## Skrinshotlar

| Bosh sahifa | Haftalik jadval | Eslatmalar | Qulf ekrani |
|---|---|---|---|
| ![](docs/screenshots/1_bosh_sahifa.png) | ![](docs/screenshots/2_jadval.png) | ![](docs/screenshots/3_eslatmalar.png) | ![](docs/screenshots/4_qulf.png) |

## Imkoniyatlar

- **Haftalik jadval:** fan, sinf, xona, boshlanish vaqti, 45/60/90 daqiqalik darslar;
  har hafta takrorlanadigan yoki bir martalik darslar; haftalar orasida o'tish.
- **Eslatmalar:** dars boshlanishidan 5, 15 yoki 30 daqiqa oldin bildirishnoma; har bir
  dars uchun alohida yoqish/o'chirish; bildirishnomani bosganda dars ochiladi.
- **Ishonchlilik:** telefon vaqt zonasi bo'yicha rejalashtirish; aniq signal (exact alarm)
  ruxsati bo'lmasa taxminiy vaqtga o'tish; telefon qayta yoqilganda eslatmalar tiklanadi.
- **Xavfsizlik:** parol bilan qulf, fonda 2 daqiqadan ortiq turganda avtomatik qulflanish;
  parol ochiq holda saqlanmaydi, faqat `sha256(salt:parol)`; Android zaxira nusxasi o'chirilgan.

## Arxitektura

Clean Architecture, har bir funksiya (feature) o'z qatlamlariga bo'lingan:

```
lib/
├── core/
│   ├── di/             # get_it: bog'liqliklarni ro'yxatga olish
│   ├── notifications/  # NotificationService abstraksiyasi + flutter_local_notifications
│   ├── theme/          # ranglar, soyalar, mavzu
│   └── utils/          # o'zbekcha sana/vaqt formatlari
└── features/
    ├── auth/           # ro'yxatdan o'tish, qulf, parol (Hive)
    └── lessons/
        ├── domain/       # Lesson entity, repository va scheduler interfeyslari, use case'lar
        ├── data/         # SharedPreferences data source, repository, reminder scheduler
        └── presentation/ # Cubit (flutter_bloc), sahifalar, widgetlar
```

- **Domain qatlami hech qanday plaginga bog'liq emas.** Bildirishnomalar `NotificationService`
  va `LessonReminderScheduler` interfeyslari orqali ishlatiladi, shuning uchun mantiqni
  soxta (fake) implementatsiyalar bilan test qilish mumkin.
- **Holat boshqaruvi:** `LessonsCubit` o'zgarishni ekranga darhol chiqaradi (optimistic update),
  saqlashda xato bo'lsa ma'lumotni diskdan qayta o'qiydi.
- **Repository** ma'lumotni bir marta o'qib keshda saqlaydi va yozuvlarni navbat bilan bajaradi,
  shuning uchun ketma-ket saqlashlar bir-birini o'chirib yubormaydi.

## Texnologiyalar

Flutter · Dart 3 · flutter_bloc · get_it · Hive · shared_preferences ·
flutter_local_notifications · timezone · crypto · google_fonts (shriftlar ilova ichida)

## Ishga tushirish

```bash
flutter pub get
flutter run                 # debug
flutter test                # unit va widget testlar
flutter analyze
```

Release (AAB) yig'ish uchun `android/key.properties` va upload keystore kerak. Ular
repozitoriyda yo'q (`.gitignore`):

```bash
flutter build appbundle --release
```

Play Market skrinshotlarini qayta yasash: `flutter test tool/store_screenshots_test.dart`
(natija `build/store_screenshots/` papkasiga yoziladi).

## Testlar

- `test/lesson_test.dart`: sana hisobi (hafta va oy chegaralari), repository keshi va bir
  vaqtdagi yozuvlar, use case'lar, `LessonsCubit`.
- `test/auth_test.dart`: parol xeshi, ro'yxatdan o'tish va qulf ekrani (widget test).
