import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class AppImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;

  const AppImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? BorderRadius.zero;

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return ClipRRect(
        borderRadius: effectiveRadius,
        child: placeholder ?? _buildDefaultPlaceholder(context),
      );
    }

    var url = imageUrl!.trim();

    // Legacy relative server paths (e.g. "/uploads/...") no longer resolve
    // to any server; show the placeholder instead of a broken image.
    if (url.startsWith('/')) {
      return ClipRRect(
        borderRadius: effectiveRadius,
        child: placeholder ?? _buildDefaultPlaceholder(context),
      );
    }

    // 1. Base64 Data URL or Raw Base64 String
    if (url.startsWith('data:image') || _isLikelyBase64(url)) {
      try {
        final cleanBase64 = url.contains(',') ? url.split(',').last : url;
        final Uint8List bytes = base64Decode(cleanBase64.trim());
        return ClipRRect(
          borderRadius: effectiveRadius,
          child: Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, __, ___) => placeholder ?? _buildDefaultPlaceholder(context),
          ),
        );
      } catch (_) {
        return ClipRRect(
          borderRadius: effectiveRadius,
          child: placeholder ?? _buildDefaultPlaceholder(context),
        );
      }
    }

    // 2. Network Image (HTTP / HTTPS)
    return ClipRRect(
      borderRadius: effectiveRadius,
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.surfaceDarkElevated
                : const Color(0xFFF1F5F9),
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return placeholder ?? _buildDefaultPlaceholder(context);
        },
      ),
    );
  }

  bool _isLikelyBase64(String str) {
    if (str.length > 100 && !str.startsWith('http://') && !str.startsWith('https://') && !str.startsWith('/')) {
      return true;
    }
    return false;
  }

  Widget _buildDefaultPlaceholder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDarkElevated : const Color(0xFFF1F5F9),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AppColors.surfaceDarkElevated,
                  AppColors.surfaceDark,
                ]
              : [
                  const Color(0xFFF8FAFC),
                  const Color(0xFFE2E8F0),
                ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withAlpha(25),
              ),
              child: const Icon(
                Icons.volunteer_activism,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'منصة الخير',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.primary.withAlpha(180),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
