# تشغيل سيرفر دليل على النت — HTTPS و CORS وقاعدة البيانات

الملف ده بيشرح إزاي السيرفر (`Daleel.Api`) يطلع من لابتوب سارة ويشتغل على استضافة حقيقية
بـ HTTPS، وإزاي التطبيق يكلّمه من أي موبايل.

كل اللي هنا اتعمل على برانش `deploy-ready`. الـ `master` ما اتلمسش.

---

## ١. إيه اللي اتغيّر

| قبل | بعد |
|---|---|
| السيرفر بيشتغل بـ `dotnet run` على لابتوب سارة بس | فيه `Dockerfile`، فأي استضافة بتشغّل كونتينرز تقدر تشغّله |
| الـ connection string مكتوب جوه `appsettings.json` وبيرجع للابتوب `SARA-ELSAKA` | الـ connection string جه من environment variable، ومفيش أي سر مكتوب في الريبو |
| مفتاح الـ JWT وسر الـ QR وباسورد الأدمن مكتوبين في الريبو | كلهم من environment variables، والسيرفر بيرفض يشتغل في Production لو ناقصين |
| SQL Server | PostgreSQL (متاح مجانًا على استضافات كتير). SQL Server لسه مدعوم للتشغيل على اللابتوب |
| `AllowAnyOrigin()` — أي موقع يقدر ينادي الـ API | CORS مقفول على origins محددة بنحددها |
| مفيش HTTPS | HTTPS من الاستضافة نفسها + HSTS |

---

## ٢. المتغيرات اللي السيرفر بيقراها

| المتغير | إلزامي؟ | إيه ده |
|---|---|---|
| `DB_PROVIDER` | لأ (افتراضي `postgres`) | `postgres` أو `sqlserver` |
| `DATABASE_URL` | **أيوه** | connection string بتاع قاعدة البيانات. بيقبل شكل `postgres://user:pass@host/db?sslmode=require` زي ما Neon وSupabase بيدّوه، أو الشكل العادي `Host=...;Database=...;Username=...;Password=...` |
| `JWT_KEY` | **أيوه** | مفتاح توقيع الـ JWT، **٣٢ حرف على الأقل**، عشوائي. مينفعش يكون `change-me` |
| `QR_SECRET` | **أيوه** | سر توقيع الـ QR، ١٦ حرف على الأقل |
| `SEED_ADMIN_PASSWORD` | **أيوه أول مرة** | باسورد أول حساب أدمن (`admin@daleel.app`). بيتستخدم مرة واحدة بس وقت إنشاء الحساب |
| `CORS_ORIGINS` | لأ | origins مسموح لها تنادي الـ API من متصفح، مفصولة بفاصلة |
| `PORT` | لأ | الاستضافة بتحدده لوحدها، والسيرفر بيقراه ويسمع عليه |
| `ASPNETCORE_ENVIRONMENT` | لأ | `Production` على الاستضافة |

`DATABASE_URL` كمان ممكن تتكتب `ConnectionStrings__DefaultConnection` — نفس المعنى.

> **مهم:** بعد أول تشغيل، غيّري `SEED_ADMIN_PASSWORD` أو امسحيه من إعدادات الاستضافة — السيرفر مش بيستخدمه تاني طالما فيه أدمن في الداتابيز.

---

## ٣. الطريقة الموصى بها: Render + Neon (مجانًا بالكامل)

### أ) قاعدة البيانات على Neon

1. افتحي [neon.com](https://neon.com) واعملي حساب (مجاني، ومش محتاج كارت).
2. **New Project** → اختاري أقرب region (مثلًا `AWS eu-central-1` لو الاستضافة في أوروبا).
3. من صفحة المشروع، **Connect** → انسخي الـ connection string. شكله كده:

   ```
   postgresql://user:password@ep-xxx.eu-central-1.aws.neon.tech/neondb?sslmode=require
   ```

   ده اللي هيحط في `DATABASE_URL` زي ما هو، بدون تعديل.

### ب) السيرفر على Render

1. افتحي [render.com](https://render.com) واعملي حساب بـ GitHub (مجاني، ومش محتاج كارت).
2. **New** → **Web Service** → اختاري ريبو `software-project`.
3. في الإعدادات:
   - **Branch:** `deploy-ready`
   - **Language / Runtime:** `Docker`
   - **Instance Type:** `Free`
   - **Region:** `Frankfurt` (أو الأقرب)
   - **Health Check Path:** `/api/health`
4. **Environment Variables** — ضيفي دول:

   | Key | Value |
   |---|---|
   | `DATABASE_URL` | الـ connection string اللي نسختيها من Neon |
   | `JWT_KEY` | سلسلة عشوائية طويلة (٣٢ حرف أو أكتر) |
   | `QR_SECRET` | سلسلة عشوائية تانية |
   | `SEED_ADMIN_PASSWORD` | باسورد الأدمن اللي انتي عايزاها |
   | `CORS_ORIGINS` | سيبيها فاضية لو التطبيق موبايل بس (شرحها تحت) |

   لتوليد سلسلة عشوائية: Render نفسها فيها زر **Generate** جنب أي قيمة.
5. **Create Web Service** واستني البيلد (٥–١٠ دقايق أول مرة).
6. هتاخدي لينك زي `https://daleel-api-xxxx.onrender.com` — ده عنوان السيرفر بـ HTTPS.

> فيه ملف `render.yaml` في الريبو فيه نفس الإعدادات، فلو حبيتي تستخدمي **New → Blueprint** بدل الخطوات اليدوية، هيقرا منه ويطلب منك القيم اللي مش في الريبو.

### ج) اتأكدي إنه شغال

```bash
curl https://daleel-api-xxxx.onrender.com/api/health
# {"status":"ok","time":"...","books":5,"reservations":0}

curl -X POST https://daleel-api-xxxx.onrender.com/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@daleel.app","password":"الباسورد اللي حطيتيه"}'
```

لو الأول رجع بعد ~دقيقة، ده طبيعي: الخطة المجانية بتنام بعد ١٥ دقيقة من غير زيارات،
وأول طلب بيصحّيها في حوالي دقيقة.

---

## ٤. ربط التطبيق بالسيرفر الجديد

التطبيق بيقرا عنوان السيرفر من `API_BASE_URL` (شوفي `lib/core/network/api_client.dart`):

```bash
flutter run --dart-define=API_BASE_URL=https://daleel-api-xxxx.onrender.com
```

وللـ APK:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://daleel-api-xxxx.onrender.com
```

لو خلّيتي القيمة الافتراضية، التطبيق هيفضل يدوّر على `http://10.0.2.2:4000` (المحاكي) ومش هيلاقي حاجة.

---

## ٥. CORS — مين مسموح له ينادي الـ API من متصفح

قبل كده كان `AllowAnyOrigin()`، يعني أي موقع على النت يقدر ينادي الـ API بتاعنا من متصفح الزائر.

دلوقتي:

- **تطبيق الموبايل (Flutter على أندرويد/iOS) مش متأثر خالص** — الـ CORS حاجة بتاعة المتصفحات بس، والتطبيق مش بيبعت `Origin`.
- **نسخة الويب من Flutter** محتاجة الـ origin بتاعها في `CORS_ORIGINS`، مثلًا:

  ```
  CORS_ORIGINS=https://daleel-web.onrender.com,http://localhost:3000
  ```

- لو سببتيها فاضية، المتصفحات مش هتقدر تنادي الـ API (والتطبيق شغال عادي).
- `CORS_ORIGINS=*` معناها "أي origin" — للتجربة السريعة بس، مش للتسليم.

الـ SignalR hub (`/hubs/realtime`) شغال بنفس السياسة دي، ومجرّب معاها.

---

## ٦. تشغيل محلي — نفس البيئة بالظبط

```bash
docker compose up --build
```

ده بيقوم قاعدة PostgreSQL + الـ API على `http://localhost:4000`، بنفس إعدادات الإنتاج
(باسورد محلي للتطوير بس، مش سر حقيقي).

من غير Docker، لو عندك PostgreSQL مثبت:

```bash
DB_PROVIDER=postgres \
DATABASE_URL="Host=localhost;Port=5432;Database=daleel;Username=daleel;Password=..." \
dotnet run --project Daleel.Api
```

ولو عايزة تفضلي على SQL Server على اللابتوب (زي ما كان):

```bash
DB_PROVIDER=sqlserver \
ConnectionStrings__DefaultConnection="Server=localhost;Database=DaleelDb;Trusted_Connection=True;TrustServerCertificate=True" \
dotnet run --project Daleel.Api
```

---

## ٧. قاعدة البيانات: ليه PostgreSQL

المشكلة الأصلية: `Server=SARA-ELSAKA;Trusted_Connection=True` — ده SQL Server على جهاز
سارة بالـ Windows Authentication، ومستحيل يشتغل على استضافة كونتينرز مجانية.
ولا استضافة كونتينرز مجانية بتوفّر SQL Server (محتاج ٢ جيجا رام على الأقل، والخطط المجانية بتدّي ٥١٢ ميجا).

البدائل اللي بحثنا فيها (أسعار ديسمبر ٢٠٢٦):

| الخيار | التكلفة | الملاحظات |
|---|---|---|
| **PostgreSQL على Neon** | مجاني — ١ جيجا تخزين، ١٠٠ ساعة حساب شهريًا، مفيش حد زمني | مش محتاج كارت، بيصحّى لوحده بعد الخمول. **ده اللي اتجهزناه** |
| Render Postgres | مجاني لكن **بينتهي بعد ٣٠ يوم** | مش مناسب لمشروع هيتسلّم بعد شهر |
| Azure SQL Database (free tier) | مجاني — ١٠٠ ألف vCore-second + ٣٢ جيجا شهريًا، لمدى عمر الاشتراك | محتاج كارت بنكي، وأعقد في الإعداد. بديل معقول لو فضّلتي SQL Server |
| MonsterASP.NET | مجاني — موقع + قاعدة MSSQL ١ جيجا + ٢٥٦ ميجا رام | استضافة Windows/IIS، بدون كارت. بتخليكي تفضلي على SQL Server من غير أي تعديل كود |
| Railway | ٥ دولار رصيد شهري (خطة Hobby) | بيقدر يشغّل كونتينر، وممكن يبقى مجاني فعليًا لمشروع صغير |

**القرار:** PostgreSQL على Neon + Render.

**ليه؟**

1. مجاني بالكامل ومن غير كارت، ومش بينتهي بوقت.
2. الـ `Dockerfile` بيشتغل على أي استضافة تانية من غير تغيير — مش مربوط بـ Render.
3. أي استضافة مجانية بتوفّر PostgreSQL، ومفيش ولا واحدة بتوفّر SQL Server.
4. نفس القاعدة بتشتغل محليًا بـ `docker compose`، فمفيش فرق بين جهازك والاستضافة.

**إيه اللي اتغير في الكود بسبب كده:**

- الباكدج: `Microsoft.EntityFrameworkCore.SqlServer` اتضاف له `Npgsql.EntityFrameworkCore.PostgreSQL`، والـ provider بيتختار من `DB_PROVIDER`.
- الـ check constraint والـ filtered index في `DaleelDbContext` بقوا بيتكتبوا بصيغة الـ provider المستخدم (أقواس مربعة لـ SQL Server، علامات تنصيص لـ Postgres).
- الـ migrations بقت لـ PostgreSQL (`Migrations/20261222210432_InitialPostgres.cs`). الـ migrations القديمة بتاعة SQL Server اتشالت من البرانش ده (موجودة في `master` لو احتجتيها).
- على SQL Server المحلي، الجداول بتتعمل بـ `EnsureCreated` بدل الـ migrations.

---

## ٨. الـ Cron Job على الاستضافة

مش محتاجة تعملي cron job على الاستضافة خالص. مهمة انتهاء الحجوزات (`ExpiryBackgroundJob`)
شغالة جوه التطبيق نفسه كـ `BackgroundService`، بتفحص كل دقيقة، وبتبعت التحديث اللحظي
على الـ SignalR لما حجز ينتهي.

يعني: أي استضافة بتشغّل الـ API، الـ job شغال معاها تلقائيًا. الطريقة القديمة
(`cron` على لينكس أو Task Scheduler على ويندوز) مش محتاجة.

> ملاحظة للديمو: على الخطة المجانية السيرفر بينام بعد ١٥ دقيقة خمول، والـ job بينام معاه.
> لو الدكتور هيجرّب بعد سكون طويل، افتحي لينك `/api/health` قبل الديمو بدقيقة.

---

## ٩. HTTPS

- الاستضافة بتوفّر شهادة TLS مجانية على الدومين بتاعها (`*.onrender.com`)، ومش محتاجة أي إعداد مننا.
- السيرفر نفسه شغال HTTP جوه الكونتينر، وبيقرا `X-Forwarded-Proto` عشان يعرف إن الزائر جاي على HTTPS (عن طريق `UseForwardedHeaders`).
- `UseHsts()` شغال في Production، فالمتصفح بيفضل على HTTPS.
- الـ forwarded headers كمان بيخلّوا الـ rate limiter بتاع تسجيل الدخول يشوف IP الزائر الحقيقي بدل IP البروكسي — قبل كده كان كل الزوار بيتحسبوا IP واحد.

لو حبيتي دومين خاص: Render → Settings → Custom Domain، وضيفي الـ CNAME عند مزوّد الدومين.

---

## ١٠. ملاحظات أمان

- مفيش أي سر في الريبو. `appsettings.json` فيه القيم غير السرية بس.
- السيرفر بيرفض يشتغل في Production لو `JWT_KEY` ناقص أو أقل من ٣٢ حرف أو فيه `change-me`، وكمان لو محتاج يعمل أول أدمن ومفيش `SEED_ADMIN_PASSWORD`.
- سطر طباعة بيانات الدخول في اللوج وقت التشغيل اتشال.
- غيّري باسورد الأدمن بعد أول تسجيل دخول، وامسحي `SEED_ADMIN_PASSWORD` من إعدادات الاستضافة.

---

## ١١. مشاكل شائعة

| المشكلة | السبب والحل |
|---|---|
| أول طلب بياخد دقيقة | الخطة المجانية نايمة. عادي، أو ارفعي الخطة لـ Starter بـ ٧ دولار شهريًا |
| `JWT_KEY is missing or too weak` | المتغير مش متضاف أو أقل من ٣٢ حرف |
| `SEED_ADMIN_PASSWORD is missing` | الداتابيز فاضية ومفيش باسورد للأدمن. ضيفي المتغير وأعيدي النشر |
| `Database is not ready (attempt 1/5)` في اللوج | السيرفر بيحاول تاني لوحده. لو فضل، الـ `DATABASE_URL` غلط أو محتاج `sslmode=require` |
| المتصفح بيقول CORS error | ضيفي origin الموقع في `CORS_ORIGINS` من غير `/` في الآخر |
| التطبيق مش بيلاقي السيرفر | `--dart-define=API_BASE_URL=https://...` وقت التشغيل أو البيلد |
