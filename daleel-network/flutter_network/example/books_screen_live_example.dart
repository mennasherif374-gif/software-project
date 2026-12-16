// ============================================================
//  مثال عملي: ربط شاشة الكتب بالكمية اللحظية.
//  ده ملف توضيحي بس - مش لازم تحطيه في المشروع زي ما هو،
//  الفكرة إنك تعملي نفس الحاجات جوه admin_books_screen.dart
//  وتستبدلي الليستة الثابتة books ببيانات جاية من السيرفر.
// ============================================================

import 'dart:async';

import 'package:flutter/material.dart';

// لو نسختي الملف ده جوّه lib/features/books/screens/ خلي الاستيراد كده:
import 'package:admin_daleel/core/network/api_client.dart';
import 'package:admin_daleel/core/network/auth_service.dart';
import 'package:admin_daleel/core/network/realtime_service.dart';

class BooksLiveExample extends StatefulWidget {
  const BooksLiveExample({super.key});

  @override
  State<BooksLiveExample> createState() => _BooksLiveExampleState();
}

class _BooksLiveExampleState extends State<BooksLiveExample> {
  List<Map<String, dynamic>> _books = <Map<String, dynamic>>[];
  bool _loading = true;
  String? _error;
  StreamSubscription<BookQuantityEvent>? _liveSub;

  @override
  void initState() {
    super.initState();
    _loadBooks();
    _listenToQuantity();
  }

  @override
  void dispose() {
    _liveSub?.cancel();
    super.dispose();
  }

  /// 1) نجيب الكتب مرة واحدة من السيرفر.
  Future<void> _loadBooks() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final json = await AuthService.instance.api.get('/api/books');
      final list = (json['books'] as List?) ?? <dynamic>[];
      if (!mounted) return;
      setState(() {
        _books = list
            .whereType<Map>()
            .map((b) => Map<String, dynamic>.from(b))
            .toList();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  /// 2) نسمع على الحدث اللحظي ونحدّث الكمية من غير ما نعمل Refresh.
  void _listenToQuantity() {
    _liveSub = RealtimeService.instance.quantityUpdates.listen((event) {
      if (!mounted) return;
      setState(() {
        final index = _books.indexWhere((b) => b['id'] == event.bookId);
        if (index != -1) {
          _books[index] = <String, dynamic>{
            ..._books[index],
            'availableQuantity': event.availableQuantity,
            'totalQuantity': event.totalQuantity,
          };
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadBooks,
              child: const Text('حاولي تاني'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _books.length,
      itemBuilder: (context, index) {
        final book = _books[index];
        final available = (book['availableQuantity'] as num?)?.toInt() ?? 0;
        final total = (book['totalQuantity'] as num?)?.toInt() ?? 0;

        return ListTile(
          title: Text((book['title'] ?? '').toString()),
          subtitle: Text('${book['author']} • ${book['publisher']}'),
          trailing: Chip(
            backgroundColor: available > 0
                ? Colors.green.shade100
                : Colors.red.shade100,
            label: Text('متاح $available من $total'),
          ),
        );
      },
    );
  }
}
