class BackendConfig {
  /// Default sementara: http://192.168.1.20:3000
  /// Ini dikhususkan untuk physical device development agar langsung jalan.
  /// 
  /// Untuk override (misal emulator), gunakan:
  /// flutter run --dart-define=BACKEND_BASE_URL=http://10.0.2.2:3000
  static const String baseUrl = String.fromEnvironment(
    'BACKEND_BASE_URL',
    defaultValue: 'https://verdant-ai-backend.vercel.app',
  );

  /// Helper untuk menyambungkan path dengan base URL dengan aman tanpa double slash
  static String buildUrl(String path) {
    String cleanBaseUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    String cleanPath = path.startsWith('/') ? path : '/$path';
    return '$cleanBaseUrl$cleanPath';
  }
}
