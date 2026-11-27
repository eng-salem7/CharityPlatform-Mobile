# خطوات إعداد Firebase لمنصة الخير — ما تبقّى

> **آخر تحديث: 2026-11-27 مساءً بتوقيت عدن — المشروع أُنشئ فعلاً، والربط لم يتم بعد.**
>
> **تم ✅:** مشروع Firebase ‏«Charity Platform»‏ — المعرف `charity-platform-b7aa9`، رقم المشروع 738097023310، بدون Google Analytics. المصادقة مفعّلة (بريد/كلمة سر + Google). Firestore أُنشئت في وضع الإنتاج، الموقع nam5. تطبيق Android مسجّل بالحزمة `com.charityplatform.charity_platform_mobile`، ومعرّفه `1:738097023310:android:b4b5bb660116259248761f`.
>
> **تم ✅ (2026-11-27 مساءً):** الترحيل إلى Firebase أُكّد من جديد — `flutter pub get` ناجح و`flutter analyze` يعطي **0 أخطاء** (53 ملاحظة قديمة). الكود المهاجر رُفع إلى GitHub على الفرع `main`: آخر commit ‏`29839be`‏ (يتضمن `41219bd`، 37 ملفاً) — تحقق منه عبر `ls-remote` بعد تسجيل دخول `gh` بحساب eng-salem7.
>
> **تم ✅ (2026-11-27 21:22 بتوقيت عدن):** الربط بـ Firebase اكتمل لـ Android — نُزّل `google-services.json` من Firebase Console ووُضع في `android/app/google-services.json`، وعُبّئت قيم Android الحقيقية في `lib/firebase_options.dart` (المشروع `charity-platform-b7aa9`)، وأُضيف مكوّن `com.google.gms.google-services` (4.4.2) إلى Gradle. قيم Web/iOS/macOS/Windows ما زالت نائبة `TODO-...` لأنها ليست في الملف.
>
> **تم ✅ (2026-11-27 21:27):** بصمة SHA-1 لمفتاح التصحيح حُسبت: `0F:9E:5A:E1:95:E0:3A:2C:42:A7:78:21:E2:39:84:AC:06:EB:1A:4E` — تحتاج إضافتها في Firebase Console ← إعدادات المشروع ← تطبيقات Android.
>
> **بقي ⏳:** (1) نشر قواعد Firestore — يتطلب `firebase login` من سطر الأوامر (حالياً: لا يوجد حساب مصرّح)؛ (2) قرار الترقية إلى Blaze لتفعيل Storage ونشر قواعد Storage؛ (3) بناء APK واختباره — **محظور حالياً في هذه البيئة**: بيئة التشغيل تعترض كل اتصالات TCP الخام وتستبدل بدايتها (حتى على 127.0.0.1)، فتفشل محادثة Gradle daemon برسالة `Unexpected type tag 109`، رغم أن Gradle مثبّت محلياً والتحليل سليم. البناء يحتاج جهازاً/بيئة لا تعترض الـ TCP المحلي، أو بناءً من جهاز سالم نفسه.
>
> الأدوات مثبّتة وجاهزة: Firebase CLI ‏15.37.0‏ في `~/.local/bin/firebase`، وFlutterFire CLI ‏1.5.0‏، وFlutter 3.50.1 / Dart 3.14.0، وGradle 8.12 مثبّت محلياً ومزروع في `~/.gradle` (ملاحظة: مجلد Gradle الفعلي هو `/root/.gradle` لأن التنفيذ يتم كـ root رغم أن HOME هو `/home/hatch`).

## 0) إتمام تسجيل دخول Google أولاً — لم يعد عائقاً لإنشاء المشروع

- أُنشئ المشروع من متصفح هاتف سالم نفسه، حيث كان مسجّلاً دخوله، فتجاوز ذلك مشكلة التحقق المعلّقة عندي.
- طريقة إشعار الهاتف («نعم» + رقم) **معطّلة مؤقتاً من Google بسبب كثرة المحاولات**، والأرقام السابقة (55، 37، 23، 12، 15، 1) كلها منتهية.
- الطرق المتاحة لإكمال تسجيل الدخول من سطر الأوامر إن لزم: رمز تطبيق Authenticator، أو رمز النسخ الاحتياطي المكوّن من 8 أرقام، أو مفتاح المرور (passkey)، أو الموافقة من جهاز البريد الاحتياطي.
- الحساب: salem780780780@gmail.com.

## 1) تسجيل الدخول إلى Firebase من سطر الأوامر (لازم لنشر القواعد والبناء عبر FlutterFire)

```bash
firebase login
```

## 2) إنشاء مشروع Firebase — ✅ تم 2026-11-27

المشروع «Charity Platform»، المعرف `charity-platform-b7aa9`، رقم المشروع 738097023310، بدون Google Analytics. لا حاجة لإعادة إنشائه.

## 3) ربط التطبيق بالمشروع (FlutterFire) — ✅ تم لـ Android في 2026-11-27 21:22

نُزّل ملف `google-services.json` من إعدادات المشروع في Firebase Console ← General ← Your apps، ووُضع في `android/app/`، وعُبّئت قيم Android في `lib/firebase_options.dart`، وأُضيف مكوّن `com.google.gms.google-services` إلى Gradle. قيم Web/iOS/macOS/Windows ما زالت نائبة — تُولَّد لاحقاً عبر `flutterfire configure` بعد `firebase login` إن لزمت.

أو من داخل مجلد المشروع `~/workspace/CharityPlatform-Mobile` (بعد `firebase login`):

```bash
flutterfire configure
```

اختر المشروع `charity-platform-b7aa9`، ثم المنصات (Android، وiOS إن لزم).
هذا يولّد القيم الحقيقية في `lib/firebase_options.dart` (بدل القيم النائبة `TODO-...` الحالية) ويولّد `android/app/google-services.json`.

## 4) تفعيل مزوّدي المصادقة — ✅ تم

في Firebase Console ← Authentication ← Sign-in method، فعّل:
- البريد الإلكتروني / كلمة المرور (Email/Password) — مفعّل
- Google — مفعّل

## 5) إنشاء قاعدة بيانات Firestore — ✅ تم

أُنشئت في وضع الإنتاج (Production mode)، الموقع nam5 (الولايات المتحدة).

## 6) تفعيل التخزين (Storage) — ⏳ بانتظار قرار سالم

في Firebase Console ← Storage ← البدء (Get started)، لكن Firebase تطلب أولاً ترقية المشروع إلى خطة **Blaze** المدفوعة وإرفاق حساب فوترة (مع رصيد تجريبي 300 دولار). بدون Storage لن تعمل رفع الصور (صور التبرعات والهويات).

**مهم:** لا حاجة للترقية الآن لبناء نسخة تجريبية واختبارها — المصادقة وFirestore تعملان على الخطة المجانية، ويمكن تأجيل Blaze حتى موعد الإطلاق. القرار بيد سالم وحده، لأنه التزام فوترة.

## 7) نشر قواعد الأمان الجاهزة — ⏳ لم تُنشر بعد (بانتظار `firebase login`)

الملفان `firestore.rules` و`storage.rules` موجودان في جذر المشروع. `firebase login:list` في 2026-11-27 21:22 يرد «No authorized accounts»، لذلك لم يُنشر شيء ولم تُكرَّر المحاولة. من داخل مجلد المشروع (بعد `firebase login`):

```bash
firebase deploy --only firestore:rules,storage
```

ملاحظة: نشر قواعد Storage يتطلب تفعيل Storage أولاً (انظر الخطوة 6)؛ أما قواعد Firestore فيمكن نشرها فور الربط.

## 8) بصمة SHA-1 لتسجيل دخول Google على Android — ✅ حُسبت في 2026-11-27 21:27

أُنشئ مفتاح التصحيح `~/.android/debug.keystore` بالبيانات القياسية (alias ‏`androiddebugkey`‏)، وبصمته:

```
SHA-1: 0F:9E:5A:E1:95:E0:3A:2C:42:A7:78:21:E2:39:84:AC:06:EB:1A:4E
```

أضفها في Firebase Console ← إعدادات المشروع ← تطبيقات Android، ثم أعد تنزيل `google-services.json` المحدّث إن طلبت Firebase ذلك. (بصمة مفتاح الإصدار تُحسب عند النشر، بعد إنشاء مفتاح إصدار خاص بك.)

## 9) البناء — ⏳ محظور في هذه البيئة (ليس خطأ في المشروع)

```bash
flutter pub get
flutter analyze
flutter build apk
```

(أو `flutter run` للاختبار على جهاز/محاكي.)

**سبب التعطّل هنا:** بيئة التشغيل هذه تعترض كل اتصالات TCP الخام وتستبدل بدايتها (أُثبت تجريبياً: بايتات تُرسل عبر 127.0.0.1 تُستقبل `muse: ...`)، فتفشل محادثة Gradle daemon بخطأ `Unexpected type tag 109` — حتى بعد تثبيت Gradle 8.12 محلياً وتعطيل الـ daemon. الحل: البناء من جهاز سالم نفسه (بعد `git pull`) أو من بيئة لا تعترض الـ TCP المحلي.

## 10) اختبار شامل قبل التسليم

- التسجيل بالبريد مع صور الهوية.
- تسجيل الدخول بحساب Google بالأدوار الثلاثة (متبرع / مستفيد / جمعية).
- استعادة كلمة المرور عبر رابط البريد.
- إنشاء تبرع وطلب، وتغيير حالة الطلب.
- المحادثة اللحظية بين المتبرع والمستفيد.
- الإشعارات.
- لوحة الإدارة (الإحصائيات وحذف المستخدم).

## ملاحظات

- قد تطلب Firestore فهارس مركّبة لبعض الاستعلامات (مثل `donations` حيث `donorId` مع الترتيب حسب `createdAt`) — يظهر رابط إنشاء الفهرس في رسالة الخطأ عند أول تشغيل إن لزم.
- تم إنشاء مشروع Firebase في 2026-11-27 من متصفح هاتف سالم؛ وما زال تسجيل دخول Google من سطر الأوامر على هذا الجهاز غير مكتمل، لذلك خطوات النشر والربط عبر `flutterfire configure` تنتظر إما إتمام ذلك الدخول أو إرسال ملف `google-services.json`.
