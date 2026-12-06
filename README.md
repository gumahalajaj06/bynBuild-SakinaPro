# سكينة — القرآن الكريم (Flutter)

نص عثماني، صفحات المصحف كصور، تلاوات بأصوات أكثر من ٢٠٠ قارئ، وإذاعات مباشرة. كل المحتوى يُجلب من الإنترنت.

- اسم التطبيق: **سكينة**
- معرّف الحزمة: `com.gumah.sakina`
- المشروع كامل، ومجلد `android/` جاهز ولا يحتاج `flutter create`.

## شروط البناء

- Flutter **stable** (يتطلب إصدار ٣.٥٠ أو أحدث)، فمجلد android مبني على قوالبه: Gradle ‏٩.٥.٠ وAGP ‏٩.٣.١ وKotlin ‏٢.٤.٢٠.
- JDK ١٧ أو أحدث.
- إن كانت خدمة البناء تثبّت إصداراً أقدم من Flutter فاختر stable الأحدث.

## أمر البناء لأجهزة arm64

```bash
flutter pub get
flutter build apk --release --target-platform android-arm64
```

الناتج: `build/app/outputs/flutter-apk/app-release.apk`. نفس الأمر في `build_arm64.sh` و`build_arm64.bat`.

بدون تثبيت Flutter: ارفع المشروع إلى GitHub وشغّل **Build arm64 APK** من تبويب Actions، ثم نزّل الملف من Artifacts.

التوقيع الحالي بمفتاح debug، ويكفي للتثبيت المباشر. للنشر على Google Play أنشئ مفتاح توقيع خاصاً بك.

## تغيير الاسم أو الأيقونة لاحقاً

- الاسم الظاهر: `android:label` في `android/app/src/main/AndroidManifest.xml`.
- معرّف الحزمة: `applicationId` و`namespace` في `android/app/build.gradle.kts`، ومسار وحزمة `MainActivity.kt`، و`com.gumah.sakina.audio` في `lib/main.dart`.
- الأيقونة: ملفات `ic_launcher*.png` داخل `android/app/src/main/res/mipmap-*`، ولون الخلفية في `res/values/colors.xml`.

## الميزات

- **السور**: فهرس ١١٤ سورة مع بحث، وقراءة النص العثماني مقسّماً حسب صفحات المصحف. اضغط رقم الآية لنسخها أو حفظها، وحجم الخط قابل للتعديل.
- **المصحف**: ٦٠٤ صفحة كصور، مع الانتقال لأي صفحة أو سورة.
- **الاستماع**: القرّاء مع الروايات، مفضلة، وتشغيل السور تباعاً في الخلفية، مع سرعة التشغيل ومؤقت النوم.
- **الإذاعات**: بث مباشر مع بحث.
- **الرئيسية**: متابعة القراءة وآية اليوم.

## مصادر البيانات

كلها في `lib/core/endpoints.dart`.

| المحتوى | المصدر |
|---|---|
| فهرس السور، القرّاء، الإذاعات، الصوت | mp3quran.net API v3 |
| نص القرآن | api.alquran.cloud (النص العثماني) |
| صور الصفحات | GovarJabbar/Quran-PNG مع روابط احتياطية |
