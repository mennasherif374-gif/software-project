'use strict';

const crypto = require('crypto');
const config = require('../config');

// ============================================================
//  QR موقّع (Signed QR)
//
//  المحتوى اللي بيتحط في صورة الـ QR:
//      base64url(JSON) + "." + base64url(HMAC-SHA256)
//
//  JSON جواه: rid (رقم الحجز) + bid (رقم الكتاب) + exp (وقت الانتهاء) + n (عشوائي)
//
//  ليه محدش يقدر يزوّره؟
//  1) التوقيع بيتحسب بمفتاح QR_SECRET الموجود على السيرفر بس.
//  2) أي تغيير في حرف واحد جوه الـ JSON بيغيّر التوقيع المتوقع كله.
//  3) المقارنة بتتم بـ timingSafeEqual عشان محدش يستنتج التوقيع بالكسر.
//  4) مفيش فيه أي لينك يفتح حاجة لوحده - التحقق لازم يعدي على السيرفر.
//  5) exp قصير (15 دقيقة افتراضيًا) والكود بيتحرق بعد أول استخدام.
// ============================================================

function base64url(buffer) {
  return Buffer.from(buffer).toString('base64url');
}

function buildPayload(reservation) {
  return {
    rid: reservation.id,
    bid: reservation.bookId,
    exp: Math.floor(Date.now() / 1000) + config.qrTtlSeconds,
    n: crypto.randomBytes(6).toString('hex'),
  };
}

function sign(payload) {
  const payloadPart = base64url(JSON.stringify(payload));
  const signature = crypto
    .createHmac('sha256', config.qrSecret)
    .update(payloadPart)
    .digest();
  return `${payloadPart}.${base64url(signature)}`;
}

/**
 * بيرجّع { ok: true, payload } أو { ok: false, reason }
 * reason: MALFORMED | BAD_SIGNATURE | EXPIRED
 */
function verify(qrData) {
  if (typeof qrData !== 'string' || qrData.length === 0) {
    return { ok: false, reason: 'MALFORMED' };
  }

  const parts = qrData.split('.');
  if (parts.length !== 2) return { ok: false, reason: 'MALFORMED' };

  const [payloadPart, signaturePart] = parts;
  const provided = Buffer.from(signaturePart, 'base64url');
  const expected = crypto
    .createHmac('sha256', config.qrSecret)
    .update(payloadPart)
    .digest();

  if (provided.length !== expected.length) {
    return { ok: false, reason: 'BAD_SIGNATURE' };
  }
  if (!crypto.timingSafeEqual(provided, expected)) {
    return { ok: false, reason: 'BAD_SIGNATURE' };
  }

  let payload;
  try {
    payload = JSON.parse(Buffer.from(payloadPart, 'base64url').toString('utf8'));
  } catch (_) {
    return { ok: false, reason: 'MALFORMED' };
  }

  if (!payload || !payload.rid || !payload.bid || typeof payload.exp !== 'number') {
    return { ok: false, reason: 'MALFORMED' };
  }

  if (Date.now() / 1000 > payload.exp) {
    return { ok: false, reason: 'EXPIRED', payload };
  }

  return { ok: true, payload };
}

module.exports = { buildPayload, sign, verify };
