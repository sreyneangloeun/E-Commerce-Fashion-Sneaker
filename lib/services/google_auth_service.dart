import 'package:google_sign_in/google_sign_in.dart';

import '../core/config.dart';

enum GoogleAuthOutcome { success, cancelled, notConfigured, failed }

class GoogleAuthResult {
  final GoogleAuthOutcome outcome;
  final String? id, name, email, photoUrl, message;
  const GoogleAuthResult(
    this.outcome, {
    this.id,
    this.name,
    this.email,
    this.photoUrl,
    this.message,
  });
}

/// Thin wrapper around google_sign_in 7.x (`GoogleSignIn.instance`).
class GoogleAuthService {
  static bool _initialized = false;

  static Future<GoogleAuthResult> signIn() async {
    if (!AppConfig.googleConfigured) {
      return const GoogleAuthResult(GoogleAuthOutcome.notConfigured);
    }
    try {
      final gs = GoogleSignIn.instance;
      if (!_initialized) {
        // initialize() must be called exactly once.
        await gs.initialize(serverClientId: AppConfig.googleServerClientId);
        _initialized = true;
      }
      if (!gs.supportsAuthenticate()) {
        return const GoogleAuthResult(
          GoogleAuthOutcome.failed,
          message: 'Google Sign-In is not supported on this platform.',
        );
      }
      final a = await gs.authenticate();
      return GoogleAuthResult(
        GoogleAuthOutcome.success,
        id: a.id,
        name: a.displayName,
        email: a.email,
        photoUrl: a.photoUrl,
      );
    } on GoogleSignInException catch (e) {
      switch (e.code) {
        case GoogleSignInExceptionCode.canceled:
          return const GoogleAuthResult(GoogleAuthOutcome.cancelled);
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          return GoogleAuthResult(
            GoogleAuthOutcome.failed,
            message:
                'Google Sign-In is misconfigured (check package name, SHA-1 and client IDs). ${e.description ?? ''}'
                    .trim(),
          );
        default:
          return GoogleAuthResult(
            GoogleAuthOutcome.failed,
            message:
                'Google sign-in failed. ${e.description ?? 'Please try again.'}'
                    .trim(),
          );
      }
    } catch (e) {
      return GoogleAuthResult(
        GoogleAuthOutcome.failed,
        message: 'Google sign-in failed: $e',
      );
    }
  }

  static Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
