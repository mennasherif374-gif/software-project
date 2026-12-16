'use strict';

const http = require('http');
const express = require('express');
const cors = require('cors');

const config = require('./config');
const db = require('./db');
const { seedIfEmpty } = require('./seed');
const realtime = require('./realtime');
const expiryJob = require('./jobs/expireReservations');

const authRoutes = require('./routes/auth');
const bookRoutes = require('./routes/books');
const reservationRoutes = require('./routes/reservations');
const adminRoutes = require('./routes/admin');

const app = express();

// ------------------------------------------------------------
// 1) ورا Reverse Proxy (Render / nginx / Hostinger)
// من غير السطر ده req.ip هيرجع IP البروكسي، وreq.protocol هيفضل http
// ------------------------------------------------------------
if (config.trustProxy) {
  app.set('trust proxy', 1);
}

// ------------------------------------------------------------
// 2) HTTPS + هيدرات أمان
// ------------------------------------------------------------
app.use((req, res, next) => {
  if (config.forceHttps) {
    // HSTS: المتصفح يفضل يستخدم https لمدة سنة حتى لو الكاتب http
    res.setHeader(
      'Strict-Transport-Security',
      'max-age=31536000; includeSubDomains',
    );

    if (req.protocol !== 'https' && req.path !== '/api/health') {
      return res.redirect(308, `https://${req.headers.host}${req.originalUrl}`);
    }
  }

  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('Referrer-Policy', 'no-referrer');
  return next();
});

// ------------------------------------------------------------
// 3) CORS - مين مسموح له يكلم السيرفر
// ------------------------------------------------------------
const corsOptions = {
  origin(origin, callback) {
    // تطبيقات الموبايل و curl مش بيبعتوا Origin أصلاً
    if (!origin) return callback(null, true);

    if (
      config.corsOrigins.includes('*') ||
      config.corsOrigins.includes(origin)
    ) {
      return callback(null, true);
    }

    return callback(new Error(`CORS_NOT_ALLOWED:${origin}`));
  },
  methods: ['GET', 'POST', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  // مش محتاجين credentials لأننا بنستخدم Bearer token مش كوكيز،
  // وده كمان بيمنع مشكلة '*' مع credentials في المتصفح.
  credentials: false,
  maxAge: 86400,
};

app.use(cors(corsOptions));

// ------------------------------------------------------------
// 4) قراءة JSON
// ------------------------------------------------------------
app.use(express.json({ limit: '100kb' }));

// ------------------------------------------------------------
// 5) الراوتس
// ------------------------------------------------------------
app.get('/api/health', (req, res) => {
  res.json({
    status: 'ok',
    time: new Date().toISOString(),
    env: config.nodeEnv,
    books: db.data().books.length,
    reservations: db.data().reservations.length,
  });
});

app.use('/api/auth', authRoutes);
app.use('/api/books', bookRoutes);
app.use('/api/reservations', reservationRoutes);
app.use('/api/admin', adminRoutes);

// ------------------------------------------------------------
// 6) 404 و معالج الأخطاء
// ------------------------------------------------------------
app.use((req, res) => {
  res.status(404).json({
    error: 'NOT_FOUND',
    message: `المسار مش موجود: ${req.method} ${req.originalUrl}`,
  });
});

app.use((error, req, res, next) => {
  if (String(error.message || '').startsWith('CORS_NOT_ALLOWED')) {
    return res.status(403).json({
      error: 'CORS_NOT_ALLOWED',
      message: 'الأصل (origin) ده مش مسموح له يكلم السيرفر',
    });
  }

  if (error.type === 'entity.parse.failed') {
    return res.status(400).json({
      error: 'INVALID_JSON',
      message: 'الجسم المرسل مش JSON صالح',
    });
  }

  if (error.type === 'entity.too.large') {
    return res.status(413).json({
      error: 'PAYLOAD_TOO_LARGE',
      message: 'الجسم المرسل كبير أوي (الحد 100 كيلوبايت)',
    });
  }

  console.error('[error]', error);
  return res.status(500).json({
    error: 'INTERNAL',
    message: 'خطأ في السيرفر',
  });
});

// ------------------------------------------------------------
// 7) التشغيل
// ------------------------------------------------------------
function start() {
  db.load();
  seedIfEmpty();

  const server = http.createServer(app);

  // Socket.IO على نفس السيرفر ونفس البورت
  realtime.init(server, corsOptions);

  // الـ Cron Job
  expiryJob.start();

  server.listen(config.port, () => {
    console.log('========================================');
    console.log(`  دليل API شغال على البورت ${config.port}`);
    console.log(`  البيئة: ${config.nodeEnv}`);
    console.log(`  بيانات الدخول: ${config.seedAdminEmail} / ${config.seedAdminPassword}`);
    console.log(`  فحص سريع: http://localhost:${config.port}/api/health`);
    console.log('========================================');
  });

  // إغلاق نظيف
  const shutdown = () => {
    console.log('\n[server] بيقفل...');
    server.close(() => process.exit(0));
    setTimeout(() => process.exit(0), 5000).unref();
  };

  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);

  return server;
}

if (require.main === module) {
  start();
}

module.exports = { app, start };
