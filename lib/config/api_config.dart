/// 📱 API Configuration untuk Backend-Absensi
///
/// SETUP:
/// 1. Development dengan Ngrok:
///    - Run: php artisan serve (port 8000)
///    - Run: ngrok http 8000
///    - Copy URL dari ngrok, contoh: https://abc123def.ngrok.io
///    - Update BASE_URL di bawah
///
/// 2. Local Network:
///    - Set static IP di router, contoh: 192.168.1.100
///    - Perbarui BASE_URL: http://192.168.1.100:8000
///
/// 3. Production:
///    - Update dengan domain production
library;

class ApiConfig {
  // ============================================
  // ✏️ UPDATE SESUAI ENVIRONMENT ANDA
  // ============================================

  /// 🌐 Base URL Backend
  ///
  /// Ngrok Example: https://abc123def.ngrok.io
  /// Local Example: http://192.168.1.100:8000
  /// Production Example: https://api.company.com
  ///
  /// Default: Apache Laragon di laptop (IP Wi-Fi, port 80). Saat IP laptop
  /// berubah, ganti nilai di bawah atau jalankan tanpa mengubah kode:
  /// flutter run --dart-define=API_BASE_URL=http://IP_BARU/backend-absensi/public
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.18.17/backend-absensi/public',
  );

  /// Untuk demo dengan Ngrok, ganti menjadi:
  // static const String baseUrl = 'https://lucid-urban-enclosure.ngrok-free.dev';

  /// Untuk local network:
  // static const String baseUrl = 'http://192.168.1.100:8000';

  // ============================================
  // API Endpoints
  // ============================================

  static const String apiVersion = '/api';

  // Auth Endpoints
  static const String loginEndpoint = '$apiVersion/login';
  static const String logoutEndpoint = '$apiVersion/logout';
  static const String refreshTokenEndpoint = '$apiVersion/refresh';
  static const String changePasswordEndpoint = '$apiVersion/password';
  static const String getUserEndpoint = '$apiVersion/user';

  // Attendance Endpoints
  static const String attendancesEndpoint = '$apiVersion/attendances';
  static const String attendancesTodayEndpoint =
      '$apiVersion/attendances/today';
  static const String referencePhotoEndpoint = '$apiVersion/reference-photo';

  // Settings Endpoints
  static const String settingsEndpoint = '$apiVersion/settings';

  // ============================================
  // Network Configuration
  // ============================================

  static const Duration connectionTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
  static const int maxRetries = 3;

  /// Interval untuk retry request (dalam milliseconds)
  static const int retryDelayMs = 1000;

  // ============================================
  // Helper Methods
  // ============================================

  /// Build complete URL dari endpoint
  static String buildUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }

  /// Build attendance history URL
  static String buildAttendanceHistoryUrl(String nip) {
    return '$baseUrl$apiVersion/attendances/$nip';
  }

  /// Build attendance photo URL
  static String buildAttendancePhotoUrl(String id, String type) {
    return '$baseUrl$apiVersion/attendances/$id/photo/$type';
  }

  /// Get full URL untuk debugging
  static String getFullBaseUrl() {
    return baseUrl;
  }

  // ============================================
  // Environment Detection
  // ============================================

  /// Detect apakah menggunakan ngrok
  static bool isNgrokUrl() {
    return baseUrl.contains('ngrok.io');
  }

  /// Detect apakah local network
  static bool isLocalNetwork() {
    return baseUrl.contains('192.168') || baseUrl.contains('localhost');
  }

  /// Get environment name untuk logging
  static String getEnvironmentName() {
    if (isNgrokUrl()) {
      return 'Ngrok (Demo)';
    } else if (isLocalNetwork()) {
      return 'Local Network';
    } else {
      return 'Production';
    }
  }
}
