'use strict';

const db = require('./db');
const config = require('./config');
const { hashPassword } = require('./services/passwords');

// كتب مبدئية بنفس أسماء الكتب اللي كانت ثابتة في الواجهة،
// بس بكمية فعلية عشان نقدر نجرّب نقص الكمية وخلوصها.
const SEED_BOOKS = [
  {
    id: 'BK-01',
    title: 'أرض زيكولا',
    author: 'عمرو عبد الحميد',
    publisher: 'عصير الكتب',
    category: 'روايات',
    price: 150,
    totalQuantity: 3,
  },
  {
    id: 'BK-02',
    title: 'في قلبي أنثى عبرية',
    author: 'خولة حمدي',
    publisher: 'كيان',
    category: 'روايات',
    price: 100,
    totalQuantity: 2,
  },
  {
    id: 'BK-03',
    title: '1984',
    author: 'جورج أورويل',
    publisher: 'غير محدد',
    category: 'روايات',
    price: 120,
    totalQuantity: 1,
  },
  {
    id: 'BK-04',
    title: 'أساسيات الشبكات',
    author: 'أحمد سمير',
    publisher: 'دار المعرفة',
    category: 'حاسبات',
    price: 200,
    totalQuantity: 2,
  },
  {
    id: 'BK-05',
    title: 'مقدمة في الذكاء الاصطناعي',
    author: 'منى فؤاد',
    publisher: 'دار النشر الجامعي',
    category: 'حاسبات',
    price: 180,
    totalQuantity: 0,
  },
];

function seedIfEmpty(force = false) {
  const state = db.data();

  if (force || state.admins.length === 0) {
    state.admins = [
      {
        id: 'ADM-01',
        name: 'أسماء خميس',
        email: config.seedAdminEmail.toLowerCase(),
        role: 'admin',
        passwordHash: hashPassword(config.seedAdminPassword),
        createdAt: new Date().toISOString(),
      },
    ];
  }

  if (force || state.books.length === 0) {
    state.books = SEED_BOOKS.map((book) => ({
      ...book,
      availableQuantity: book.totalQuantity,
    }));
  }

  db.save();
  return state;
}

module.exports = { seedIfEmpty, SEED_BOOKS };

// تشغيل مباشر: node src/seed.js --force
if (require.main === module) {
  db.load();
  const state = seedIfEmpty(process.argv.includes('--force'));
  console.log(`[seed] أدمن: ${state.admins.length} | كتب: ${state.books.length}`);
  console.log(`[seed] بيانات الدخول: ${config.seedAdminEmail} / ${config.seedAdminPassword}`);
}
