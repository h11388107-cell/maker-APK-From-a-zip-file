# صانع APK من ملف ZIP

ترفع ملف zip فيه مشروعك، ويخرج لك تطبيق أندرويد (APK).

## الاستعمال
1. افتح مجلد `input`
2. اضغط **Add file** ثم **Upload files** واختر ملف الزيب (حتى 25MB من الموقع)
3. اضغط **Commit changes**
4. افتح تبويب **Actions** وانتظر (عادة 5 إلى 20 دقيقة)
5. عند ظهور ✅ انزل إلى **Artifacts** ونزل `apk`
6. عند ظهور ❌ نزل `report` لتعرف السبب وما جربه

## ما يقبله
| نوع المشروع | كيف يعرفه |
|---|---|
| Flutter | `pubspec.yaml` |
| Expo | `package.json` فيه expo |
| React Native | `package.json` فيه react-native |
| موقع React أو Vite | `package.json` |
| Kotlin أو Java | `build.gradle` أو `settings.gradle` |
| موقع HTML | `index.html` |

## خيارات (كلها اختيارية)
أنشئ ملف `input/config.txt` قبل رفع الزيب أو معه:

```
app_name=تطبيقي
version_name=1.0
version_code=1
build_type=debug
```

للأيقونة: ارفع صورة مربعة باسم `input/icon.png`

## عند وجود خطأ
يجرب حلا ثم يعيد البناء (Java، الذاكرة، Gradle، AndroidX، ملفات ناقصة، مكتبات npm، Lint، الشبكة). إذا لم يبق حل يتوقف ويكتب السبب في `report`. لا يستطيع إصلاح كود ناقص أو خاطئ. ملف الزيب الأصلي لا يتغير.

## نسخة release
اكتب `build_type=release` وأضف في Settings ← Secrets and variables ← Actions:
`KEYSTORE_BASE64` و `KEYSTORE_PASSWORD` و `KEY_ALIAS` و `KEY_PASSWORD`.
الملف الموقع يظهر باسم `apk-signed`. بلا مفاتيح يوقع بمفتاح تجريبي.

## تنبيه
هذا المستودع عام: كل ما ترفعه يراه الجميع. لا ترفع زيب فيه كلمات سر أو مفاتيح.
