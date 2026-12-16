'use strict';

// ============================================================
//  اختبار التحديث اللحظي + الـ cron
//  التشغيل:  node test/realtime-test.js
//  ومع الـ cron:  node test/realtime-test.js --cron
// ============================================================

const { io } = require('socket.io-client');

const BASE = process.env.BASE_URL || 'http://localhost:4000';
const EMAIL = process.env.SEED_ADMIN_EMAIL || 'admin@daleel.app';
const PASSWORD = process.env.SEED_ADMIN_PASSWORD || 'Admin@1234';
const WAIT_CRON = process.argv.includes('--cron');

let pass = 0;
let fail = 0;

function ok(message) {
  console.log(`  PASS  ${message}`);
  pass += 1;
}

function bad(message) {
  console.log(`  FAIL  ${message}`);
  fail += 1;
}

function waitFor(predicate, timeoutMs, label) {
  return new Promise((resolve, reject) => {
    const started = Date.now();
    const timer = setInterval(() => {
      if (predicate()) {
        clearInterval(timer);
        resolve();
      } else if (Date.now() - started > timeoutMs) {
        clearInterval(timer);
        reject(new Error(`timeout waiting for ${label}`));
      }
    }, 100);
  });
}

async function api(path, { method = 'GET', token, body } = {}) {
  const headers = { Accept: 'application/json' };
  if (body) headers['Content-Type'] = 'application/json';
  if (token) headers.Authorization = `Bearer ${token}`;

  const response = await fetch(`${BASE}${path}`, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });

  const text = await response.text();
  let json = {};
  try {
    json = text ? JSON.parse(text) : {};
  } catch (_) {
    json = { raw: text };
  }
  return { status: response.status, json };
}

async function main() {
  console.log('== 1) اتصال Socket.IO من غير توكن لازم يترفض ==');
  const anonymous = io(BASE, {
    transports: ['websocket'],
    reconnection: false,
    timeout: 5000,
  });

  await new Promise((resolve) => {
    let settled = false;
    const done = (result) => {
      if (settled) return;
      settled = true;
      resolve(result);
    };

    anonymous.on('connect', () => done('connected'));
    anonymous.on('connect_error', (error) => done(`rejected:${error.message}`));
    setTimeout(() => done('timeout'), 6000);
  }).then((result) => {
    if (String(result).startsWith('rejected')) {
      ok(`الاتصال من غير توكن اترفض (${result})`);
    } else {
      bad(`الاتصال من غير توكن ما اترفضش (${result})`);
    }
    anonymous.close();
  });

  console.log('\n== 2) تسجيل الدخول ==');
  const login = await api('/api/auth/login', {
    method: 'POST',
    body: { email: EMAIL, password: PASSWORD },
  });

  if (login.status === 200 && login.json.token) {
    ok('الدخول نجح ورجّع توكن');
  } else {
    bad(`الدخول فشل (${login.status})`);
    process.exit(1);
  }
  const token = login.json.token;

  console.log('\n== 3) استقبال تحديث الكمية لحظيًا ==');
  const socket = io(BASE, {
    transports: ['websocket'],
    auth: { token },
    reconnection: false,
  });

  const events = [];
  socket.on('book:quantity', (event) => events.push(event));

  await new Promise((resolve, reject) => {
    socket.on('connect', resolve);
    socket.on('connect_error', reject);
    setTimeout(() => reject(new Error('connect timeout')), 6000);
  });
  ok(`اتصل بالتوكن: socket.id=${socket.id}`);

  const before = await api('/api/books/BK-04');
  const startQty = before.json.book.availableQuantity;

  const created = await api('/api/reservations', {
    method: 'POST',
    token,
    body: { bookId: 'BK-04', userName: 'اختبار لحظي' },
  });

  if (created.status === 201) {
    ok(`حجز BK-04 اتعمل: ${created.json.reservation.id}`);
  } else {
    bad(`الحجز فشل (${created.status})`);
  }

  await waitFor(() => events.length > 0, 5000, 'book:quantity');

  const event = events[0];
  console.log('  الحدث اللي وصل:', JSON.stringify(event));

  if (event.bookId === 'BK-04' && event.availableQuantity === startQty - 1) {
    ok(`الحدث وصل فورًا: الكمية ${startQty} -> ${event.availableQuantity}`);
  } else {
    bad('الحدث وصل بقيم غلط');
  }
  if (event.reason === 'reservation') ok('سبب الحدث reservation');

  // الإلغاء لازم يبعت حدث تاني بالزيادة
  const cancel = await api(`/api/reservations/${created.json.reservation.id}/cancel`, {
    method: 'PATCH',
    token,
  });
  await waitFor(() => events.length > 1, 5000, 'cancel event');
  const cancelEvent = events[events.length - 1];
  console.log('  حدث الإلغاء:', JSON.stringify(cancelEvent));
  if (cancelEvent.reason === 'cancel' && cancelEvent.availableQuantity === startQty) {
    ok(`حدث الإلغاء رجّع الكمية لـ ${cancelEvent.availableQuantity}`);
  } else {
    bad('حدث الإلغاء غلط');
  }

  if (WAIT_CRON) {
    console.log('\n== 4) انتظار الـ Cron Job (لحد دقيقة) ==');
    const pending = await api('/api/reservations', {
      method: 'POST',
      token,
      body: { bookId: 'BK-01', userName: 'حجز هيتلغى بالكرون' },
    });
    console.log(`  حجز ${pending.json.reservation?.id} بينتهي في ${pending.json.reservation?.expiresAt}`);
    console.log('  مستني حدث expire من الـ cron...');

    await waitFor(
      () => events.some((e) => e.reason === 'expire'),
      75000,
      'cron expire event',
    );

    const cronEvent = events.find((e) => e.reason === 'expire');
    console.log('  حدث الـ cron:', JSON.stringify(cronEvent));
    ok(`الـ cron شغّل نفسه وبعت حدث expire للكتاب ${cronEvent.bookId}`);

    const after = await api(`/api/reservations/${pending.json.reservation.id}`, { token });
    if (after.json.reservation.status === 'expired') {
      ok('حالة الحجز بقت expired');
    } else {
      bad(`حالة الحجز لسه ${after.json.reservation.status}`);
    }
  }

  socket.close();

  console.log('\n============================================');
  console.log(`  النتيجة: ${pass} ناجح | ${fail} فاشل`);
  console.log('============================================');
  process.exit(fail === 0 ? 0 : 1);
}

main().catch((error) => {
  console.error('اختبار الاتصال اللحظي فشل:', error.message);
  process.exit(1);
});
