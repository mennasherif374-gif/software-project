'use strict';

const { Server } = require('socket.io');
const jwt = require('jsonwebtoken');
const config = require('./config');
const db = require('./db');

let io = null;

/**
 * بيبدأ Socket.IO على نفس سيرفر HTTP.
 * كل اتصال لازم يبعت توكن الأدمن في auth،
 * ولو التوكن مش سليم الاتصال بيترفض قبل ما يحصل.
 */
function init(httpServer, corsOptions) {
  io = new Server(httpServer, {
    cors: corsOptions,
    transports: ['websocket', 'polling'],
  });

  io.use((socket, next) => {
    const fromAuth = socket.handshake.auth && socket.handshake.auth.token;
    const fromHeader = String(socket.handshake.headers.authorization || '').replace(/^Bearer\s+/i, '');
    const token = fromAuth || fromHeader;

    if (!token) return next(new Error('UNAUTHORIZED'));

    try {
      socket.admin = jwt.verify(token, config.jwtSecret);
      return next();
    } catch (_) {
      return next(new Error('UNAUTHORIZED'));
    }
  });

  io.on('connection', (socket) => {
    // أول ما يتصل: نبعتله الحالة الحالية للكتب فورًا.
    socket.emit('books:snapshot', { books: db.data().books });

    socket.on('disconnect', () => {
      // مفيش تنظيف مطلوب هنا، Socket.IO بيشيل الاتصال لوحده.
    });
  });

  return io;
}

/** حدث تغيّر كمية كتاب - ده اللي بيخلي كل الشاشات تتحدث من غير Refresh. */
function emitBookQuantity(book, reason, reservationId) {
  if (!io || !book) return null;

  const event = {
    bookId: book.id,
    title: book.title,
    availableQuantity: book.availableQuantity,
    totalQuantity: book.totalQuantity,
    reason: reason || 'update',
    reservationId: reservationId || null,
    at: new Date().toISOString(),
  };

  io.emit('book:quantity', event);
  return event;
}

/** حدث عام لأي تغيير في الحجوزات (تسليم / إلغاء / انتهاء). */
function emitReservation(eventName, reservation) {
  if (!io) return null;
  io.emit(eventName, reservation);
  return reservation;
}

module.exports = { init, emitBookQuantity, emitReservation };
