import 'branding.dart';

/// Build-time configuration. Nothing secret lives here — never put merchant
/// secrets, RSA keys or service-account files in the Flutter app.
///
/// Pass values at build time, for example:
///   flutter build apk --release \
///     --dart-define=GOOGLE_SERVER_CLIENT_ID=xxxx.apps.googleusercontent.com \
///     --dart-define=PAYMENT_BACKEND_URL=https://your-server.example.com
class AppConfig {
  AppConfig._();

  /// OAuth *Web application* client ID from Google Cloud (required by
  /// google_sign_in on Android). This is a public identifier, not a secret.
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static bool get googleConfigured => googleServerClientId.isNotEmpty;

  /// Base URL of YOUR payment backend (the server that holds the ABA PayWay
  /// sandbox credentials and verifies payments). Empty = not configured.
  static const paymentBackendUrl = String.fromEnvironment(
    'PAYMENT_BACKEND_URL',
  );
  static bool get abaBackendConfigured => paymentBackendUrl.isNotEmpty;

  // ---- store details printed on invoices (edit to match your business)
  static const storeName = Brand.name;
  static const storeTagline = Brand.tagline;
  static const storeAddress = 'No. 123, Street 271, Phnom Penh, Cambodia';
  static const storePhone = '+855 12 345 678';
  static const storeEmail = 'support@ecommercefashion.example';
  static const storeWebsite = 'www.soleandco.example';
  static const returnPolicy =
      'Unworn items in original packaging can be returned within 14 days of delivery.';
}
