import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';

class ImageUtil {
  static bool isSupabaseUrl(String url) {
    return url.contains('supabase.co/storage');
  }

  static Map<String, String>? getImageHeaders(String url) {
    if (isSupabaseUrl(url)) {
      return {
        'Cache-Control': 'public, max-age=31536000',
      };
    }
    return null;
  }

  static Widget buildNetworkImage(
    String? imageUrl, {
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
    double? width,
    double? height,
  }) {
    // if an asset path is provided, just render it as an asset image
    if (imageUrl != null && imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
      );
    }

    if (imageUrl == null || imageUrl.isEmpty) {
      return errorWidget ?? _buildDefaultPlaceholder();
    }

    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,
      headers: getImageHeaders(imageUrl),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        
        return placeholder ??
            Container(
              color: AppColors.colorLightGrey,
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                  color: AppColors.colorPrimary,
                  strokeWidth: 2,
                ),
              ),
            );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Image load failed: $imageUrl');
        debugPrint('Error: $error');
        
        return errorWidget ?? _buildDefaultPlaceholder();
      },
    );
  }

  static Widget _buildDefaultPlaceholder() {
    return Container(
      color: AppColors.colorLightGrey,
      child: Center(
        child: Icon(
          Icons.book,
          size: 48,
          color: AppColors.colorGrey.withOpacity(0.3),
        ),
      ),
    );
  }

  static Future<bool> testImageUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      debugPrint('🔍 Testing image URL: $url');
      debugPrint('   - Host: ${uri.host}');
      debugPrint('   - Path: ${uri.path}');
      debugPrint('   - Is Supabase: ${isSupabaseUrl(url)}');
      return true;
    } catch (e) {
      debugPrint('Invalid URL: $e');
      return false;
    }
  }
}
