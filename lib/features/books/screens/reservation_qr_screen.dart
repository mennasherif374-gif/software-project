import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_time.dart';
import '../data/reservation_store.dart';
import '../models/book.dart';
import '../models/reservation.dart';

/// عرض رمز QR لحجز قائم، بيتفتح من «حجوزاتي».
class ReservationQrScreen extends StatefulWidget {
  const ReservationQrScreen({
    super.key,
    required this.reservation,
    required this.book,
  });

  final Reservation reservation;
  final Book book;

  @override
  State<ReservationQrScreen> createState() => _ReservationQrScreenState();
}

class _ReservationQrScreenState extends State<ReservationQrScreen> {
  @override
  void initState() {
    super.initState();
    ReservationStore.instance.startTicker();
  }

  @override
  void dispose() {
    ReservationStore.instance.stopTicker();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ReservationStore.instance,
      builder: (BuildContext context, Widget? child) {
        final DateTime now = DateTime.now();
        final bool expired = widget.reservation.isExpired(now);
        final Duration remaining = widget.reservation.remaining(now);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text('رمز الحجز')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: <Widget>[
                      LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints c) {
                          final double size =
                              (c.maxWidth - 24).clamp(120.0, 240.0);
                          return QrImageView(
                            data: widget.reservation.code,
                            version: QrVersions.auto,
                            size: size,
                            gapless: true,
                            backgroundColor: AppColors.white,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: AppColors.primary,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: AppColors.black,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      SelectableText(
                        widget.reservation.code,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${widget.book.title} • ${widget.book.hall} • ${widget.book.booth}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: expired
                        ? AppColors.softRed
                        : AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        expired
                            ? Icons.timer_off_rounded
                            : Icons.timer_rounded,
                        color: expired ? AppColors.error : AppColors.primary,
                        size: 26,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        expired
                            ? 'انتهت مدة الحجز'
                            : 'ينتهي بعد ${AppTime.durationLabel(remaining)}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: expired
                              ? AppColors.error
                              : AppColors.primary,
                        ),
                      ),
                      if (!expired) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          AppTime.countdown(remaining),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ينتهي في ${AppTime.clock(widget.reservation.expiresAt)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'اعرض هذا الرمز على البائع في الجناح لاستلام الكتاب.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: AppColors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
