# خطوات إعداد Firebase لمنصة الخير — ما تبقّى

> **آخر تحديث: 2026-11-27 الساعة 19:52 بتوقيت عدن — المشروع أُنشئ فعلاً، والربط لم يتم بعد.**
>
> **تم ✅:** مشروع Firebase ‏«Charity Platform»‏ — المعرف `charity-platform-b7aa9`، رقم المشروع 738097023310، بدون Google Analytics. المصادقة مفعّلة (بريد/كلمة سر + Google). Firestore أُنشئت في وضع الإنتاج، الموقع nam5. تطبيق Android مسجّل بالحزمة `com.charityplatform.charity_platform_mobile`، ومعرّفه `1:738097023310:android:b4b5bb660116259248761f`.
>
> **بقي ⏳:** (1) ملف `google-services.json` — بدأ تنزيله ولم يُؤكَّد حفظه بعد؛ (2) قرار الترقية إلى Blaze لتفعيل Storage؛ (3) نشر قواعد الأمان؛ (4) بصمة SHA-1؛ (5) بناء APK واختباره.
>
> الأدوات مثبّتة وجاهزة: Firebase CLI ‏15.37.0‏ في `~/.local/bin/firebase`، وFlutterFire CLI ‏1.5.0‏، وFlutter 3.50.1 / Dart 3.14.0. حالة الكود: `flutter pub get` ناجح، و`flutter analyze` يعطي **0 أخطاء** (53 ملاحظة قديمة فقط). ملاحظة: `lib/firebase_options.dart` ما زال بقيم نائبة `TODO-...`، ولم يُنشأ `android/app/google-services.json` بعد — تم التحقق منهما في 19:52.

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

## 3) ربط التطبيق بالمشروع (FlutterFire) — ⏳ بانتظار ملف google-services.json

الطريق الأسرع الآن: أرسل ملف `google-services.json` من مجلد التنزيلات في هاتفك إلى هذه المحادثة، وسأضعه في `android/app/` وأملأ `lib/firebase_options.dart` بالقيم الحقيقية. إذا لم تجده في التنزيلات، أخبرني وسأنزّله مرة أخرى من إعدادات المشروع في Firebase Console ← General ← Your apps.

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

## 7) نشر قواعد الأمان الجاهزة — ⏳ لم تُنشر بعد

الملفان `firestore.rules` و`storage.rules` موجودان في جذر المشروع. من داخل مجلد المشروع (بعد `firebase login`):

```bash
firebase deploy --only firestore:rules,storage
```

ملاحظة: نشر قواعد Storage يتطلب تفعيل Storage أولاً (انظر الخطوة 6)؛ أما قواعد Firestore فيمكن نشرها فور الربط.

## 8) بصمة SHA-1 لتسجيل دخول Google على Android — ⏳ لم تُحسب بعد

لا يوجد ملف `~/.android/debug.keystore` على هذا الجهاز بعد (يُنشأ عند أول بناء)، لذلك لا يمكن حساب البصمة الآن دون بناء. بعد أول `flutter build apk`، من مجلد `android` في المشروع:

```bash
./gradlew signingReport
```

انسخ بصمة SHA-1 (لمفتاح debug أولاً، ولمفتاح الإصدار عند النشر)، وأضفها في Firebase Console ← إعدادات المشروع ← تطبيقات Android، ثم أعد تشغيل `flutterfire configure` لتنزيل `google-services.json` المحدّث.

انسخ بصمة SHA-1 (لمفتاح debug أولاً، ولمفتاح الإصدار عند النشر)، وأضفها في Firebase Console ← إعدادات المشروع ← تطبيقات Android، ثم أعد تشغيل `flutterfire configure` لتنزيل `google-services.json` المحدّث.

## 9) البناء

```bash
flutter pub get
flutter analyze
flutter build apk
```

(أو `flutter run` للاختبار على جهاز/محاكي.)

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
