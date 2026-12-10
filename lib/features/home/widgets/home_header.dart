import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Greeting
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'مرحبًا، منة',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'استمتعي بتجربة مميزة للكتب',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
        ),

        // Notifications
        IconButton(
          onPressed: () {
            // هنربط شاشة الإشعارات بعدين
          },
          icon: const Icon(
            Icons.notifications,
            size: 20,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }
}