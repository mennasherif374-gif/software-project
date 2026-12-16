'use strict';

const cron = require('node-cron');
const config = require('../config');
const db = require('../db');
const realtime = require('../realtime');

/**
 * الحجوزات اللي عدّى معادها ومحدش استلمها:
 * بتتحول expired والنسخة بترجع للمخزون،
 * والكمية الجديدة بتتبعت لكل المتصلين.
 */
function expireOverdueReservations(now = new Date()) {
  const expired = [];

  for (const reservation of db.data().reservations) {
    if (reservation.status !== 'active') continue;

    const deadline = new Date(reservation.expiresAt).getTime();
    if (Number.isNaN(deadline) || deadline > now.getTime()) continue;

    reservation.status = 'expired';
    reservation.expiredAt = now.toISOString();

    const book = db.data().books.find((item) => item.id === reservation.bookId);
    if (book) {
      book.availableQuantity = Math.min(
        book.totalQuantity,
        book.availableQuantity + 1,
      );
      realtime.emitBookQuantity(book, 'expire', reservation.id);
    }

    expired.push(reservation);
  }

  if (expired.length > 0) db.save();

  return expired;
}

/** بيشغّل المهمة كل دقيقة (أو حسب CRON_EXPRESSION). */
function start() {
  if (!config.cronEnabled) {
    console.log('[cron] متوقف لأن CRON_ENABLED=false');
    return null;
  }

  const task = cron.schedule(
    config.cronExpression,
    () => {
      try {
        const expired = expireOverdueReservations();
        if (expired.length > 0) {
          console.log(
            `[cron] ${new Date().toISOString()} - انتهت صلاحية ${expired.length} حجز`,
          );
        }
      } catch (error) {
        console.error('[cron] خطأ:', error.message);
      }
    },
    { timezone: config.cronTimezone },
  );

  console.log(
    `[cron] شغال: "${config.cronExpression}" بتوقيت ${config.cronTimezone}`,
  );
  return task;
}

module.exports = { start, expireOverdueReservations };

// تشغيل مرة واحدة يدويًا: node src/jobs/expireReservations.js
if (require.main === module) {
  db.load();
  const expired = expireOverdueReservations();
  console.log(`[cron] اتنفذت مرة واحدة: ${expired.length} حجز`);
  process.exit(0);
}
