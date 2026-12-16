#!/usr/bin/env bash
# ============================================================
#  اختبار كل نقاط النهاية بـ curl
#  التشغيل:  BASE_URL=http://localhost:4000 bash test/api.sh
#  (لازم السيرفر يكون شغال)
# ============================================================
set -uo pipefail

BASE_URL="${BASE_URL:-http://localhost:4000}"
EMAIL="${SEED_ADMIN_EMAIL:-admin@daleel.app}"
PASSWORD="${SEED_ADMIN_PASSWORD:-Admin@1234}"

PASS=0
FAIL=0

ok()  { printf '  \033[32mPASS\033[0m  %s\n' "$1"; PASS=$((PASS + 1)); }
bad() { printf '  \033[31mFAIL\033[0m  %s\n' "$1"; FAIL=$((FAIL + 1)); }

check() { # desc expected actual
  if [ "$2" = "$3" ]; then ok "$1 -> $3"; else bad "$1 -> expected [$2] got [$3]"; fi
}

# بيرجّع كود HTTP بس
status() { curl -s -o /dev/null -w '%{http_code}' "$@"; }

echo "== 1) الصحة والتسجيل =="
check "GET /api/health" 200 "$(status "$BASE_URL/api/health")"
check "login بباسورد غلط" 401 "$(status -X POST "$BASE_URL/api/auth/login" -H 'Content-Type: application/json' -d "{\"email\":\"$EMAIL\",\"password\":\"wrong-password\"}")"

LOGIN=$(curl -s -X POST "$BASE_URL/api/auth/login" -H 'Content-Type: application/json' -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\"}")
TOKEN=$(echo "$LOGIN" | jq -r '.token // empty')
if [ -n "$TOKEN" ]; then ok "login صحيح رجّع توكن (${#TOKEN} حرف)"; else bad "login صحيح ما رجّعش توكن"; fi
echo "  التوكن: ${TOKEN:0:32}..."

check "GET /api/auth/me من غير توكن" 401 "$(status "$BASE_URL/api/auth/me")"
check "GET /api/auth/me بتوكن غلط" 401 "$(status "$BASE_URL/api/auth/me" -H 'Authorization: Bearer not-a-real-token')"
check "GET /api/auth/me بتوكن سليم" 200 "$(status "$BASE_URL/api/auth/me" -H "Authorization: Bearer $TOKEN")"

AUTH="Authorization: Bearer $TOKEN"
JSON='Content-Type: application/json'

echo
echo "== 2) الكتب =="
BOOKS=$(curl -s "$BASE_URL/api/books")
check "GET /api/books عدد الكتب" 5 "$(echo "$BOOKS" | jq -r '.count')"
QTY_BK03=$(echo "$BOOKS" | jq -r '.books[] | select(.id=="BK-03") | .availableQuantity')
echo "  كمية BK-03 قبل الحجز: $QTY_BK03"

echo
echo "== 3) الحجز ونقص الكمية =="
check "POST /api/reservations من غير توكن" 401 "$(status -X POST "$BASE_URL/api/reservations" -H "$JSON" -d '{"bookId":"BK-01","userName":"تجربة"}')"

RES=$(curl -s -X POST "$BASE_URL/api/reservations" -H "$AUTH" -H "$JSON" -d '{"bookId":"BK-03","userName":"أسماء خميس","userPhone":"+201200664223"}')
RES_ID=$(echo "$RES" | jq -r '.reservation.id // empty')
RES_QTY=$(echo "$RES" | jq -r '.book.availableQuantity')
if [ -n "$RES_ID" ]; then ok "حجز BK-03 نجح: $RES_ID"; else bad "حجز BK-03 فشل: $RES"; fi
check "الكمية نقصت لصفر" 0 "$RES_QTY"

OUT=$(curl -s -o /tmp/out.json -w '%{http_code}' -X POST "$BASE_URL/api/reservations" -H "$AUTH" -H "$JSON" -d '{"bookId":"BK-03","userName":"محاولة تانية"}')
check "حجز نفس الكتاب لما الكمية صفر" 409 "$OUT"
check "كود الخطأ OUT_OF_STOCK" OUT_OF_STOCK "$(jq -r '.error' /tmp/out.json)"

OUT=$(curl -s -o /tmp/out.json -w '%{http_code}' -X POST "$BASE_URL/api/reservations" -H "$AUTH" -H "$JSON" -d '{"bookId":"BK-05","userName":"كتاب مش متاح"}')
check "حجز كتاب كميته صفر أصلاً" 409 "$OUT"

echo
echo "== 4) منع تكرار الحجز (idempotency) =="
CID="curl-test-$(date +%s)"
FIRST=$(curl -s -X POST "$BASE_URL/api/reservations" -H "$AUTH" -H "$JSON" -d "{\"bookId\":\"BK-01\",\"userName\":\"أسماء\",\"clientRequestId\":\"$CID\"}")
SECOND=$(curl -s -w '\n%{http_code}' -X POST "$BASE_URL/api/reservations" -H "$AUTH" -H "$JSON" -d "{\"bookId\":\"BK-01\",\"userName\":\"أسماء\",\"clientRequestId\":\"$CID\"}")
SECOND_CODE=$(echo "$SECOND" | tail -1)
SECOND_BODY=$(echo "$SECOND" | head -1)
check "إعادة نفس clientRequestId بترجّع 200" 200 "$SECOND_CODE"
check "ومعلّمة duplicate" true "$(echo "$SECOND_BODY" | jq -r '.duplicate')"
check "ونفس رقم الحجز" "$(echo "$FIRST" | jq -r '.reservation.id')" "$(echo "$SECOND_BODY" | jq -r '.reservation.id')"
QTY_BK01=$(curl -s "$BASE_URL/api/books/BK-01" | jq -r '.book.availableQuantity')
check "الكمية نقصت مرة واحدة بس (3 -> 2)" 2 "$QTY_BK01"

echo
echo "== 5) قائمة الحجوزات =="
LIST=$(curl -s "$BASE_URL/api/reservations" -H "$AUTH")
echo "  عدد الحجوزات: $(echo "$LIST" | jq -r '.count')"
check "GET /api/reservations من غير توكن" 401 "$(status "$BASE_URL/api/reservations")"
check "فلترة بالحالة active" "$(echo "$LIST" | jq -r '[.reservations[] | select(.status=="active")] | length')" "$(curl -s "$BASE_URL/api/reservations?status=active" -H "$AUTH" | jq -r '.count')"

echo
echo "== 6) QR الموقّع =="
QR=$(curl -s "$BASE_URL/api/reservations/$RES_ID/qr" -H "$AUTH")
QR_DATA=$(echo "$QR" | jq -r '.qrData // empty')
echo "  qrData: ${QR_DATA:0:70}..."
echo "  ينتهي في: $(echo "$QR" | jq -r '.expiresAt')"
if [ -n "$QR_DATA" ]; then ok "توليد QR نجح"; else bad "توليد QR فشل"; fi

VALID=$(curl -s -o /tmp/v.json -w '%{http_code}' -X POST "$BASE_URL/api/reservations/verify" -H "$AUTH" -H "$JSON" -d "$(jq -n --arg q "$QR_DATA" '{qrData:$q}')")
check "التحقق من كود سليم" 200 "$VALID"
check "valid=true" true "$(jq -r '.valid' /tmp/v.json)"
check "الحجز بقى collected" collected "$(jq -r '.reservation.status' /tmp/v.json)"

AGAIN=$(curl -s -o /tmp/v.json -w '%{http_code}' -X POST "$BASE_URL/api/reservations/verify" -H "$AUTH" -H "$JSON" -d "$(jq -n --arg q "$QR_DATA" '{qrData:$q}')")
check "نفس الكود تاني (اتحرق)" 409 "$AGAIN"
check "السبب ALREADY_COLLECTED" ALREADY_COLLECTED "$(jq -r '.reason' /tmp/v.json)"

# تعديل بايت واحد في الحجز داخل الكود = توقيع باطل
TAMPERED=$(python3 - "$QR_DATA" <<'PY'
import sys, json, base64
qr = sys.argv[1]
payload_part, sig = qr.split('.')
raw = base64.urlsafe_b64decode(payload_part + '=' * (-len(payload_part) % 4))
data = json.loads(raw)
data['rid'] = 'RES-9999'
new_payload = base64.urlsafe_b64encode(json.dumps(data, separators=(',', ':')).encode()).decode().rstrip('=')
print(new_payload + '.' + sig)
PY
)
TAMPER_CODE=$(curl -s -o /tmp/v.json -w '%{http_code}' -X POST "$BASE_URL/api/reservations/verify" -H "$AUTH" -H "$JSON" -d "$(jq -n --arg q "$TAMPERED" '{qrData:$q}')")
check "كود متعدّل (رقم الحجز متغيّر)" 400 "$TAMPER_CODE"
check "السبب BAD_SIGNATURE" BAD_SIGNATURE "$(jq -r '.reason' /tmp/v.json)"

check "كود عشوائي مش QR أصلاً" 400 "$(status -X POST "$BASE_URL/api/reservations/verify" -H "$AUTH" -H "$JSON" -d '{"qrData":"hello-world"}')"
check "التحقق من غير توكن" 401 "$(status -X POST "$BASE_URL/api/reservations/verify" -H "$JSON" -d '{"qrData":"x"}')"

echo
echo "== 7) الإلغاء بيرجّع الكمية =="
CANCEL_RES=$(curl -s -X POST "$BASE_URL/api/reservations" -H "$AUTH" -H "$JSON" -d '{"bookId":"BK-02","userName":"إلغاء تجريبي"}')
CANCEL_ID=$(echo "$CANCEL_RES" | jq -r '.reservation.id')
BEFORE=$(echo "$CANCEL_RES" | jq -r '.book.availableQuantity')
AFTER=$(curl -s -X PATCH "$BASE_URL/api/reservations/$CANCEL_ID/cancel" -H "$AUTH" | jq -r '.book.availableQuantity')
check "الإلغاء زوّد الكمية" "$((BEFORE + 1))" "$AFTER"
check "حالة الحجز cancelled" cancelled "$(curl -s "$BASE_URL/api/reservations/$CANCEL_ID" -H "$AUTH" | jq -r '.reservation.status')"
check "إلغاء نفس الحجز تاني" 409 "$(status -X PATCH "$BASE_URL/api/reservations/$CANCEL_ID/cancel" -H "$AUTH")"

echo
echo "== 8) CORS =="
ORIGIN_HEADER=$(curl -s -D - -o /dev/null -X OPTIONS "$BASE_URL/api/books" -H 'Origin: http://localhost:5000' -H 'Access-Control-Request-Method: GET' | tr -d '\r' | grep -i '^access-control-allow-origin' || true)
echo "  preflight من http://localhost:5000 -> ${ORIGIN_HEADER:-مفيش هيدر}"
if [ -n "$ORIGIN_HEADER" ]; then ok "CORS بيسمح بالأصل المسموح"; else bad "CORS مش بيرد بهيدر للأصل"; fi

echo
echo "== 9) أدوات الـ cron =="
EXP=$(curl -s -X POST "$BASE_URL/api/admin/run-expiry" -H "$AUTH")
echo "  نتيجة التشغيل اليدوي: $(echo "$EXP" | jq -c '{expiredCount}')"
if echo "$EXP" | jq -e 'has("expiredCount")' >/dev/null; then ok "POST /api/admin/run-expiry اشتغل"; else bad "run-expiry فشل"; fi
check "run-expiry من غير توكن" 401 "$(status -X POST "$BASE_URL/api/admin/run-expiry")"

echo
echo "== 10) مسار مش موجود ومدخلات غلط =="
check "GET /api/nothing" 404 "$(status "$BASE_URL/api/nothing")"
check "JSON تالف" 400 "$(status -X POST "$BASE_URL/api/auth/login" -H "$JSON" -d '{bad json')"
python3 -c "print('{\"email\":\"' + 'a'*200000 + '\"}')" > /tmp/daleel-big.json
check "جسم أكبر من 100KB" 413 "$(status -X POST "$BASE_URL/api/auth/login" -H "$JSON" --data-binary @/tmp/daleel-big.json)"

echo
echo "============================================"
printf '  النتيجة: \033[32m%d ناجح\033[0m | \033[31m%d فاشل\033[0m\n' "$PASS" "$FAIL"
echo "============================================"
[ "$FAIL" -eq 0 ]
