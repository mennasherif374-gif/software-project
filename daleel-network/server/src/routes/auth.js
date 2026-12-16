'use strict';

const express = require('express');
const jwt = require('jsonwebtoken');
const config = require('../config');
const db = require('../db');
const { verifyPassword } = require('../services/passwords');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();

// حد بسيط لمحاولات الدخول: 10 محاولات كل 5 دقايق لكل IP.
// بيمنع تخمين الباسورد بالتكرار (brute force).
const attempts = new Map();
const WINDOW_MS = 5 * 60 * 1000;
const MAX_ATTEMPTS = 10;

function loginLimiter(req, res, next) {
  const key = req.ip || 'unknown';
  const now = Date.now();
  const record = attempts.get(key) || { count: 0, resetAt: now + WINDOW_MS };

  if (now > record.resetAt) {
    record.count = 0;
    record.resetAt = now + WINDOW_MS;
  }

  record.count += 1;
  attempts.set(key, record);

  if (record.count > MAX_ATTEMPTS) {
    return res.status(429).json({
      error: 'TOO_MANY_ATTEMPTS',
      message: 'محاولات كتير، استني شوية وجرّبي تاني',
    });
  }

  return next();
}

function publicAdmin(admin) {
  return {
    id: admin.id,
    name: admin.name,
    email: admin.email,
    role: admin.role,
  };
}

// POST /api/auth/login
router.post('/login', loginLimiter, (req, res) => {
  const { email, password } = req.body || {};

  if (!email || !password) {
    return res.status(400).json({
      error: 'VALIDATION',
      message: 'الإيميل والباسورد مطلوبين',
    });
  }

  const admin = db
    .data()
    .admins.find(
      (item) => item.email.toLowerCase() === String(email).trim().toLowerCase(),
    );

  const ok = admin ? verifyPassword(password, admin.passwordHash) : false;

  // نفس الرد في الحالتين، عشان محدش يعرف الإيميل مسجّل ولا لأ.
  if (!ok) {
    return res.status(401).json({
      error: 'INVALID_CREDENTIALS',
      message: 'الإيميل أو الباسورد غلط',
    });
  }

  const token = jwt.sign(
    { sub: admin.id, email: admin.email, role: admin.role, name: admin.name },
    config.jwtSecret,
    { expiresIn: config.jwtExpiresIn },
  );

  return res.json({
    token,
    tokenType: 'Bearer',
    expiresIn: config.jwtExpiresIn,
    admin: publicAdmin(admin),
  });
});

// GET /api/auth/me - بنتأكد إن التوكن لسه شغال
router.get('/me', requireAuth, (req, res) => {
  const admin = db.data().admins.find((item) => item.id === req.admin.sub);

  if (!admin) {
    return res.status(401).json({
      error: 'UNAUTHORIZED',
      message: 'الحساب مش موجود',
    });
  }

  return res.json({ admin: publicAdmin(admin) });
});

module.exports = router;
