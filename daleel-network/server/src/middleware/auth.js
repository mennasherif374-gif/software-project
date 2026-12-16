'use strict';

const jwt = require('jsonwebtoken');
const config = require('../config');

/**
 * بتحمي أي راوت محتاج تسجيل دخول.
 * الهيدر المتوقع:  Authorization: Bearer <token>
 */
function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const [scheme, token] = header.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({
      error: 'UNAUTHORIZED',
      message: 'محتاج تسجيل دخول الأول',
    });
  }

  try {
    req.admin = jwt.verify(token, config.jwtSecret);
    return next();
  } catch (error) {
    const expired = error.name === 'TokenExpiredError';
    return res.status(401).json({
      error: expired ? 'TOKEN_EXPIRED' : 'UNAUTHORIZED',
      message: expired
        ? 'انتهت صلاحية الجلسة، سجّلي دخول تاني'
        : 'التوكن مش صالح',
    });
  }
}

module.exports = { requireAuth };
