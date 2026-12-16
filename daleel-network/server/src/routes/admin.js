'use strict';

const express = require('express');
const config = require('../config');
const { requireAuth } = require('../middleware/auth');
const { expireOverdueReservations } = require('../jobs/expireReservations');

const router = express.Router();

/**
 * POST /api/admin/run-expiry
 * بتشغّل مهمة الـ cron فورًا بدل ما تستني الدقيقة الجاية.
 * مفيدة في الديمو قدام الدكتور، ومحمية بالتوكن.
 */
router.post('/run-expiry', requireAuth, (req, res) => {
  if (!config.adminToolsEnabled) {
    return res.status(404).json({
      error: 'DISABLED',
      message: 'الأداة دي متقفلة في السيرفر',
    });
  }

  const expired = expireOverdueReservations();

  return res.json({
    ranAt: new Date().toISOString(),
    expiredCount: expired.length,
    expired,
  });
});

module.exports = router;
