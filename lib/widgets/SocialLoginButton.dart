import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class SocialLoginButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final IconData? icon;
  final String? imageAsset;

  const SocialLoginButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.icon,
    this.imageAsset,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        side: const BorderSide(color: AppColors.textLight),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (imageAsset != null)
            Image.asset(
              imageAsset!,
              height: 24,
              width: 24,
            ),
          if (icon != null)
            Icon(
              icon!,
              size: 24,
              color: AppColors.textDark,
            ),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}