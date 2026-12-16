// ============================================================
//  realtime_service.dart
//  استقبال تحديث الكمية لحظيًا من غير Refresh.
//  السيرفر بيبعت event اسمه "book:quantity" كل ما كمية كتاب تتغيّر.
//  مكان الملف: lib/core/network/realtime_service.dart
// ============================================================

import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

import 'api_client.dart';

/// شكل الحدث اللي جاي من السيرفر.
class BookQuantityEvent {
  const BookQuantityEvent({
    required this.bookId,
    required this.availableQuantity,
    required this.totalQuantity,
    required this.reason,
    this.reservationId,
  });

  final String bookId;
  final int availableQuantity;
  final int totalQuantity;

  /// سبب التغيير: reservation / cancel / expire / collect
  final String reason;
  final String? reservationId;

  bool get isSoldOut => availableQuantity <= 0;

  factory BookQuantityEvent.fromJson(Map<String, dynamic> json) =>
      BookQuantityEvent(
        bookId: (json['bookId'] ?? '').toString(),
        availableQuantity: (json['availableQuantity'] as num?)?.toInt() ?? 0,
        totalQuantity: (json['totalQuantity'] as num?)?.toInt() ?? 0,
        reason: (json['reason'] ?? '').toString(),
        reservationId: json['reservationId']?.toString(),
      );
}

/// اتصال واحد مشترك في التطبيق كله.
class RealtimeService {
  RealtimeService._();

  static final RealtimeService instance = RealtimeService._();

  io.Socket? _socket;

  final StreamController<BookQuantityEvent> _quantities =
      StreamController<BookQuantityEvent>.broadcast();
  final StreamController<bool> _connection = StreamController<bool>.broadcast();

  /// الشاشات بتسمع على الستريم ده.
  Stream<BookQuantityEvent> get quantityUpdates => _quantities.stream;

  /// true/false عشان نعرض شريط "متصل / بيحاول يتصل".
  Stream<bool> get connectionChanges => _connection.stream;

  bool get isConnected => _socket?.connected ?? false;

  /// بتتصل بالتوكن بتاع الأدمن. الاتصال نفسه محمي:
  /// لو التوكن مش موجود أو غلط السيرفر بيرفض الاتصال.
  void connect(String token) {
    if (_socket != null && _socket!.connected) return;
    if (_socket != null) {
      _socket!.dispose();
      _socket = null;
    }

    final socket = io.io(
      NetworkConfig.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth(<String, dynamic>{'token': token})
          .enableReconnection()
          .enableForceNew()
          .build(),
    );

    socket.onConnect((_) => _connection.add(true));
    socket.onDisconnect((_) => _connection.add(false));
    socket.onConnectError((_) => _connection.add(false));
    socket.onError((_) => _connection.add(false));

    socket.on('book:quantity', (dynamic data) {
      if (data is Map) {
        _quantities.add(
          BookQuantityEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      }
    });

    _socket = socket;
  }

  void disconnect() {
    _socket?.dispose();
    _socket = null;
    _connection.add(false);
  }

  /// لازم تتنادى مرة واحدة وقت إغلاق التطبيق.
  void dispose() {
    disconnect();
    _quantities.close();
    _connection.close();
  }
}
