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

  Stream<BookQuantityEvent> get quantityUpdates => _quantities.stream;

  Stream<bool> get connectionChanges => _connectionController.stream;

  bool get isConnected =>
      _hub?.hubConnectionState == HubConnectionState.Connected;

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
    if (data is Map) {
      _quantities.add(
        BookQuantityEvent.fromJson(Map<String, dynamic>.from(data)),
      );
    }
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
  }
}
