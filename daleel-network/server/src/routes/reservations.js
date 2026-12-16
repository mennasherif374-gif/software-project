'use strict';

const express = require('express');
const db = require('../db');
const config = require('../config');
const { requireAuth } = require('../middleware/auth');
const qrService = require('../services/qr');
const realtime = require('../realtime');

const router = express.Router();

function findBook(bookId) {
  return db.data().books.find((book) => book.id === bookId);
}

function bookSummary(book) {
  return {
    id: book.id,
    title: book.title,
    availableQuantity: book.availableQuantity,
    totalQuantity: book.totalQuantity,
  };
}

// POST /api/reservations
// بيحجز نسخة، بينقّص الكمية، وبيرفض لو الكمية صفر.
// clientRequestId اختياري لكن مهم: بيمنع تكرار الحجز لو الطلب اتبعت مرتين.
router.post('/', requireAuth, (req, res) => {
  const { bookId, userName, userPhone, clientRequestId } = req.body || {};

  if (!bookId || !userName || String(userName).trim().length < 2) {
    return res.status(400).json({
      error: 'VALIDATION',
      message: 'رقم الكتاب واسم المستخدم مطلوبين',
    });
  }

  const book = findBook(String(bookId));
  if (!book) {
    return res.status(404).json({
      error: 'BOOK_NOT_FOUND',
      message: 'الكتاب مش موجود',
    });
  }

  // لو نفس الطلب وصل قبل كده، نرجّع نفس الحجز بدل ما نعمل حجز جديد.
  if (clientRequestId) {
    const existing = db
      .data()
      .reservations.find((item) => item.clientRequestId === clientRequestId);

    if (existing) {
      return res.status(200).json({
        reservation: existing,
        duplicate: true,
        book: bookSummary(book),
      });
    }
  }

  // آخر نسخة: بنرفض الحجز.
  if (book.availableQuantity <= 0) {
    return res.status(409).json({
      error: 'OUT_OF_STOCK',
      message: 'الكمية خلصت، مفيش نسخ متاحة من الكتاب ده',
      book: bookSummary(book),
    });
  }

  // من هنا لآخر الحفظ مفيش أي await،
  // فمفيش طلبين يقدرا ياخدوا آخر نسخة في نفس الوقت.
  book.availableQuantity -= 1;

  const now = new Date();
  const reservation = {
    id: db.nextReservationId(),
    bookId: book.id,
    bookTitle: book.title,
    userName: String(userName).trim(),
    userPhone: userPhone ? String(userPhone).trim() : null,
    clientRequestId: clientRequestId || null,
    status: 'active',
    createdAt: now.toISOString(),
    expiresAt: new Date(
      now.getTime() + config.reservationTtlMinutes * 60 * 1000,
    ).toISOString(),
    collectedAt: null,
  };

  db.data().reservations.push(reservation);
  db.save();

  // أهم سطر للتحديث اللحظي: كل المتصلين بياخدوا الكمية الجديدة فورًا.
  realtime.emitBookQuantity(book, 'reservation', reservation.id);

  return res.status(201).json({ reservation, book: bookSummary(book) });
});

// GET /api/reservations?status=active
router.get('/', requireAuth, (req, res) => {
  const { status } = req.query;
  let reservations = db.data().reservations;

  if (status) {
    reservations = reservations.filter((item) => item.status === status);
  }

  return res.json({ count: reservations.length, reservations });
});

// GET /api/reservations/:id
router.get('/:id', requireAuth, (req, res) => {
  const reservation = db
    .data()
    .reservations.find((item) => item.id === req.params.id);

  if (!reservation) {
    return res.status(404).json({
      error: 'RESERVATION_NOT_FOUND',
      message: 'الحجز مش موجود',
    });
  }

  return res.json({ reservation });
});

// GET /api/reservations/:id/qr
// بيرجّع النص اللي بيتحول لصورة QR.
// النص ده موقّع، فأي تعديل فيه بيبقى مرفوض عند التحقق.
router.get('/:id/qr', requireAuth, (req, res) => {
  const reservation = db
    .data()
    .reservations.find((item) => item.id === req.params.id);

  if (!reservation) {
    return res.status(404).json({
      error: 'RESERVATION_NOT_FOUND',
      message: 'الحجز مش موجود',
    });
  }

  if (reservation.status !== 'active') {
    return res.status(409).json({
      error: 'NOT_ACTIVE',
      message: 'الحجز مش نشط، مفيش كود جديد',
    });
  }

  const payload = qrService.buildPayload(reservation);
  const qrData = qrService.sign(payload);

  return res.json({
    reservationId: reservation.id,
    bookId: reservation.bookId,
    qrData,
    payload,
    expiresAt: new Date(payload.exp * 1000).toISOString(),
    ttlSeconds: config.qrTtlSeconds,
  });
});

// POST /api/reservations/verify
// بيتحقق من كود الـ QR: التوقيع، الصلاحية، وحالة الحجز.
// لو سليم بيعلّم الحجز "اتسلّم" وبيحرق الكود.
router.post('/verify', requireAuth, (req, res) => {
  const { qrData } = req.body || {};
  const result = qrService.verify(qrData);

  if (!result.ok) {
    const messages = {
      MALFORMED: 'كود الـ QR مش صالح',
      BAD_SIGNATURE: 'كود الـ QR متعدّل أو مزوّر',
      EXPIRED: 'كود الـ QR انتهت صلاحيته، اعملي كود جديد',
    };
    const status = result.reason === 'EXPIRED' ? 410 : 400;

    return res.status(status).json({
      valid: false,
      reason: result.reason,
      message: messages[result.reason] || 'كود غير صالح',
    });
  }

  const reservation = db
    .data()
    .reservations.find((item) => item.id === result.payload.rid);

  if (!reservation) {
    return res.status(404).json({
      valid: false,
      reason: 'NOT_FOUND',
      message: 'الحجز مش موجود',
    });
  }

  // الكود سليم لكن تابع لحجز تاني.
  if (reservation.bookId !== result.payload.bid) {
    return res.status(400).json({
      valid: false,
      reason: 'BOOK_MISMATCH',
      message: 'الكود مش تابع للكتاب ده',
    });
  }

  if (reservation.status === 'collected') {
    return res.status(409).json({
      valid: false,
      reason: 'ALREADY_COLLECTED',
      message: 'الحجز اتسلّم قبل كده',
      reservation,
    });
  }

  if (reservation.status !== 'active') {
    return res.status(409).json({
      valid: false,
      reason: 'NOT_ACTIVE',
      message: 'الحجز مش نشط (ملغي أو منتهي)',
      reservation,
    });
  }

  reservation.status = 'collected';
  reservation.collectedAt = new Date().toISOString();
  db.save();

  realtime.emitReservation('reservation:collected', reservation);

  return res.json({ valid: true, reservation });
});

// PATCH /api/reservations/:id/cancel
// الإلغاء بيرجّع النسخة للمخزون، فالكمية بتزيد
// وكل المتصلين بياخدوا الحدث فورًا.
router.patch('/:id/cancel', requireAuth, (req, res) => {
  const reservation = db
    .data()
    .reservations.find((item) => item.id === req.params.id);

  if (!reservation) {
    return res.status(404).json({
      error: 'RESERVATION_NOT_FOUND',
      message: 'الحجز مش موجود',
    });
  }

  if (reservation.status !== 'active') {
    return res.status(409).json({
      error: 'NOT_ACTIVE',
      message: 'الحجز مش نشط، مش ممكن يتلغي',
    });
  }

  reservation.status = 'cancelled';
  reservation.cancelledAt = new Date().toISOString();

  const book = findBook(reservation.bookId);
  if (book) {
    book.availableQuantity = Math.min(
      book.totalQuantity,
      book.availableQuantity + 1,
    );
  }

  db.save();

  if (book) realtime.emitBookQuantity(book, 'cancel', reservation.id);
  realtime.emitReservation('reservation:cancelled', reservation);

  return res.json({
    reservation,
    book: book ? bookSummary(book) : null,
  });
});

module.exports = router;
