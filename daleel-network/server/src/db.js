'use strict';

const fs = require('fs');
const path = require('path');
const config = require('./config');

function emptyState() {
  return {
    meta: { reservationCounter: 0 },
    admins: [],
    books: [],
    reservations: [],
  };
}

let state = emptyState();

function ensureDir() {
  fs.mkdirSync(path.dirname(config.dataFile), { recursive: true });
}

function load() {
  ensureDir();

  if (!fs.existsSync(config.dataFile)) {
    state = emptyState();
    save();
    return state;
  }

  try {
    const parsed = JSON.parse(fs.readFileSync(config.dataFile, 'utf8'));
    state = { ...emptyState(), ...parsed };
    state.meta = { reservationCounter: 0, ...(parsed.meta || {}) };
    state.admins = parsed.admins || [];
    state.books = parsed.books || [];
    state.reservations = parsed.reservations || [];
    return state;
  } catch (error) {
    console.error('[db] ملف البيانات غير صالح، سيتم البدء من جديد:', error.message);
    state = emptyState();
    save();
    return state;
  }
}

// الكتابة متزامنة: ملف مؤقت ثم إعادة تسمية.
// لو السيرفر وقع في نص الكتابة، الملف القديم يفضل سليم ومش بيتلف.
// والكتابة المتزامنة كمان بتخلّي "اقرأ ثم اكتب" عملية واحدة غير قابلة للتقسيم،
// وده اللي بيمنع بيع آخر نسخة من كتاب لاتنين في نفس اللحظة.
function save() {
  ensureDir();
  const tmp = `${config.dataFile}.tmp`;
  fs.writeFileSync(tmp, JSON.stringify(state, null, 2), 'utf8');
  fs.renameSync(tmp, config.dataFile);
}

function data() {
  return state;
}

function nextReservationId() {
  state.meta.reservationCounter += 1;
  return `RES-${String(state.meta.reservationCounter).padStart(4, '0')}`;
}

module.exports = { load, save, data, nextReservationId };
