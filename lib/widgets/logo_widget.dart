import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Popcorn bucket + 3D glasses style logo (equivalent when no asset image).
class LogoWidget extends StatelessWidget {
  final double size;

  const LogoWidget({super.key, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Popcorn bucket shape
          Container(
            width: size * 0.85,
            height: size * 0.6,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryRed,
                  AppColors.primaryRed.withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(size * 0.08),
                topRight: Radius.circular(size * 0.08),
                bottomLeft: Radius.circular(size * 0.2),
                bottomRight: Radius.circular(size * 0.2),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.movie_creation,
                size: size * 0.4,
                color: Colors.amber.shade200,
              ),
            ),
          ),
          SizedBox(height: size * 0.05),
          // 3D glasses
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.visibility, size: size * 0.25, color: AppColors.primaryBlue),
              SizedBox(width: size * 0.15),
              Icon(Icons.visibility, size: size * 0.25, color: AppColors.primaryRed),
            ],
          ),
        ],
      ),
    );
  }
}
