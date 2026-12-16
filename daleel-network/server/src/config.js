'use strict';

const fs = require('fs');
const path = require('path');

// قارئ .env بسيط بدون أي مكتبة خارجية.
function loadEnvFile(filePath) {
  if (!fs.existsSync(filePath)) return;
  const content = fs.readFileSync(filePath, 'utf8');
  for (const line of content.split(/\r?\n/)) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith('#')) continue;
    const eq = trimmed.indexOf('=');
    if (eq === -1) continue;
    const key = trimmed.slice(0, eq).trim();
    let value = trimmed.slice(eq + 1).trim();
    if (
      (value.startsWith('"') && value.endsWith('"')) ||
      (value.startsWith("'") && value.endsWith("'"))
    ) {
      value = value.slice(1, -1);
    }
    if (process.env[key] === undefined) process.env[key] = value;
  }
}

const rootDir = path.join(__dirname, '..');
loadEnvFile(path.join(rootDir, '.env'));

const DEV_JWT_SECRET = 'dev-only-change-me-jwt';
const DEV_QR_SECRET = 'dev-only-change-me-qr';

const nodeEnv = process.env.NODE_ENV || 'development';
const isProduction = nodeEnv === 'production';

const config = {
  nodeEnv,
  isProduction,
  port: Number(process.env.PORT || 4000),
  jwtSecret: process.env.JWT_SECRET || DEV_JWT_SECRET,
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '2h',
  qrSecret: process.env.QR_SECRET || DEV_QR_SECRET,
  qrTtlSeconds: Number(process.env.QR_TTL_SECONDS || 900),
  reservationTtlMinutes: Number(process.env.RESERVATION_TTL_MINUTES || 120),
  corsOrigins: (process.env.CORS_ORIGINS || '*')
    .split(',')
    .map((value) => value.trim())
    .filter(Boolean),
  trustProxy: process.env.TRUST_PROXY !== 'false',
  forceHttps: process.env.FORCE_HTTPS === 'true' || isProduction,
  cronEnabled: process.env.CRON_ENABLED !== 'false',
  cronExpression: process.env.CRON_EXPRESSION || '* * * * *',
  cronTimezone: process.env.CRON_TIMEZONE || 'Africa/Cairo',
  adminToolsEnabled: process.env.ENABLE_ADMIN_TOOLS !== 'false',
  dataFile: process.env.DATA_FILE || path.join(rootDir, 'data', 'db.json'),
  seedAdminEmail: process.env.SEED_ADMIN_EMAIL || 'admin@daleel.app',
  seedAdminPassword: process.env.SEED_ADMIN_PASSWORD || 'Admin@1234',
};

// حماية: السيرفر بيرفض يشتغل في الإنتاج بمفاتيح التطوير.
if (isProduction) {
  const missing = [];
  if (!process.env.JWT_SECRET || config.jwtSecret === DEV_JWT_SECRET) missing.push('JWT_SECRET');
  if (!process.env.QR_SECRET || config.qrSecret === DEV_QR_SECRET) missing.push('QR_SECRET');
  if (missing.length > 0) {
    console.error('[config] مفاتيح سرية ناقصة في الإنتاج: ' + missing.join(', '));
    throw new Error('Missing production secrets: ' + missing.join(', '));
  }
}

module.exports = config;
