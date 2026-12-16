# الجزء بتاع الشبكة في مشروع «دليل»

ده الجزء اللي انتي مسؤولة عنه في المشروع: طبقة الشبكة اللي كانت ناقصة خالص.
المشروع كان واجهات حلوة بس كل البيانات جواه ثابتة، وتسجيل الدخول بيقبل أي حاجة.
الملفات اللي هنا بتحوّله لتطبيق حقيقي: سيرفر، تسجيل دخول، حجز بينقّص الكمية،
QR مستحيل يتزوّر، تحديث لحظي، وحجز بيشتغل والنت فاصل.

**كله إضافي.** مفيش أي ملف من ملفات المشروع القديمة اتغيّر أو اتمسح.
انتي بتضيفي فولدر `server/`، وبتنسخي 5 ملفات Dart جوّه `lib/core/network/`.

---

## المحتويات

| المسار | إيه ده |
|---|---|
| `server/` | السيرفر كامل (Node.js + Express + Socket.IO) |
| `server/src/index.js` | نقطة البداية: CORS، HTTPS، trust proxy، تشغيل Socket.IO والـ cron |
| `server/src/routes/auth.js` | تسجيل الدخول وإصدار الـ JWT |
| `server/src/routes/books.js` | الكتب |
| `server/src/routes/reservations.js` | الحجز، نقص الكمية، الـ QR، التحقق، الإلغاء |
| `server/src/routes/admin.js` | تشغيل مهمة الـ cron فورًا (للديمو) |
| `server/src/services/qr.js` | توليد والتحقق من الـ QR الموقّع |
| `server/src/services/passwords.js` | تشفير الباسورد (scrypt) |
| `server/src/middleware/auth.js` | الحماية بالـ JWT |
| `server/src/realtime.js` | Socket.IO وبث حدث تغيّر الكمية |
| `server/src/jobs/expireReservations.js` | الـ Cron Job |
| `server/test/api.sh` | اختبار كل نقاط النهاية بـ curl |
| `server/test/realtime-test.js` | اختبار التحديث اللحظي والـ cron |
| `flutter_network/lib/core/network/` | الملفات اللي تنسخيها في التطبيق |
| `flutter_network/pubspec_additions.yaml` | الباكدجات اللي تتضاف |
| `flutter_network/example/` | مثال ربط شاشة الكتب بالكمية اللحظية |

---

## 1) تشغيل السيرفر على جهازك

```bash
cd server
npm install
cp .env.example .env
npm start
```

هتلاقي في التيرمنال:

```
[cron] شغال: "* * * * *" بتوقيت Africa/Cairo
  دليل API شغال على البورت 4000
  بيانات الدخول: admin@daleel.app / Admin@1234
```

جرّبي في المتصفح: <http://localhost:4000/api/health>

### بيانات الدخول

```
admin@daleel.app
Admin@1234
```

موجودة في `server/.env` (أو `.env.example` لو لسه ما عملتيش `.env`).
غيّريها في `.env` قبل أي نشر حقيقي.

### أول اختبار بـ curl

```bash
# تسجيل الدخول وخد التوكن
TOKEN=$(curl -s -X POST http://localhost:4000/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"admin@daleel.app","password":"Admin@1234"}' | jq -r .token)

# الكتب
curl -s http://localhost:4000/api/books -H "Authorization: Bearer $TOKEN" | jq

# حجز كتاب (بينقّص الكمية)
curl -s -X POST http://localhost:4000/api/reservations \
  -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
  -d '{"bookId":"BK-01","userName":"أسماء"}' | jq

# كود الـ QR بتاع الحجز
curl -s http://localhost:4000/api/reservations/RES-0001/qr \
  -H "Authorization: Bearer $TOKEN" | jq
```

### الاختبارات الجاهزة

```bash
npm run test:api        # 38 تأكيد على كل نقطة نهاية
npm run test:realtime   # التحديث اللحظي
node test/realtime-test.js --cron   # + انتظار الـ Cron Job دقيقة كاملة
```

---

## 2) نقاط النهاية

| الطريقة | المسار | محتاج توكن؟ | بيعمل إيه |
|---|---|---|---|
| GET | `/api/health` | لأ | فحص إن السيرفر شغال |
| POST | `/api/auth/login` | لأ | بيرجّع JWT + بيانات الأدمن |
| GET | `/api/auth/me` | آه | يتأكد إن التوكن لسه شغال |
| GET | `/api/books` | لأ | كل الكتب بكمياتها |
| GET | `/api/books/:id` | لأ | كتاب واحد |
| POST | `/api/reservations` | آه | حجز جديد + نقص الكمية |
| GET | `/api/reservations` | آه | كل الحجوزات (`?status=active`) |
| GET | `/api/reservations/:id` | آه | حجز واحد |
| GET | `/api/reservations/:id/qr` | آه | نص الـ QR الموقّع |
| POST | `/api/reservations/verify` | آه | التحقق من كود QR |
| PATCH | `/api/reservations/:id/cancel` | آه | إلغاء + إرجاع الكمية |
| POST | `/api/admin/run-expiry` | آه | تشغيل الـ cron فورًا (للديمو) |

### أخطاء متوقعة ومقصودة

| الحالة | الكود | `error` |
|---|---|---|
| حجز كتاب كميته صفر | 409 | `OUT_OF_STOCK` |
| توكن ناقص أو غلط | 401 | `UNAUTHORIZED` |
| التوكن انتهت صلاحيته | 401 | `TOKEN_EXPIRED` |
| كود QR متعدّل | 400 | `BAD_SIGNATURE` |
| كود QR منتهي | 410 | `EXPIRED` |
| كود اتحقّق منه قبل كده | 409 | `ALREADY_COLLECTED` |
| 11 محاولة دخول غلط | 429 | `TOO_MANY_ATTEMPTS` |

---

## 3) الـ QR الموقّع: إزاي مستحيل حد يزوّره

ده أهم جزء في المناقشة، خدي وقتك فيه.

### اللي بيتحط جوه صورة الـ QR

```
eyJyaWQiOiJSRVMtMDAwMSIsImJpZCI6IkJLLTAzIiwiZXhwIjoxNzk3MzM5NzQwLCJuIjoiYTFiMmMzIn0.3f9c2a...
└────────────────── الجزء الأول: بيانات الحجز ──────────────────┘ └─ التوقيع ─┘
```

الجزء الأول لما تفكيه بيطلع JSON بالشكل ده:

```json
{"rid":"RES-0001","bid":"BK-03","exp":1797339740,"n":"a1b2c3"}
```

- `rid` رقم الحجز
- `bid` رقم الكتاب
- `exp` وقت انتهاء الكود (Unix timestamp بالثواني)
- `n` قيمة عشوائية، عشان كل كود يطلع مختلف حتى لنفس الحجز

الجزء التاني هو توقيع: `HMAC-SHA256` للجزء الأول بمفتاح `QR_SECRET`
الموجود على السيرفر بس.

### ليه محدش يقدر يزوّره

1. **المفتاح مش موجود في التطبيق.** التطبيق بيستلم النص جاهز وبيعرضه،
   ومش عارف يوقّع حاجة بنفسه.
2. **أي تعديل بيبوّظ التوقيع.** لو غيّرتي `RES-0001` لـ `RES-0002`،
   الجزء الأول بيتغيّر، والتوقيع المتوقع بيتغيّر كله، فالمقارنة بتفشل.
   ده متجرّب فعلاً في الاختبارات ورجّع `BAD_SIGNATURE`.
3. **المقارنة آمنة ضد التوقيت.** بنستخدم `crypto.timingSafeEqual`،
   عشان محدش يقدر يستنتج التوقيع من فرق سرعة الرد.
4. **مفيش لينك.** الـ QR مش `https://...` يفتح حاجة لوحده.
   حتى لو نسخته وزرته، مفيش أي حاجة بتحصل من غير السيرفر.
5. **وقت صلاحية قصير.** 15 دقيقة افتراضيًا (`QR_TTL_SECONDS=900`).
6. **بيتحرق بعد أول استخدام.** أول تحقق ناجح بيحوّل الحجز لـ `collected`،
   وأي محاولة تانية بترجع `ALREADY_COLLECTED`.

### بديل كان ممكن نستخدمه

JWT قصير العمر بدل الـ HMAC. نفس الفكرة: السيرفر هو الوحيد اللي معاه المفتاح.
الاختيار هنا HMAC لأن المحتوى أبسط وأصغر، ومش محتاجين أي معلومات عن الأدمن جواه.

---

## 4) التحديث اللحظي (Socket.IO)

المشكلة: لو 3 موظفين فاتحين شاشة الكتب، وواحد حجز آخر نسخة من كتاب،
التانيين هيفضلوا شايفين إنها متاحة لحد ما يعملوا Refresh.

الحل: قناة مفتوحة بين السيرفر وكل الأجهزة.

```
موظف 1 ──┐
موظف 2 ──┼── Socket.IO ──> السيرفر ──> يبعت book:quantity للكل
موظف 3 ──┘
```

- كل اتصال لازم يبعت توكن الأدمن وقت الاتصال، وإلا بيترفض.
- أول ما يتصل بياخد `books:snapshot` بالحالة الحالية.
- أي تغيير في كمية أي كتاب بيبعت `book:quantity` لكل المتصلين.

شكل الحدث (ده اللي وصّل فعلاً في الاختبار):

```json
{
  "bookId": "BK-04",
  "title": "أساسيات الشبكات",
  "availableQuantity": 1,
  "totalQuantity": 2,
  "reason": "reservation",
  "reservationId": "RES-0001",
  "at": "2026-12-15T12:47:24.314Z"
}
```

`reason` بتكون `reservation` أو `cancel` أو `expire`.

في Flutter: `RealtimeService.instance.quantityUpdates` ستريم،
وكل شاشة تسمع عليه وتحدّث الرقم اللي عندها.

### سؤال متوقع: ليه Socket.IO مش Firebase؟

Firebase Realtime شغال برضه، بس محتاج حساب ومشروع على جوجل،
وإحنا عندنا سيرفر خاص بينا. Socket.IO بيعمل نفس الشغل،
وبيعمل Reconnect تلقائي، وبيدعم fallback لـ HTTP polling
لو الـ WebSocket اتمنع في شبكة الجامعة.

---

## 5) الأوفلاين ومنع تكرار الحجز

### السيناريو

الطالب فتح التطبيق، اختار كتاب، ضغط «احجز»، والنت فصل في اللحظة دي.

### اللي بيحصل

1. التطبيق بيحاول يبعت الحجز.
2. مفيش نت، فبيحفظ الحجز في صندوق `pending_reservations` جوه **Hive**
   على الجهاز.
3. `connectivity_plus` بيبلّغ أول ما النت يرجع.
4. التطبيق بيبعت كل اللي في الطابور بالترتيب.

### المشكلة الخفية اللي لازم تعرفيها

تخيلي السيرفر خلّص الحجز فعلاً، وبعت الرد، والرد ضاع في الشبكة.
التطبيق مش عارف إن الحجز نجح، فهيعيد المحاولة، والنتيجة حجزين لنفس الشخص.

الحل: **مفتاح فريد للطلب** (`clientRequestId`).

- التطبيق بيولّد `clientRequestId` مرة واحدة قبل أول محاولة.
- كل المحاولات بعدها بتبعت نفس المفتاح.
- السيرفر شايف نفس المفتاح قبل كده، فبيرجّع نفس الحجز مع `duplicate: true`
  بدل ما يعمل حجز جديد.

ده اسمه **Idempotency**، ومتجرّب: نفس الطلب مرتين رجّع 200 ونفس رقم الحجز،
والكمية نقصت مرة واحدة بس.

---

## 6) HTTPS و CORS

### CORS: مين مسموح له يكلم السيرفر من المتصفح

المتصفح بيمنع أي صفحة من دومين تاني تقرأ رد السيرفر إلا لو السيرفر
قال «أنا موافق» في هيدر `Access-Control-Allow-Origin`.

في `server/src/index.js`:

```js
const corsOptions = {
  origin(origin, callback) {
    if (!origin) return callback(null, true);          // موبايل و curl
    if (config.corsOrigins.includes(origin)) return callback(null, true);
    return callback(new Error(`CORS_NOT_ALLOWED:${origin}`));
  },
  ...
  credentials: false,
};
```

نقطتين مهمين للدكتور:

- **`credentials: false`** لأننا بنستخدم Bearer token في الهيدر مش كوكيز.
  وده كمان بيمنع مشكلة معروفة: المتصفح بيرفض `*` مع `credentials: true`.
- **`*` للتطوير بس.** في الإنتاج اكتبي دومين لوحة الإدارة بالظبط
  في `CORS_ORIGINS`. الأصل الغلط بياخد 403، وده متجرّب.

### HTTPS

- Render بيوفّر شهادة SSL تلقائيًا، فمش محتاجين نعمل حاجة.
- `trust proxy` بيخلّي Express يثق في `X-Forwarded-Proto` اللي Render بيبعته،
  فبيعرف إن الطلب الأصلي https.
- لما `FORCE_HTTPS=true` أو `NODE_ENV=production`، السيرفر بيبعت هيدر
  `Strict-Transport-Security` وبيحوّل أي طلب http لـ https بـ 308.

---

## 7) النشر على Render

1. ارفعي الفولدر `server/` على GitHub (فولدر لوحده أو جوه الريبو).
2. من Render: **New → Web Service**، واختاري الريبو.
3. الإعدادات:
   - **Root Directory:** `server`
   - **Build Command:** `npm install`
   - **Start Command:** `npm start`
   - **Health Check Path:** `/api/health`
4. **Environment → Add Environment Variable**:

   | المفتاح | القيمة |
   |---|---|
   | `NODE_ENV` | `production` |
   | `JWT_SECRET` | مفتاح عشوائي طويل |
   | `QR_SECRET` | مفتاح عشوائي تاني |
   | `CORS_ORIGINS` | `https://daleel-admin.web.app` (دومين اللوحة) |
   | `RESERVATION_TTL_MINUTES` | `120` |
   | `CRON_TIMEZONE` | `Africa/Cairo` |

   توليد مفتاح:
   ```bash
   node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
   ```

5. **متعمليش `PORT`**. Render بيحدده، والكود بيقراه من `process.env.PORT`.

> **مهم:** السيرفر بيرفض يشتغل لو `NODE_ENV=production` والمفاتيح لسه
> القيم الافتراضية. ده مقصود، عشان محدش ينشر بمفتاح معروف.

### حاجات لازم تعرفيها عن الخطة المجانية

- الخدمة بتنام بعد 15 دقيقة بدون استخدام، وأول طلب بعدها بياخد وقت
  لحد ما تصحى. **ده بيفصل الـ WebSocket.** في الديمو، افتحي اللوحة
  قبل ما تقابلي الدكتور بدقيقتين.
- الملفات مش دائمة على الخطة المجانية: أي إعادة نشر بترجّع البيانات
  للحالة الأولية (الكتب المزروعة، بدون حجوزات). للديمو ده كويس،
  لكن لأي استخدام حقيقي محتاجة قاعدة بيانات حقيقية.

---

## 8) النشر على Hostinger

الفرق: Render منصة مُدارة، Hostinger استضافة. عندك طريقين.

### الطريق الأول: VPS (ده اللي أنصح بيه)

```bash
# على السيرفر
ssh root@your-server-ip
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs nginx

# جيبي الكود
cd /var/www && git clone <repo-url> daleel && cd daleel/server
npm install --omit=dev
cp .env.example .env && nano .env    # المفاتيح الحقيقية

# خلي السيرفر يفضل شغال
npm install -g pm2
pm2 start src/index.js --name daleel-api
pm2 save && pm2 startup
```

**nginx** كـ reverse proxy. الجزء المهم اللي الناس بتنساه:
هيدرات الـ WebSocket.

```nginx
server {
    listen 80;
    server_name api.daleel.com;

    location / {
        proxy_pass http://127.0.0.1:4000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

من غير سطرين `Upgrade` و `Connection`، الـ Socket.IO بيرجع لـ polling
وبيبقى بطيء أو يفصل.

**HTTPS** بشهادة مجانية:

```bash
apt install -y certbot python3-certbot-nginx
certbot --nginx -d api.daleel.com
```

Certbot بيجدد الشهادة لوحده كل 90 يوم.

### الطريق التاني: استضافة مشتركة (Shared Hosting)

بتدعم Node عن طريق Passenger، وبتكون أبطأ وأصعب في الـ WebSocket.
لو لقيتيها بتفصل، اعملي الديمو على Render.

### الفرق بين Render و Hostinger في الـ Cron

- على **Render**: الـ cron شغال جوه نفس عملية السيرفر بـ `node-cron`.
- على **VPS**: نفس الكود شغال زي ما هو تحت `pm2`.
  لو عايزة كرون على مستوى النظام، أضيفي سطر في `crontab -e`:
  ```
  * * * * * cd /var/www/daleel/server && node src/jobs/expireReservations.js >> /var/log/daleel-cron.log 2>&1
  ```
  لكن سيبك من دي، الـ `node-cron` جوه السيرفر أبسط ومتجرّب.

---

## 9) الـ Cron Job: بيعمل إيه

الحجوزات اللي محدش استلمها لازم تتحرر، وإلا الكمية تفضل محجوزة على الفاضي.

كل دقيقة السيرفر بيدور على أي حجز `active` وعدّى `expiresAt` بتاعه، وبعدين:

1. بيحوّل حالته لـ `expired`.
2. بيرجّع النسخة للمخزون (الكمية تزيد 1).
3. بيبعت حدث `book:quantity` بإن الكمية زادت، فاللوحة تتحدث فورًا.

الملف: `server/src/jobs/expireReservations.js`، الدالة `expireOverdueReservations()`.

للديمو قدام الدكتور: `POST /api/admin/run-expiry` بيشغّل نفس المهمة فورًا
بدل ما تستني الدقيقة.

> **نقطة مهمة للدكتور:** لو استخدمتي **Render Cron Job** كخدمة منفصلة،
> الخدمة دي عندها ملفات لوحدها ومش هتشوف بيانات السيرفر الأساسي،
> لأن كل خدمة على Render ليها نظام ملفات منفصل. عشان كده الـ cron هنا
> شغال **جوه نفس السيرفر** بـ `node-cron`. لو حبيتي كرون منفصل،
> لازم قاعدة بيانات مشتركة الأول.

---

## 10) تركيب جزء Flutter في المشروع

### الخطوة 1: الباكدجات

انسخي السطور من `flutter_network/pubspec_additions.yaml` جوه
قسم `dependencies` في `pubspec.yaml`، وبعدين:

```bash
flutter pub get
```

### الخطوة 2: الملفات

انسخي فولدر `flutter_network/lib/core/network/` كامل جوه `lib/core/`.
النتيجة:

```
lib/core/network/api_client.dart
lib/core/network/auth_service.dart
lib/core/network/realtime_service.dart
lib/core/network/offline_queue.dart
lib/core/network/qr_payload.dart
```

### الخطوة 3: عنوان السيرفر

في `api_client.dart` فيه `NetworkConfig.baseUrl`. القيمة الافتراضية
`http://10.0.2.2:4000` وهي بتاعت محاكي أندرويد.

- محاكي iOS أو الويب: `http://localhost:4000`
- موبايل حقيقي: IP اللابتوب، مثلاً `http://192.168.1.5:4000`
- بعد النشر: `https://daleel-api.onrender.com`

أسهل طريقة تغيّري بيها من غير ما تلمسي الكود:

```bash
flutter run --dart-define=API_BASE_URL=https://daleel-api.onrender.com
```

### الخطوة 4: التهيئة في `main.dart`

```dart
import 'package:hive_flutter/hive_flutter.dart';
import 'core/network/auth_service.dart';
import 'core/network/offline_queue.dart';
import 'core/network/realtime_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await AuthService.instance.init();
  await OfflineQueue.instance.init(AuthService.instance.api);

  if (AuthService.instance.isLoggedIn) {
    RealtimeService.instance.connect(AuthService.instance.token!);
  }

  runApp(const AdminDaleelApp());
}
```

### الخطوة 5: شاشة الدخول

في `admin_login_screen.dart`، استبدلي الدالة `_login` اللي بتقبل أي حاجة:

```dart
Future<void> _login() async {
  if (!_formKey.currentState!.validate()) return;
  setState(() => _loading = true);

  try {
    await AuthService.instance.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    RealtimeService.instance.connect(AuthService.instance.token!);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
    );
  } on ApiException catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.message)),
    );
  } finally {
    if (mounted) setState(() => _loading = false);
  }
}
```

### الخطوة 6: شاشة الكتب

`flutter_network/example/books_screen_live_example.dart` فيه المثال كامل:
بيجيب الكتب من السيرفر، وبيسمع على `quantityUpdates`، وبيحدّث الكمية
في الواجهة من غير Refresh. الفكرة كلها في دالة `_listenToQuantity()`.

---

## 11) جدول ربط الخمس مواضيع بالكود

ده الجدول اللي هتحتاجيه لو الدكتور سأل «فين ده في الشغل؟».

| # | الموضوع | السيرفر | التطبيق |
|---|---|---|---|
| 1 | WebSocket / Realtime | `realtime.js`: `init()` و `emitBookQuantity()` · `reservations.js`: البث بعد كل `db.save()` | `realtime_service.dart`: `connect()` و `quantityUpdates` |
| 2 | JWT + QR موقّع | `routes/auth.js`: `POST /login` · `middleware/auth.js`: `requireAuth()` · `services/qr.js`: `buildPayload()` و `sign()` و `verify()` | `auth_service.dart`: `login()` · `qr_payload.dart`: `QrPayload.tryParse()` |
| 3 | Offline Sync | `routes/reservations.js`: فحص `clientRequestId` (منع التكرار) | `offline_queue.dart`: `reserve()` و `flush()` و `startWatchingConnectivity()` |
| 4 | Deployment | `package.json` · `.env.example` · `jobs/expireReservations.js` · `routes/admin.js` | `api_client.dart`: `NetworkConfig.baseUrl` |
| 5 | HTTPS + CORS | `index.js`: `corsOptions` و `trust proxy` و هيدر HSTS · `config.js`: فحص مفاتيح الإنتاج | `api_client.dart`: `Authorization: Bearer` في `_send()` |

---

## 12) اللي تقوله في المناقشة

جملتين لكل موضوع، احفظيهم بصوتك.

**1. WebSocket / Firebase Realtime**
«بدل ما التطبيق يسأل السيرفر كل شوية الكمية بقت كام، بنفتح قناة WebSocket
واحدة مفتوحة، وأول ما حد يحجز السيرفر بيبعت حدث `book:quantity` لكل المتصلين
في نفس اللحظة. فالنتيجة إن كل الأجهزة بتشوف الكمية الجديدة من غير Refresh،
وSocket.IO بيعمل Reconnect لوحده لو النت قطع.»

**2. JWT و QR موقّع**
«تسجيل الدخول بيرجّع توكن JWT موقّع بمفتاح السيرفر، والتطبيق بيبعته في هيدر
`Authorization` مع كل طلب، فمش محتاجين Session على السيرفر.
والـ QR مش لينك، ده بيانات الحجز موقّعة بـ HMAC-SHA256 بمفتاح موجود على السيرفر
بس، فأي تعديل في رقم الحجز بيبوّظ التوقيع، وكمان الكود ليه وقت صلاحية
وبيتحرق بعد أول استخدام.»

**3. Offline Sync**
«لو النت فصل وقت الحجز، التطبيق بيحفظ الحجز في Hive على الجهاز ويراقب الشبكة
بـ connectivity_plus، وأول ما النت يرجع بيبعت الطابور لوحده.
وكل حجز ليه `clientRequestId` فريد، فلو الطلب وصل السيرفر مرتين مايتعملش
حجزين، وده اللي بيمنع الحجز المكرر لو الشبكة قطعت بعد ما السيرفر خلّص.»

**4. Deployment**
«بنرفع السيرفر على Render كـ Web Service، والمنصة بتحدد البورت فالكود بيقراه
من `process.env.PORT`، والمفاتيح السرية في Environment Variables مش في الكود.
والـ Cron Job شغال جوه نفس السيرفر بـ node-cron كل دقيقة، بيحوّل الحجوزات
اللي عدّى معادها لـ expired، ويرجّع النسخة للمخزون، ويبعت تحديث الكمية.»

**5. HTTPS و CORS**
«الموبايل لازم يكلم السيرفر على https عشان التوكن مايتقريش في الطريق،
وورا Render بنفعّل trust proxy عشان Express يعرف إن الطلب الأصلي https
ويبعت هيدر HSTS.
وCORS بيحدد مين مسموح له يكلم السيرفر من المتصفح، فبنكتب دومين لوحة الإدارة
بالظبط بدل `*` في الإنتاج.»

---

## 13) أسئلة متوقعة وإجاباتها

**ليه JWT ومش Session؟**
الجلسة العادية محتاجة السيرفر يفتكر كل مستخدم، وده صعب مع أكتر من سيرفر.
JWT موقّع، فأي سيرفر يقدر يتأكد منه من غير ما يسأل حد. العيب إنه مش بيتلغي
بسهولة، وعشان كده مدة صلاحيته قصيرة (ساعتين).

**فين التطبيق بيتأكد من توقيع الـ QR؟**
مش بيتأكد. التطبيق مش معاه المفتاح السري، ولو كان معاه يبقى أي حد يفك
التطبيق ويوقّع كود مزوّر. التطبيق بيفك البيانات بسرعة عشان يعرض «الكود منتهي»
بدون ما يبعت للسيرفر، لكن التأكد الحقيقي على السيرفر في `/verify`.

**إيه اللي يمنع حجزين ياخدوا آخر نسخة في نفس الوقت؟**
Node بيشغّل الكود في خيط واحد، والجزء من فحص الكمية لحد الحفظ مفيش فيه أي
`await`. فالطلبين بيتنفذوا واحد ورا التاني، والتاني بيلاقي الكمية صفر
وبيرجع 409. الحفظ نفسه متزامن (`writeFileSync` + `rename`).

**ليه الـ WebSocket محتاج توكن؟**
لأنه قناة مستمرة. لو سايبينه مفتوح، أي حد يقدر يسمع تغييرات المخزون.
عشان كده `io.use()` بيتحقق من الـ JWT وقت الاتصال ويرفض غير المسجلين.

**لو السيرفر وقع، التطبيق بيعمل إيه؟**
Socket.IO بيعمل Reconnect تلقائي. أول ما يرجع، السيرفر بيبعتله
`books:snapshot` بالحالة الحالية، فمش محتاج يرجع يقرأ كل حاجة.

**ليه الكمية بتزيد لما الحجز ينتهي؟**
لأن الحجز حجز نسخة من المخزون. لما محدش يستلمها، النسخة بترجع للمخزون،
والحدث بيتبعت لكل اللوحات عشان الرقم يتحدث.

**إيه الفرق بين الحجز والإعارة؟**
الحجز بيحفظ مكان للطالب لمدة محددة (`RESERVATION_TTL_MINUTES`)، والإعارة
بتبقى بعد الاستلام. في الكود، الحجز بيتحوّل لـ `collected` عند التحقق
من الـ QR، وساعتها النسخة خرجت من المكتبة فعلاً.

---

## 14) اللي اتجرب فعلاً وإيه اللي لأ

### اشتغل واتجرب

- السيرفر بيقوم، و`npm install` بيتم بنجاح (104 باكدج، 0 ثغرات).
- **38 تأكيد** على كل نقاط النهاية بـ curl، كلهم نجحوا: الدخول، رفض
  الباسورد الغلط، الحماية بالتوكن، الحجز، `OUT_OF_STOCK`، منع تكرار الحجز،
  توليد الـ QR، التحقق الناجح، رفض الكود المتعدّل، رفض الكود المستعمل،
  الإلغاء وإرجاع الكمية، CORS، 404، JSON تالف، وجسم أكبر من 100KB.
- **9 تأكيدات** على الاتصال اللحظي: رفض الاتصال من غير توكن، استقبال حدث
  الحجز، واستقبال حدث الإلغاء، وحدث الـ cron.
- **الـ Cron Job اشتغل فعلاً** على حد دقيقة حقيقي: الساعة 12:48:00
  لقى حجز منتهي، حوّله لـ `expired`، رجّع الكمية من 2 لـ 3، وبعت الحدث.
- CORS: أصل مسموح بياخد 204 مع الهيدر، وأصل مرفوض بياخد 403،
  والطلب من غير Origin (موبايل) بيعدي.
- الإنتاج بمفاتيح افتراضية بيرفض يشتغل. بمفاتيح حقيقية بيقوم
  وبيبعت هيدر `Strict-Transport-Security`.
- حد محاولات الدخول: المحاولة الـ 11 بترجع 429.

### ما اشتغلش هنا (لازم تعمليه انتي)

- **كود Flutter ماتشغّلش على جهاز.** مفيش Flutter SDK على الجهاز اللي
  كتبت عليه الملفات، فمفيش تطبيق اتبنى ولا اشتغل على محاكي.
  اللي حصل بدل كده:
  - الخمس ملفات كلهم اتقروا بـ Dart parser (dart format) من غير أي خطأ نحوي.
  - `api_client.dart` و `qr_payload.dart` و `realtime_service.dart`
    اتحللوا بـ `dart analyze` ضد الباكدجات الحقيقية
    (http 1.7.0 و socket_io_client 3.1.6 و hive 2.2.3): **No issues found**.
  - `auth_service.dart` و `offline_queue.dart` اتحللوا بـ `dart analyze`
    ضد hive الحقيقي وواجهات مطابقة للتوقيع الحقيقي لـ hive_flutter
    و connectivity_plus: **No issues found**.
  - ملف المثال (`books_screen_live_example.dart`) بيستورد Flutter،
    فاتفحص نحويًا بس، مش بالـ analyzer.

  أول حاجة تعمليها عندك:
  ```bash
  flutter pub get
  flutter analyze
  ```
  لو طلع خطأ في نسخة باكدج، عدّلي الرقم في `pubspec.yaml`
  (الملاحظات موجودة في `pubspec_additions.yaml`).
- **النشر على Render أو Hostinger ماتنفذش.** الخطوات مكتوبة لكن محتاجة
  حسابك. لو حصل خطأ في النشر، قوليلي وأنا أساعدك.
- **التطبيق نفسه ماتوصلش للسيرفر.** الملفات جاهزة ومترابطة، لكن
  ربط شاشة الدخول وشاشة الكتب لسه شغل عندك (الخطوات في القسم 10).

### ملاحظات للمستقبل

- البيانات متخزنة في ملف JSON. كويس للمشروع الجامعي، مش كويس لتطبيق حقيقي.
  البديل: PostgreSQL، والكود منظّم عشان التبديل يبقى في `db.js` بس.
- التوكن متخزن في Hive، وده مش مشفّر. للإنتاج استخدمي
  `flutter_secure_storage`.
- مفيش Roles. كل حساب بيقدر يعمل كل حاجة. لو المشروع كبر، محتاجة
  تفريقي بين admin و member في الـ JWT.
