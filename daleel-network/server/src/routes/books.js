'use strict';

const express = require('express');
const db = require('../db');

const router = express.Router();

function publicBook(book) {
  return {
    id: book.id,
    title: book.title,
    author: book.author,
    publisher: book.publisher,
    category: book.category,
    price: book.price,
    totalQuantity: book.totalQuantity,
    availableQuantity: book.availableQuantity,
    isAvailable: book.availableQuantity > 0,
  };
}

// GET /api/books
router.get('/', (req, res) => {
  const books = db.data().books.map(publicBook);
  res.json({ count: books.length, books });
});

// GET /api/books/:id
router.get('/:id', (req, res) => {
  const book = db.data().books.find((item) => item.id === req.params.id);

  if (!book) {
    return res.status(404).json({
      error: 'BOOK_NOT_FOUND',
      message: 'الكتاب مش موجود',
    });
  }

  return res.json({ book: publicBook(book) });
});

module.exports = router;
