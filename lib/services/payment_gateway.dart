import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';

enum GatewayState { pending, processing, paid, failed, cancelled }

class GatewaySession {
  final String tranId;

  /// Raw KHQR / payment string to render as a QR code (if the backend returns one).
  final String? qrString;

  /// Hosted checkout page to open in a browser or the ABA app (if returned).
  final String? checkoutUrl;
  final DateTime? expiresAt;
  const GatewaySession({
    required this.tranId,
    this.qrString,
    this.checkoutUrl,
    this.expiresAt,
  });
}

class GatewayException implements Exception {
  final String message;
  const GatewayException(this.message);
  @override
  String toString() => message;
}

/// Talks to YOUR payment backend, which in turn talks to ABA PayWay.
///
/// The backend owns the PayWay Merchant ID / API key / RSA key and signs the
/// requests. This client never sees a secret and never decides that a payment
/// succeeded: it only asks the backend, which must verify with PayWay
/// (check-transaction API or the push-back callback).
///
/// Endpoints (our own contract — see PAYMENT_BACKEND.md):
///   POST {base}/payments/aba/create   -> {tranId, qrString?, checkoutUrl?, expiresAt?}
///   GET  {base}/payments/aba/status/{tranId} -> {status: pending|processing|paid|failed|cancelled}
class AbaBackendGateway {
  AbaBackendGateway({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const _timeout = Duration(seconds: 20);

  Uri _u(String path) => Uri.parse(
    '${AppConfig.paymentBackendUrl.replaceAll(RegExp(r'/+$'), '')}$path',
  );

  Future<GatewaySession> create({
    required String orderId,
    required double amount,
    required String customerName,
    required String customerEmail,
  }) async {
    try {
      final res = await _client
          .post(
            _u('/payments/aba/create'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'orderId': orderId,
              'amount': double.parse(amount.toStringAsFixed(2)),
              'currency': 'USD',
              'customerName': customerName,
              'customerEmail': customerEmail,
            }),
          )
          .timeout(_timeout);
      if (res.statusCode != 200 && res.statusCode != 201) {
        throw GatewayException('Payment server returned ${res.statusCode}.');
      }
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      final id = j['tranId']?.toString();
      if (id == null || id.isEmpty) {
        throw const GatewayException('Payment server sent no transaction id.');
      }
      return GatewaySession(
        tranId: id,
        qrString: j['qrString']?.toString(),
        checkoutUrl: j['checkoutUrl']?.toString(),
        expiresAt: j['expiresAt'] != null
            ? DateTime.tryParse(j['expiresAt'].toString())
            : null,
      );
    } on TimeoutException {
      throw const GatewayException(
        'The payment server did not respond in time.',
      );
    } on GatewayException {
      rethrow;
    } catch (e) {
      throw GatewayException(
        'Could not reach the payment server. Check your connection.',
      );
    }
  }

  Future<GatewayState> status(String tranId) async {
    try {
      final res = await _client
          .get(_u('/payments/aba/status/${Uri.encodeComponent(tranId)}'))
          .timeout(_timeout);
      if (res.statusCode != 200) {
        throw GatewayException('Status check failed (${res.statusCode}).');
      }
      final s = (jsonDecode(res.body) as Map<String, dynamic>)['status']
          ?.toString()
          .toLowerCase();
      return switch (s) {
        'paid' => GatewayState.paid,
        'processing' => GatewayState.processing,
        'failed' => GatewayState.failed,
        'cancelled' || 'canceled' => GatewayState.cancelled,
        _ => GatewayState.pending,
      };
    } on TimeoutException {
      throw const GatewayException(
        'The payment server did not respond in time.',
      );
    } on GatewayException {
      rethrow;
    } catch (_) {
      throw const GatewayException('Could not reach the payment server.');
    }
  }
}
