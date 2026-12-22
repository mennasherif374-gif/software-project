import 'dart:async';

import 'package:signalr_netcore/signalr_client.dart';

import 'api_client.dart';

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

class RealtimeService {
  RealtimeService._();

  static final RealtimeService instance = RealtimeService._();

  HubConnection? _hub;
  bool _connecting = false;

  final StreamController<BookQuantityEvent> _quantities =
      StreamController<BookQuantityEvent>.broadcast();
  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();
  final StreamController<Map<String, dynamic>> _reservationController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<BookQuantityEvent> get quantityUpdates => _quantities.stream;

  Stream<bool> get connectionChanges => _connectionController.stream;

  /// أي حجز اتغير (اتعمل / اتلغى / اتسلّم / انتهى).
  ///
  /// ملاحظة مهمة عن سيرفر C# (Daleel.Api):
  /// - الإلغاء بيبعت حدث `reservation:cancelled`، والتسليم `reservation:collected`.
  /// - لكن إنشاء الحجز مبعتش حدث حجز خالص، بيبعت `book:quantity` ومعاه
  ///   reason = "reservation" و reservationId = كود الحجز.
  /// عشان كده الستريم ده بيتغذى من الاتنين: أحداث الحجز اللي السيرفر بيبعتها،
  /// وأحداث الكمية اللي معناها إن حجز حصل (reservation / cancel / expire).
  Stream<Map<String, dynamic>> get reservationEvents =>
      _reservationController.stream;

  // ملاحظة: الـ getter العام في signalr_netcore اسمه state (بيرجّع
  // HubConnectionState?), مش hubConnectionState.
  bool get isConnected => _hub?.state == HubConnectionState.Connected;

  void connect(String token) {
    unawaited(_connect(token));
  }

  Future<void> _connect(String token) async {
    if (_connecting || isConnected) return;

    await _stopHub();

    _connecting = true;

    final String url = '${NetworkConfig.baseUrl}/hubs/realtime';

    final HttpConnectionOptions options = HttpConnectionOptions(
      accessTokenFactory: () async => token,
      transport: HttpTransportType.WebSockets,
      skipNegotiation: true,
    );

    final HubConnection hub = HubConnectionBuilder()
        .withUrl(url, options: options)
        .withAutomaticReconnect()
        .build();

    hub.on('book:quantity', _onBookQuantity);
    hub.on('books:snapshot', _onBooksSnapshot);

    // أحداث الحجز اللي سيرفر C# بيبعتها فعلاً.
    hub.on(
      'reservation:cancelled',
      (List<Object?>? arguments) =>
          _onReservationEvent('reservation:cancelled', arguments),
    );
    hub.on(
      'reservation:collected',
      (List<Object?>? arguments) =>
          _onReservationEvent('reservation:collected', arguments),
    );
    // مش موجودين في السيرفر دلوقتي، بس مسجلين عشان لو اتضافوا يشتغلوا
    // من غير أي تعديل في التطبيق.
    hub.on(
      'reservation:created',
      (List<Object?>? arguments) =>
          _onReservationEvent('reservation:created', arguments),
    );
    hub.on(
      'reservation:expired',
      (List<Object?>? arguments) =>
          _onReservationEvent('reservation:expired', arguments),
    );

    hub.onclose(({Exception? error}) {
      _emitConnection(false);
    });
    hub.onreconnecting(({Exception? error}) {
      _emitConnection(false);
    });
    hub.onreconnected(({String? connectionId}) {
      _emitConnection(true);
    });

    _hub = hub;

    try {
      await hub.start();
      _emitConnection(isConnected);
    } catch (_) {
      _emitConnection(false);
    } finally {
      _connecting = false;
    }
  }

  void _onBookQuantity(List<Object?>? arguments) {
    if (arguments == null || arguments.isEmpty) return;

    final dynamic data = arguments.first;
    if (data is! Map) return;

    final BookQuantityEvent event = BookQuantityEvent.fromJson(
      Map<String, dynamic>.from(data),
    );

    _quantities.add(event);

    // السيرفر مبعتش حدث حجز، فبنستنتج إن حجز حصل من سبب تغيّر الكمية.
    _emitReservationFromQuantity(event);
  }

  void _onBooksSnapshot(List<Object?>? arguments) {
    if (arguments == null || arguments.isEmpty) return;

    final dynamic data = arguments.first;
    if (data is! Map) return;

    final dynamic books = data['books'];
    if (books is! List) return;

    for (final dynamic item in books) {
      if (item is! Map) continue;

      final Map<String, dynamic> book = Map<String, dynamic>.from(item);

      _quantities.add(
        BookQuantityEvent(
          bookId: (book['id'] ?? '').toString(),
          availableQuantity: (book['availableQuantity'] as num?)?.toInt() ?? 0,
          totalQuantity: (book['totalQuantity'] as num?)?.toInt() ?? 0,
          reason: 'snapshot',
        ),
      );
    }
  }

  void _onReservationEvent(String name, List<Object?>? arguments) {
    final Map<String, dynamic> event = <String, dynamic>{'event': name};

    if (arguments != null && arguments.isNotEmpty) {
      final dynamic data = arguments.first;
      if (data is Map) {
        event.addAll(Map<String, dynamic>.from(data));
        event['event'] = name;
      }
    }

    if (!_reservationController.isClosed) {
      _reservationController.add(event);
    }
  }

  void _emitReservationFromQuantity(BookQuantityEvent event) {
    const Set<String> reservationReasons = <String>{
      'reservation',
      'cancel',
      'expire',
    };

    if (!reservationReasons.contains(event.reason)) return;
    if (_reservationController.isClosed) return;

    _reservationController.add(<String, dynamic>{
      'event': 'book:quantity',
      'reason': event.reason,
      'reservationId': event.reservationId,
      'bookId': event.bookId,
    });
  }

  void _emitConnection(bool connected) {
    if (!_connectionController.isClosed) {
      _connectionController.add(connected);
    }
  }

  Future<void> _stopHub() async {
    final HubConnection? hub = _hub;
    _hub = null;
    if (hub == null) return;

    try {
      await hub.stop();
    } catch (_) {}
  }

  void disconnect() {
    unawaited(_stopHub());
    _emitConnection(false);
  }

  void dispose() {
    unawaited(_stopHub());
    _quantities.close();
    _connectionController.close();
    _reservationController.close();
  }
}
