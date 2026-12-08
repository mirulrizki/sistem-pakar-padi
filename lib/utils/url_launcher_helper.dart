import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlLauncherHelper {
  static Future<void> openPurchaseLink(BuildContext context, String url) async {
    final uri = Uri.tryParse(url.trim());

    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Tautan produk tidak valid.',
              style: TextStyle(fontFamily: 'Inter', color: Colors.white),
            ),
            backgroundColor: Color(0xFFBA1A1A),
          ),
        );
      }
      return;
    }

    debugPrint('Opening marketplace URL: ${uri.toString()}');

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        debugPrint('launchUrl returned false');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Tautan produk tidak dapat dibuka.',
                style: TextStyle(fontFamily: 'Inter', color: Colors.white),
              ),
              backgroundColor: Color(0xFFBA1A1A),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Marketplace launch error: $e');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Tautan produk tidak dapat dibuka.',
              style: TextStyle(fontFamily: 'Inter', color: Colors.white),
            ),
            backgroundColor: Color(0xFFBA1A1A),
          ),
        );
      }
    }
  }
}

