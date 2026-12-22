# الجزء بتاع الشبكة في مشروع «دليل»

ده الجزء اللي انتي مسؤولة عنه في المشروع: طبقة الشبكة اللي كانت ناقصة خالص.
المشروع كان واجهات حلوة بس كل البيانات جواه ثابتة، وتسجيل الدخول بيقبل أي حاجة.
الملفات اللي هنا بتحوّله لتطبيق حقيقي: سيرفر، تسجيل دخول، حجز بينقّص الكمية،
QR مستحيل يتزوّر، تحديث لحظي، وحجز بيشتغل والنت فاصل.

**النسخة الأولى من الشغل ده كانت سيرفر Node.js.** بعد كده الفريق حوّل السيرفر
لـ C#، والملف ده بيوصف **اللي موجود في الكود دلوقتي فعلاً**: `Daleel.Api`
سيرفر ASP.NET Core، و`lib/core/network/` طبقة الشبكة في تطبيق Flutter.

آخر تحديث: ٢٢ ديسمبر ٢٠٢٦.

---

## المحتويات

| المسار | إيه ده |
|---|---|
| `Daleel.Api/` | السيرفر كامل (ASP.NET Core + SignalR + EF Core) |
| `Daleel.Api/Program.cs` | نقطة البداية: CORS، الـ JWT، الـ SignalR، ترحيل قاعدة البيانات، معالج الأخطاء |
| `Daleel.Api/Controllers/AuthController.cs` | تسجيل الدخول وإصدار الـ JWT |
| `Daleel.Api/Controllers/BooksController.cs` | الكتب |
| `Daleel.Api/Controllers/ReservationsController.cs` | الحجز، نقص الكمية، الـ QR، التحقق، الإلغاء |
| `Daleel.Api/Controllers/AdminController.cs` | تشغيل مهمة انتهاء الحجوزات فورًا (للديمو) |
| `Daleel.Api/Controllers/HealthController.cs` | فحص إن السيرفر شغال |
| `Daleel.Api/Services/QrService.cs` | توليد والتحقق من الـ QR الموقّع |
| `Daleel.Api/Services/TokenService.cs` | إصدار الـ JWT |
| `Daleel.Api/Services/PasswordService.cs` | تشفير الباسورد (PBKDF2) |
| `Daleel.Api/Services/LoginRateLimiter.cs` | حد محاولات الدخول |
| `Daleel.Api/Services/RealtimeNotifier.cs` | بث أحداث الـ SignalR |
| `Daleel.Api/Services/ReservationExpiryService.cs` | تحرير الحجوزات اللي عدّى معادها |
| `Daleel.Api/Hubs/DaleelHub.cs` | الـ Hub بتاع الـ SignalR على `/hubs/realtime` |
| `Daleel.Api/Jobs/ExpiryBackgroundJob.cs` | المهمة اللي بتشتغل كل دقيقة |
| `Daleel.Api/Data/DaleelDbContext.cs` | تعريف الجداول والقيود |
| `Daleel.Api/Data/DbSeeder.cs` | بيانات البداية (أدمن + ٥ كتب) |
| `Daleel.Api/Migrations/` | ترحيلات قاعدة البيانات |
| `Daleel.Api/appsettings.json` | الإعدادات: البورت، الاتصال بقاعدة البيانات، مفاتيح الـ JWT والـ QR |
| `lib/core/network/` | ملفات الشبكة اللي التطبيق بيستخدمها |
| `lib/core/network/api_client.dart` | عميل HTTP + عنوان السيرفر |
| `lib/core/network/auth_service.dart` | تسجيل الدخول وحفظ التوكن |
| `lib/core/network/realtime_service.dart` | الاتصال بالـ SignalR واستقبال الأحداث |
| `lib/core/network/offline_queue.dart` | طابور الحجز وقت انقطاع النت |
| `lib/core/network/qr_payload.dart` | قراءة محتوى الـ QR على الموبايل |

---

## 1) تشغيل السيرفر على جهازك

### اللي محتاجاه قبل أي حاجة

| الحاجة | ليه |
|---|---|
| **.NET 10 SDK** | المشروع مستهدف `net10.0` (شوف `Daleel.Api.csproj`) |
| **SQL Server** | البيانات بقت في قاعدة بيانات، مش في ملف JSON زي الأول |
| **تعديل connection string** | اللي في `appsettings.json` مربوط بجهاز سارة، مش هيشتغل عندك |

### الخطوات

```bash
cd Daleel.Api
dotnet restore
dotnet run
```

هتلاقي في التيرمنال:

```
========================================
  Daleel API is running on http://localhost:4000
  Login: admin@daleel.app / Admin@1234
========================================
```

جرّبي في المتصفح: <http://localhost:4000/api/health>

### أهم نقطة: الـ connection string

في `appsettings.json`:

```json
"ConnectionStrings": {
  "DefaultConnection": "Server=SARA-ELSAKA;Database=DaleelDb;Trusted_Connection=True;TrustServerCertificate=True;MultipleActiveResultSets=true"
}
```

`Server=SARA-ELSAKA` ده اسم جهاز سارة على الشبكة. يعني:

- **على جهاز سارة:** بيشتغل زي ما هو، بشرط إن SQL Server شغال عنده.
- **على أي جهاز تاني:** لازم تغيّري السطر ده الأول، وإلا السيرفر هيقوم
  وبعدين يقع أول ما يحاول يفتح قاعدة البيانات.

مثال لجهازك:

```json
"Server=localhost;Database=DaleelDb;Trusted_Connection=True;TrustServerCertificate=True"
```

أو لو SQL Server عندك بيستخدم يوزر وباسورد:

```json
"Server=localhost;Database=DaleelDb;User Id=sa;Password=********;TrustServerCertificate=True"
```

> **مهم للدكتور:** `Trusted_Connection=True` معناها إن السيرفر بيدخل قاعدة
> البيانات بحساب الويندوز اللي شغّال عليه. فلو شغّلتي السيرفر على جهاز
> مستخدم تاني، محتاجة تصلح السطر ده.

### قاعدة البيانات بتتعمل لوحدها

مش محتاجة تعملي حاجة يدويًا. أول ما السيرفر يقوم بيعمل حاجتين:

1. `db.Database.Migrate()` — بيعمل قاعدة `DaleelDb` والجداول لو مش موجودة،
   وبيطبّق أي ترحيل جديد.
2. `DbSeeder.Seed()` — لو الجداول فاضية، بيضيف الأدمن والكتب الخمسة.

### بيانات الدخول

```
admin@daleel.app
Admin@1234
```

موجودة في `appsettings.json` تحت `Seed`. غيّريها قبل أي نشر حقيقي.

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

# كود الـ QR بتاع الحجز (الكود شكله RES-0001)
curl -s http://localhost:4000/api/reservations/RES-0001/qr \
  -H "Authorization: Bearer $TOKEN" | jq
```

---

## 2) نقاط النهاية

| الطريقة | المسار | محتاج توكن؟ | بيعمل إيه |
|---|---|---|---|
| GET | `/api/health` | لأ | فحص إن السيرفر شغال + عدد الكتب والحجوزات |
| POST | `/api/auth/login` | لأ | بيرجّع JWT + بيانات الأدمن |
| GET | `/api/auth/me` | آه | يتأكد إن التوكن لسه شغال |
| GET | `/api/books` | لأ | كل الكتب بكمياتها |
| GET | `/api/books/{id}` | لأ | كتاب واحد |
| POST | `/api/reservations` | آه | حجز جديد + نقص الكمية |
| GET | `/api/reservations` | آه | كل الحجوزات (`?status=active`) |
| GET | `/api/reservations/{code}` | آه | حجز واحد |
| GET | `/api/reservations/{code}/qr` | آه | نص الـ QR الموقّع |
| POST | `/api/reservations/verify` | آه | التحقق من كود QR |
| PATCH | `/api/reservations/{code}/cancel` | آه | إلغاء + إرجاع الكمية |
| POST | `/api/admin/run-expiry` | آه | تشغيل مهمة الانتهاء فورًا (للديمو) |

**رقم الحجز** بقى شكله `RES-0001`: رقم صحيح في قاعدة البيانات بيتعرض
بالشكل ده (`ReservationCode.ToCode`)، والمسارات بتاخد الشكل ده مش رقم عادي.

### شكل الردود

مش كل المسارات بترجّع نفس الشكل، وده مهم تعرفيه:

```jsonc
// POST /api/auth/login  (200)
{ "token": "...", "tokenType": "Bearer", "expiresIn": "2h",
  "admin": { "id": 1, "name": "أسماء خميس", "email": "admin@daleel.app", "role": "admin" } }

// GET /api/auth/me  (200)
{ "admin": { "id": 1, "name": "...", "email": "...", "role": "admin" } }

// GET /api/books  (200)
{ "count": 5, "books": [ { "id": "BK-01", "title": "أرض زيكولا", "author": "...",
  "publisher": "...", "category": "روايات", "price": 150,
  "totalQuantity": 3, "availableQuantity": 3, "isAvailable": true } ] }

// POST /api/reservations  (201)
{ "reservation": { "id": "RES-0001", "bookId": "BK-01", "bookTitle": "...",
  "userName": "...", "userPhone": null, "clientRequestId": null,
  "status": "active", "createdAt": "...", "expiresAt": "...",
  "collectedAt": null, "cancelledAt": null, "expiredAt": null },
  "book": { "id": "BK-01", "title": "...", "availableQuantity": 2, "totalQuantity": 3 } }

// GET /api/reservations/{code}/qr  (200)
{ "reservationId": "RES-0001", "bookId": "BK-01", "qrData": "eyJyaWQiOi...",
  "payload": { "rid": "RES-0001", "bid": "BK-01", "exp": 1797339740, "n": "a1b2c3" },
  "expiresAt": "...", "ttlSeconds": 900 }

// POST /api/reservations/verify  (200 نجاح)
{ "valid": true, "reservation": { ... } }

// POST /api/admin/run-expiry  (200)
{ "ranAt": "...", "expiredCount": 0, "expired": [] }
```

### أخطاء متوقعة ومقصودة

| الحالة | الكود | error / reason |
|---|---|---|
| حجز كتاب كميته صفر | 409 | `OUT_OF_STOCK` |
| توكن ناقص أو غلط | 401 | `UNAUTHORIZED` |
| التوكن انتهت صلاحيته | 401 | `TOKEN_EXPIRED` |
| إيميل أو باسورد غلط | 401 | `INVALID_CREDENTIALS` |
| ١١ محاولة دخول في ٥ دقايق | 429 | `TOO_MANY_ATTEMPTS` |
| بيانات ناقصة (إيميل/باسورد، أو رقم كتاب/اسم) | 400 | `VALIDATION` |
| كتاب مش موجود | 404 | `BOOK_NOT_FOUND` |
| حجز مش موجود | 404 | `RESERVATION_NOT_FOUND` |
| طلب QR لحجز مش نشط | 409 | `NOT_ACTIVE` |
| كود QR مش صالح | 400 | `MALFORMED` |
| كود QR متعدّل | 400 | `BAD_SIGNATURE` |
| كود QR منتهي | 410 | `EXPIRED` |
| كود QR لكتاب تاني | 400 | `BOOK_MISMATCH` |
| كود اتحقّق منه قبل كده | 409 | `ALREADY_COLLECTED` |
| مسار مش موجود | 404 | `NOT_FOUND` |
| خطأ غير متوقع في السيرفر | 500 | `INTERNAL` |

**ملاحظة شكل الرد:** الأخطاء العادية بترجع `{ "error": "...", "message": "..." }`.
لكن `POST /api/reservations/verify` بيرجّع شكل تاني:
`{ "valid": false, "reason": "...", "message": "..." }` — لأن رد التحقق
بيوصف نتيجة فحص، مش خطأ في الطلب. خدي بالك من الفرق ده في التطبيق.

كل رسائل الخطأ مكتوبة بالعربي جوه السيرفر، فالتطبيق بيعرضها زي ما هي.

---

## 3) الـ QR الموقّع: إزاي مستحيل حد يزوّره

ده أهم جزء في المناقشة، خدي وقتك فيه.

### اللي بيتحط جوه صورة الـ QR

```
eyJyaWQiOiJSRVMtMDAwMSIsImJpZCI6IkJLLTAzIiwiZXhwIjoxNzk3MzM5NzQwLCJuIjoiYTFiMmMzIn0.3f9c2a...
```

النص بيتقسم على **نقطة** (`.`) لجزئين:

- **اللي قبل النقطة:** بيانات الحجز — JSON محوّل لـ base64url.
- **اللي بعد النقطة:** التوقيع — HMAC-SHA256 على الجزء الأول، محوّل هو كمان لـ base64url.

الجزء الأول لما تفكيه بيطلع JSON بالشكل ده:

```json
{"rid":"RES-0001","bid":"BK-03","exp":1797339740,"n":"a1b2c3"}
```

- `rid` رقم الحجز
- `bid` رقم الكتاب
- `exp` وقت انتهاء الكود (Unix timestamp بالثواني)
- `n` قيمة عشوائية، عشان كل كود يطلع مختلف حتى لنفس الحجز

الجزء التاني هو توقيع: `HMAC-SHA256` للجزء الأول بمفتاح `Qr:Secret`
الموجود في `appsettings.json` على السيرفر بس.

### ليه محدش يقدر يزوّره

1. **المفتاح مش موجود في التطبيق.** التطبيق بيستلم النص جاهز وبيعرضه،
   ومش عارف يوقّع حاجة بنفسه.
2. **أي تعديل بيبوّظ التوقيع.** لو غيّرتي `RES-0001` لـ `RES-0002`،
   الجزء الأول بيتغيّر، والتوقيع المتوقع بيتغيّر كله، فالمقارنة بتفشل
   وبيرجع `BAD_SIGNATURE`.
3. **المقارنة آمنة ضد التوقيت.** بنستخدم `CryptographicOperations.FixedTimeEquals`،
   عشان محدش يقدر يستنتج التوقيع من فرق سرعة الرد.
4. **مفيش لينك.** الـ QR مش `https://...` يفتح حاجة لوحده.
   حتى لو نسخته وزرته، مفيش أي حاجة بتحصل من غير السيرفر.
5. **وقت صلاحية قصير.** ١٥ دقيقة افتراضيًا (`Qr:TtlSeconds = 900`).
6. **بيتحرق بعد أول استخدام.** أول تحقق ناجح بيحوّل الحجز لـ `collected`،
   وأي محاولة تانية بترجع `ALREADY_COLLECTED`.

### كود الـ QR في السيرفر

`Services/QrService.cs`:

- `BuildPayload()` — بيعمل `{ rid, bid, exp, n }` بوقت انتهاء جديد ونونس عشوائي.
- `Sign()` — بيحوّل الـ JSON لـ base64url، ويوقّعه بـ HMAC-SHA256،
  ويرجّع `payload.signature`.
- `Verify()` — بيفصل الجزءين، يتأكد من التوقيع الأول، وبعد كده يفك الـ JSON،
  وبعد كده يتأكد إن الوقت لسه ما عدّاش. الترتيب ده مقصود: التوقيع قبل أي قراءة
  للبيانات.

`base64url` مقصود برضه: `+` و `/` و `=` مش مناسبين للنص اللي بيتحط في الـ QR.

> **نقطة أمنية مهمة:** المفتاح الافتراضي في `appsettings.json` هو
> `daleel-qr-secret-change-me`، ومكتوب في الريبو. أي حد شاف الريبو يقدر
> يوقّع كود. لازم يتغيّر قبل التسليم.

---

## 4) التحديث اللحظي (SignalR)

المشكلة: لو ٣ موظفين فاتحين شاشة الكتب، وواحد حجز آخر نسخة من كتاب،
التانيين هيفضلوا شايفين إنها متاحة لحد ما يعملوا Refresh.

الحل: قناة مفتوحة بين السيرفر وكل الأجهزة. الأول كانت Socket.IO، ودلوقتي
بقت **SignalR** — نفس الفكرة، بس هي الحل الأصلي بتاع .NET فمش محتاجين
مكتبة زيادة على السيرفر.

```
client 1 ──┐
client 2 ──┼── SignalR ──> Server ──> book:quantity to all
client 3 ──┘
```

- العنوان: `/hubs/realtime` (`app.MapHub<DaleelHub>` في `Program.cs`).
- الـ Hub نفسه محمي بـ `[Authorize]`: أي اتصال من غير توكن بيترفض.
- التوكن بيوصل في الـ query string باسم `access_token`، والـ `Program.cs`
  بيقراه في `OnMessageReceived` — ده اللي عميل SignalR بيعمله تلقائيًا،
  لأن الـ WebSocket مش بيبعت هيدرات مع أول اتصال.
- أول ما يتصل بياخد `books:snapshot` بالحالة الحالية
  (`DaleelHub.OnConnectedAsync`).

### الأحداث اللي السيرفر بيبعتها فعلاً

| الحدث | إمتى | الشكل |
|---|---|---|
| `books:snapshot` | أول ما الاتصال يتفتح، للاتصال ده بس | `{ "books": [ ...BookDto ] }` |
| `book:quantity` | أي تغيير في كمية أي كتاب | `{ bookId, title, availableQuantity, totalQuantity, reason, reservationId, at }` |
| `reservation:collected` | بعد تحقق QR ناجح | `ReservationDto` كامل |
| `reservation:cancelled` | بعد إلغاء حجز | `ReservationDto` كامل |

شكل `book:quantity`:

```json
{
  "bookId": "BK-04",
  "title": "أساسيات الشبكات",
  "availableQuantity": 1,
  "totalQuantity": 2,
  "reason": "reservation",
  "reservationId": "RES-0001",
  "at": "2026-12-22T20:47:24.314Z"
}
```

`reason` بتكون `reservation` أو `cancel` أو `expire`.

### أهم فرق بين Node و C# هنا

في Node كان فيه حدث مخصوص اسمه `reservation:created` بيتبعت أول ما حجز جديد
يتعمل. **في C# مفيش الحدث ده.** الحجز الجديد بيوصل للشاشات على شكل
`book:quantity` بـ `reason = "reservation"` ومعاه `reservationId`،
يعني الشاشة اللي عايزة تعرف إن فيه حجز جديد لازم تسمع على `book:quantity`
وتبص على الـ `reason`.

كمان مفيش `reservation:expired`: لما الحجز ينتهي، السيرفر بيبعت
`book:quantity` بـ `reason = "expire"` بس.

عندك حدثين صريحين للحجز: `reservation:collected` و `reservation:cancelled`.
لو حبيتي الشكل يبقى أوضح في المناقشة، أسهل تحسين إن سارة تضيف
`reservation:created` في `ReservationsController.Create` جنب سطر
`BookQuantityChangedAsync` — التعديل سطر واحد في السيرفر.

### في التطبيق

`realtime_service.dart`:

- بيبني الاتصال على `NetworkConfig.baseUrl + '/hubs/realtime'`.
- بيبعت التوكن من `accessTokenFactory`، وبيفضّل WebSocket مباشرة
  (`transport: WebSockets` و `skipNegotiation: true`).
- `withAutomaticReconnect()` — بيعيد المحاولة لوحده لو النت قطع.
- بيحوّل `books:snapshot` لأحداث عادية بـ `reason = "snapshot"`،
  فالواجهة بتتعامل مع كل حاجة من نفس الستريم.
- `quantityUpdates` — ستريم أحداث الكمية، وكل شاشة تسمع عليه.
- `reservationEvents` — ستريم أحداث الحجز (`reservation:collected`
  و `reservation:cancelled`، وكمان `reservation:created` و
  `reservation:expired` لو السيرفر بعتهم يومًا ما).
- `connectionChanges` — ستريم حالة الاتصال، عشان الشاشة تعرض «متصل / مش متصل».

> **ملاحظة:** `skipNegotiation: true` معناها إن التطبيق بيروح على WebSocket
> مباشرة من غير ما يسأل السيرفر الأول. أسرع، بس لو الشبكة منعت الـ WebSocket
> (زي شبكات جامعات كتير) مش هيبقى فيه بديل تلقائي. لو حصل ده في الديمو،
> الحل إنك تشيلي `skipNegotiation` وتسيبي SignalR ينزّل لـ long polling لوحده.

### سؤال متوقع: ليه SignalR مش Firebase؟

Firebase Realtime شغال برضه، بس محتاج حساب ومشروع على جوجل،
وإحنا عندنا سيرفر خاص بينا. SignalR بيعمل نفس الشغل، وجاي مع ASP.NET Core
من غير مكتبة زيادة، وبيدعم WebSocket وأشكال بديلة تلقائيًا.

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

ده اسمه **Idempotency**. في `ReservationsController.Create` أول حاجة بيعملها
السيرفر بعد ما يفتح الـ transaction: يدوّر على `ClientRequestId` في الحجوزات.
لو لقاه، بيرجّع 200 ومعاه الحجز القديم و`duplicate: true`.

والضمان الحقيقي في قاعدة البيانات: فيه **unique index** على العمود ده
(بس على القيم اللي مش null):

```csharp
entity.HasIndex(reservation => reservation.ClientRequestId)
    .IsUnique()
    .HasFilter("[ClientRequestId] IS NOT NULL");
```

يعني حتى لو طلبين وصلوا في نفس اللحظة، قاعدة البيانات نفسها هترفض
التكرار. الـ index ده هو اللي بيمنع الحجز المكرر، مش الكود بس.

---

## 6) CORS و HTTPS

### CORS: مين مسموح له يكلم السيرفر من المتصفح

المتصفح بيمنع أي صفحة من دومين تاني تقرأ رد السيرفر إلا لو السيرفر
قال «أنا موافق» في هيدر `Access-Control-Allow-Origin`.

في `Program.cs`:

```csharp
options.AddDefaultPolicy(policy =>
    policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod());
```

- **مفتوح للكل دلوقتي.** أي دومين يقدر يكلم السيرفر من المتصفح.
  ده مقصود في مرحلة التطوير عشان الويب والموبايل والمحاكي يشتغلوا من غير
  ما نلف على دومين دومين، بس **مش مناسب للإنتاج**. في الإنتاج المفروض
  تكتبي دومين لوحة الإدارة بالظبط:

  ```csharp
  policy.WithOrigins("https://daleel-admin.web.app")
        .AllowAnyHeader()
        .AllowAnyMethod();
  ```

- **مفيش `AllowCredentials`.** مش محتاجينه، لأننا بنستخدم `Bearer` token
  في الهيدر مش كوكيز. وده كمان بيمنع مشكلة معروفة مع `*`.

### HTTPS

الكود دلوقتي بيشتغل على HTTP بس: `"Urls": "http://0.0.0.0:4000"`،
ومفيش `UseHttpsRedirection` ولا هيدر HSTS.

- **على جهازك أثناء التطوير:** عادي جدًا، مفيش مشكلة.
- **بعد النشر:** لازم HTTPS، لأن التوكن بيمشي في هيدر `Authorization`
  على كل طلب، ولو على HTTP أي حد على نفس الشبكة يقدر يقراه.

الطريقة المعتادة في .NET: السيرفر يفضل HTTP جوه، وnginx أو أي reverse proxy
قبله هو اللي بيشيل شهادة الـ HTTPS. ساعتها محتاجة `UseForwardedHeaders`
عشان السيرفر يعرف إن الطلب الأصلي كان https.

---

## 7) النشر: الوضع الحالي

**السيرفر لسه ما اتنشرش على النت.** ده مش نقص في الكود، ده خطوة لسه
ما اتعملتش، ولازم تتعمل قبل التسليم عشان أي حد غير سارة يقدر يفتح التطبيق.

### اللي بيحصل دلوقتي

- السيرفر بيشتغل على جهاز سارة بس.
- قاعدة البيانات SQL Server على نفس الجهاز.
- الـ connection string مكتوب فيه اسم الجهاز (`SARA-ELSAKA`)، فمفيش نسخة
  تانية على أي جهاز آخر.
- التطبيق بيبعت على `http://10.0.2.2:4000` (محاكي أندرويد) أو IP اللابتوب.

### اللي لازم يتعمل قبل النشر (checklist)

1. **قاعدة بيانات يوصلهاش السيرفر من بره.** إما SQL Server على استضافة،
   أو خدمة قاعدة بيانات مُدارة. السيرفر لوحده على النت مش كفاية.
2. **تغيير الـ connection string** لسطر الاتصال الجديد.
3. **تغيير المفاتيح:**
   - `Jwt:Key` — مفتاح طويل عشوائي، مش القيمة اللي في الريبو.
   - `Qr:Secret` — مفتاح تاني مختلف.
   - `Seed:AdminPassword` — باسورد غير `Admin@1234`.
4. **تضييق CORS** على دومين اللوحة.
5. **HTTPS** (شوف القسم اللي فوق).
6. **تشغيل الإصدار النهائي:**

   ```bash
   dotnet publish Daleel.Api -c Release -o publish
   ```

   والمخرجات في فولدر `publish` هي اللي تترفع على الاستضافة.
   الاستضافة لازم يكون عليها ASP.NET Core Runtime 10، أو تنشري
   self-contained لو مش متأكدة من نسخة الـ runtime عندهم.
7. **تغيير عنوان السيرفر في التطبيق** وقت البناء، من غير ما تلمسي الكود:

   ```bash
   flutter run --dart-define=API_BASE_URL=https://daleel-api.example.com
   ```

> **ملاحظة للدكتور:** عندنا في المشروع ده السيرفر اتجرّب على جهاز واحد
> بس، ومفيش نسخة منشورة. لو الدكتور سأل عن النشر، الأمانة إن نقولي إن
> الخطوات جاهزة والتنفيذ نفسه لسه.

---

## 8) قاعدة البيانات والترحيلات

البيانات بقت في **SQL Server** عن طريق **EF Core**، بدل ملف JSON.

### الجداول

| الجدول | فيه إيه |
|---|---|
| `Admins` | الأدمن: الاسم، الإيميل، الدور، هاش الباسورد |
| `Books` | الكتب: العنوان، المؤلف، الناشر، التصنيف، السعر، الكمية الكلية والمتاحة |
| `Reservations` | الحجوزات: الكتاب، اسم المستخدم، الحالة، وقت الإنشاء والانتهاء، أوقات التسليم/الإلغاء/الانتهاء |

### قيود مهمة جوه قاعدة البيانات

1. **`CK_Books_AvailableQuantity`** — الكمية المتاحة لازم تكون بين صفر
   والكمية الكلية. يعني مستحيل قاعدة البيانات تقبل كمية بالسالب.
2. **unique index على `ClientRequestId`** — ده اللي بيمنع الحجز المكرر
   (شوف القسم ٥).
3. **مفاتيح أجنبية بـ `Restrict`** — مش ممكن يتمسح كتاب أو أدمن ليه حجوزات.

### الترحيلات (Migrations)

الترحيل الأول موجود في `Migrations/` باسم `InitialCreate`، وبيتطبق
تلقائيًا أول ما السيرفر يقوم (`db.Database.Migrate()`).

لو غيّرتي في الجداول بعد كده:

```bash
cd Daleel.Api
dotnet ef migrations add اسم_التغيير
dotnet run          # الترحيل بيتطبق لوحده
```

مش محتاجة `dotnet ef database update`، لأن السيرفر بيعملها بنفسه وقت التشغيل.

### البيانات الأولية

`DbSeeder.Seed()` بيشتغل **بس لو الجداول فاضية**، وبيضيف:

- أدمن واحد من `Seed` في `appsettings.json`.
- ٥ كتب: `BK-01` لحد `BK-05`، وفيهم كتاب `BK-05` كميته صفر
  (مفيد جدًا عشان تجرّبي `OUT_OF_STOCK` قدام الدكتور على طول).

عشان تعيدي البيانات من الأول: امسحي قاعدة البيانات (`DaleelDb`) وشغّلي
السيرفر تاني، هيعيد إنشاءها ويزرعها.

> **فرق مهم عن النسخة القديمة:** كان فيه قسم في التوثيق القديم عن إن
> الملفات مش دائمة على الاستضافة المجانية وإن كل إعادة نشر بترجّع البيانات
> للأول. الكلام ده مبقى له لازمة: البيانات دلوقتي في قاعدة بيانات حقيقية
> خارج السيرفر، فإعادة النشر مش بتلمسها.

---

## 9) مهمة انتهاء الحجوزات

الحجوزات اللي محدش استلمها لازم تتحرر، وإلا الكمية تفضل محجوزة على الفاضي.

كل دقيقة `ExpiryBackgroundJob` بيدور على أي حجز `active` وعدّى `expiresAt` بتاعه، وبعدين:

1. بيحوّل حالته لـ `expired`.
2. بيرجّع النسخة للمخزون (الكمية تزيد ١، وبحد أقصى الكمية الكلية).
3. بيبعت حدث `book:quantity` بـ `reason = "expire"`، فاللوحة تتحدث فورًا.

الملفات: `Jobs/ExpiryBackgroundJob.cs` (المؤقّت) و
`Services/ReservationExpiryService.cs` (الشغل نفسه، `ExpireOverdueAsync`).

مدة الحجز نفسها من `Reservations:TtlMinutes` (افتراضي ١٢٠ دقيقة).

للديمو قدام الدكتور: `POST /api/admin/run-expiry` بيشغّل نفس المهمة فورًا
بدل ما تستني الدقيقة، ويرجّع عدد الحجوزات اللي انتهت.

> **فرق عن Node:** ماكانش فيه `node-cron` ولا `crontab`. ده
> `BackgroundService` جوه نفس عملية السيرفر، بيلف كل دقيقة.
> ميزته إنه بيقوم مع السيرفر وبيقف معاه، ومحتاجش أي إعداد على السيرفر.
> عيبه إنه لو شغّلتي نسختين من الـ API في نفس الوقت، الاتنين هيشغّلوا
> المهمة، وده محتاج انتباه لو المشروع كبر.

---

## 10) إزاي التطبيق بيكلم السيرفر

### عنوان السيرفر

في `api_client.dart`:

```dart
static const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:4000',
);
```

- محاكي أندرويد: `http://10.0.2.2:4000` (10.0.2.2 = localhost بتاع جهازك)
- محاكي iOS أو الويب: `http://localhost:4000`
- موبايل حقيقي: IP اللابتوب، مثلاً `http://192.168.1.5:4000`

وبدون ما تلمسي الكود:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.5:4000
```

### التوكن

`auth_service.dart` بيحفظ التوكن في Hive (لو «تذكرني» متعلمة)،
و`ApiClient` بيحطّه في هيدر `Authorization: Bearer ...` مع كل طلب.
أي رد 401 بيطلّع المستخدم بره تلقائيًا (`onUnauthorized`).

### اللي بيستخدم الشبكة فعلاً

| الشاشة | بتستخدم إيه |
|---|---|
| `admin_login_screen.dart` | `POST /api/auth/login`، وبعدها بتفتح اتصال الـ SignalR |
| `admin_books_screen.dart` | `GET /api/books` + `quantityUpdates` |
| `admin_reservations_screen.dart` | `GET /api/reservations`، `PATCH /api/reservations/{code}/cancel`، وأحداث الحجز |
| `admin_overview_screen.dart` | `GET /api/books` + `GET /api/reservations` (العدّادات) |
| `main.dart` | تهيئة Hive، وطابور الأوفلاين، والتحقق من التوكن المحفوظ |

### حاجتين لسه محتاجين شاشة

- **`offline_queue.dart`** — الكود كامل وشغال، بس مفيش شاشة «حجز جديد»
  بتبعت منه، فمفيش حاجة بتستخدمه فعليًا.
- **`qr_payload.dart`** — بيقرا محتوى الـ QR على الموبايل، بس مفيش شاشة
  تحقق بالكاميرا.

لو الدكتور سأل: الكود جاهز ومتفحص، واللي ناقص شاشتين.

---

## 11) جدول ربط الخمس مواضيع بالكود

ده الجدول اللي هتحتاجيه لو الدكتور سأل «فين ده في الشغل؟».

| # | الموضوع | السيرفر (C#) | التطبيق (Dart) |
|---|---|---|---|
| 1 | WebSocket / Realtime | `Hubs/DaleelHub.cs` · `Services/RealtimeNotifier.cs` · `Program.cs`: `AddSignalR()` و `MapHub` | `realtime_service.dart`: `connect()` و `quantityUpdates` و `reservationEvents` |
| 2 | JWT + QR موقّع | `Services/TokenService.cs` · `Program.cs`: `AddJwtBearer` · `Services/QrService.cs`: `BuildPayload()` و `Sign()` و `Verify()` | `auth_service.dart`: `login()` · `qr_payload.dart`: `QrPayload.tryParse()` |
| 3 | Offline Sync | `ReservationsController.Create`: فحص `ClientRequestId` · `DaleelDbContext`: الـ unique index | `offline_queue.dart`: `reserve()` و `flush()` و `startWatchingConnectivity()` |
| 4 | Deployment | `Daleel.Api.csproj` · `appsettings.json` · `Jobs/ExpiryBackgroundJob.cs` · `Controllers/AdminController.cs` | `api_client.dart`: `NetworkConfig.baseUrl` |
| 5 | HTTPS + CORS | `Program.cs`: سياسة الـ CORS · شكل رد الـ 401 · (HTTPS لسه مش مفعّل) | `api_client.dart`: هيدر `Authorization: Bearer` |

---

## 12) اللي تقوله في المناقشة

جملتين لكل موضوع، احفظيهم بصوتك.

**1. WebSocket / Realtime**
«بدل ما التطبيق يسأل السيرفر كل شوية الكمية بقت كام، بنفتح قناة WebSocket
واحدة مفتوحة على `/hubs/realtime` بـ SignalR، وأول ما حد يحجز السيرفر بيبعت
حدث `book:quantity` لكل المتصلين في نفس اللحظة. فالنتيجة إن كل الأجهزة
بتشوف الكمية الجديدة من غير Refresh، والعميل بيعيد الاتصال لوحده لو النت قطع،
وأول ما يرجع بياخد صورة كاملة بالكتب.»
«الحجز الجديد بيوصل للشاشات على نفس حدث الكمية مع `reason = reservation`،
والحجز اللي بيتسلّم أو يتلغي ليه حدث صريح `reservation:collected`
أو `reservation:cancelled`.»

**2. JWT و QR موقّع**
«تسجيل الدخول بيرجّع توكن JWT موقّع بمفتاح السيرفر، والتطبيق بيبعته في هيدر
`Authorization` مع كل طلب، فمش محتاجين Session على السيرفر.
والـ QR مش لينك، ده بيانات الحجز موقّعة بـ HMAC-SHA256 بمفتاح موجود على السيرفر
بس، فأي تعديل في رقم الحجز بيبوّظ التوقيع، وكمان الكود ليه وقت صلاحية
وبيتحرق بعد أول استخدام.»

**3. Offline Sync**
«لو النت فصل وقت الحجز، التطبيق بيحفظ الحجز في Hive على الجهاز ويراقب الشبكة
بـ connectivity_plus، وأول ما النت يرجع بيبعت الطابور لوحده.
وكل حجز ليه `clientRequestId` فريد، وفيه unique index عليه في قاعدة البيانات،
فلو الطلب وصل السيرفر مرتين مايتعملش حجزين، وده اللي بيمنع الحجز المكرر
لو الشبكة قطعت بعد ما السيرفر خلّص.»

**4. Deployment**
«السيرفر بقى ASP.NET Core على .NET 10، والبيانات في SQL Server بـ EF Core،
والترحيلات بتتطبق لوحده أول ما السيرفر يقوم. مهمة انتهاء الحجوزات بقت
`BackgroundService` جوه نفس السيرفر كل دقيقة.
اللي لسه: النشر نفسه. السيرفر دلوقتي شغال على جهاز واحد، وقبل التسليم
لازم قاعدة بيانات يوصلهاش السيرفر، وconnection string جديد، ومفاتيح حقيقية
بدل اللي في الريبو.»

**5. HTTPS و CORS**
«الموبايل لازم يكلم السيرفر على https عشان التوكن مايتقريش في الطريق،
ودلوقتي الكود شغال على HTTP للتطوير، وبعد النشر بنحط reverse proxy
بيشيل شهادة الـ SSL.
وCORS بيحدد مين مسموح له يكلم السيرفر من المتصفح، ودلوقتي مفتوح للتطوير،
وقبل التسليم بيتقفل على دومين لوحة الإدارة.»

---

## 13) أسئلة متوقعة وإجاباتها

**ليه JWT ومش Session؟**
الجلسة العادية محتاجة السيرفر يفتكر كل مستخدم، وده صعب مع أكتر من سيرفر.
JWT موقّع، فأي سيرفر يقدر يتأكد منه من غير ما يسأل حد. العيب إنه مش بيتلغي
بسهولة، وعشان كده مدة صلاحيته قصيرة (ساعتين، `Jwt:ExpiresInHours`).

**إيه جوه التوكن؟**
`sub` (رقم الأدمن)، `email`، `name`، `role`. مفيش باسورد ولا أي حاجة سرية.
التوقيع HS256 بمفتاح `Jwt:Key`، والـ issuer والـ audience الاتنين `DaleelApi`،
والساعة مسموح فيها بصفر فرق (`ClockSkew = Zero`) عشان الانتهاء يبقى دقيق.

**فين التطبيق بيتأكد من توقيع الـ QR؟**
مش بيتأكد. التطبيق مش معاه المفتاح السري، ولو كان معاه يبقى أي حد يفك
التطبيق ويوقّع كود مزوّر. التطبيق بيفك البيانات بسرعة عشان يعرض «الكود منتهي»
بدون ما يبعت للسيرفر، لكن التأكد الحقيقي على السيرفر في `/verify`.

**إيه اللي يمنع حجزين ياخدوا آخر نسخة في نفس الوقت؟**
السيرفر مش بيقرا الكمية وبعدين يحفظ. بيعمل تحديث واحد ذرّي في قاعدة البيانات:

```csharp
int updated = await _db.Books
    .Where(b => b.Id == bookId && b.AvailableQuantity > 0)
    .ExecuteUpdateAsync(setters => setters
        .SetProperty(b => b.AvailableQuantity, b => b.AvailableQuantity - 1));
```

لو النتيجة صفر، معناها مفيش نسخة، وبيرجع 409 `OUT_OF_STOCK` والـ transaction
بتترجع. الشرط `AvailableQuantity > 0` جوه نفس جملة الـ SQL، فمستحيل اتنين
ياخدوا نفس النسخة. وفوق ده فيه check constraint في قاعدة البيانات نفسها.

**ليه الـ SignalR محتاج توكن؟**
لأنه قناة مستمرة. لو سايبينه مفتوح، أي حد يقدر يسمع تغييرات المخزون.
عشان كده الـ Hub عليه `[Authorize]`، والتوكن بيتبعت في `access_token`
وقت الاتصال، وغير المسجل بيترفض.

**لو السيرفر وقع، التطبيق بيعمل إيه؟**
`withAutomaticReconnect()` بيعيد المحاولة تلقائي. أول ما يرجع، الـ Hub بيبعتله
`books:snapshot` بالحالة الحالية، فمش محتاج يرجع يقرأ كل حاجة.

**ليه الكمية بتزيد لما الحجز ينتهي؟**
لأن الحجز حجز نسخة من المخزون. لما محدش يستلمها، النسخة بترجع للمخزون،
والحدث بيتبعت لكل اللوحات عشان الرقم يتحدث.

**إيه الفرق بين الحجز والإعارة؟**
الحجز بيحفظ مكان للطالب لمدة محددة (`Reservations:TtlMinutes`)، والإعارة
بتبقى بعد الاستلام. في الكود، الحجز بيتحوّل لـ `collected` عند التحقق
من الـ QR، وساعتها النسخة خرجت من المكتبة فعلاً.

**إزاي الباسورد متخزن؟**
PBKDF2 بـ SHA-256، ١٠٠٠٠٠ دورة، وملح عشوائي ١٦ بايت لكل باسورد.
الشكل المتخزن: `pbkdf2$salt$hash`. المقارنة بـ `FixedTimeEquals`
عشان مايبانش من وقت الرد إن الباسورد قريب من الصح. الـ Node كان بيستخدم
scrypt، والاتنين مقبولين.

**ليه حد محاولات الدخول؟**
عشان محدش يعمل brute force. `LoginRateLimiter` بيعد المحاولات لكل IP
في نافذة ٥ دقايق، وأول ما تعدّي ١٠ محاولات بيرجع 429.
ملاحظة صغيرة: العدّاد في الذاكرة، فبيتصفّر لو السيرفر قام تاني،
ولو شغّلتي أكتر من نسخة كل واحدة عندها عدّادها.

---

## 14) اللي اتجرب فعلاً وإيه اللي لأ

### اشتغل واتأكد منه

- **التطبيق:** بعد تعديل `realtime_service.dart` ليتكلم مع SignalR،
  `flutter analyze` بيعدي بصفر أخطاء، وملفات الشبكة الخمسة كلها متوصلة
  بالشاشات اللي بتستخدمها. (التعديل ده لسه على برانش منفصل، ما اتمرجش في `master`.)
- **المراجعة:** كل مسار في `Daleel.Api` اتقارن بمساره القديم في سيرفر Node،
  وكل مسار كان موجود ليه مقابل في C#. التطبيق بيستخدم ٥ مسارات منهم
  (غير الـ Hub)، والباقي جاهز للاستخدام.
- **قاعدة البيانات:** الجداول والقيود والـ unique index مكتوبين في
  `DaleelDbContext` ومترحّلين في `InitialCreate`.

### ما اشتغلش هنا (لازم يتعمل)

- **مفيش اختبارات آلية في C#.** النسخة القديمة كان فيها تستات للـ API
  والـ realtime، والنسخة دي مفيهاش ولا واحد. ده أول حاجة تستاهل تتضاف
  لو فيه وقت.
- **التشغيل الفعلي مع التطبيق ما اتعملش.** الكود سليم ومتراجع، بس محدش
  فتح التطبيق وهو متصل بسيرفر C# شغّال على قاعدة بيانات حقيقية.
  ده الاختبار الوحيد اللي لسه ناقص، ومحتاج جهاز سارة شغال عليه SQL Server.
- **النشر ما اتعملش.** السيرفر على جهاز واحد، والـ connection string
  مربوط بيه (القسم ٧).
- **مفاتيح الإنتاج لسه القيم الافتراضية.** `Jwt:Key` و`Qr:Secret`
  و`Seed:AdminPassword` كلهم مكتوبين في الريبو.

### ملاحظات للمستقبل

- **CORS مفتوح للكل** — لازم يتقفل على دومين واحد قبل التسليم.
- **مفيش HTTPS في الكود** — لازم reverse proxy أو شهادة.
- **مفيش Roles فعليًا.** عمود `Role` موجود في الأدمن والتوكن، بس كل
  المستخدمين أدمن. لو المشروع كبر، محتاجة تفريقي بين admin و member
  في الـ `[Authorize]`.
- **التوكن متخزن في Hive، وده مش مشفّر.** للإنتاج استخدمي
  `flutter_secure_storage`.
- **`reservation:created` مش موجود** في السيرفر (شوف القسم ٤).
  التطبيق بيستنتجه من `book:quantity`، ولو السيرفر ضافه هيبقى أوضح.
- **الـ `skipNegotiation`** بيمنع النزول التلقائي لـ long polling لو
  الـ WebSocket ممنوع في شبكة.
