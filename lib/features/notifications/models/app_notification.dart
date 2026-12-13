import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// نوع الإشعار، وبيحدد الأيقونة واللون والاسم اللي بيظهروا في الشاشة.
enum NotificationType {
  reservation('حجز', Icons.bookmark_added_rounded, AppColors.success),
  reminder('تذكير', Icons.alarm_rounded, AppColors.gold),
  book('كتب', Icons.menu_book_rounded, AppColors.blue),
  publisher('ناشرون', Icons.business_rounded, AppColors.purple),
  system('النظام', Icons.info_outline_rounded, AppColors.grey);

  const NotificationType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static NotificationType fromName(String name) {
    for (final NotificationType type in NotificationType.values) {
      if (type.name == name) return type;
    }
    return NotificationType.system;
  }
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final DateTime time;
  bool isRead;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.name,
      'title': title,
      'message': message,
      'time': time.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      type: NotificationType.fromName((json['type'] as String?) ?? 'system'),
      title: json['title'] as String,
      message: json['message'] as String,
      time: DateTime.parse(json['time'] as String),
      isRead: (json['isRead'] as bool?) ?? false,
    );
  }
}
