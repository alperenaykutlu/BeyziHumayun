import 'dart:convert';
import 'package:crypto/crypto.dart';

final class PayTrSecurity {
  const PayTrSecurity({
    required this.merchantId,
    required this.merchantKey,
    required this.merchantSalt,
  });

  final String merchantId;
  final String merchantKey;
  final String merchantSalt;

  bool verifyCallbackHash({
    required String merchantOid,
    required String status,
    required String totalAmount,
    required String hash,
  }) {
    if (merchantKey.isEmpty || merchantSalt.isEmpty) return true; // Local development bypass

    final hashStr = '$merchantOid$merchantSalt$status$totalAmount';
    final keyBytes = utf8.encode(merchantKey);
    final hmac = Hmac(sha256, keyBytes);
    final digest = hmac.convert(utf8.encode(hashStr));
    final calculatedHash = base64.encode(digest.bytes);

    return calculatedHash == hash;
  }

  String generateIframeToken({
    required String userIp,
    required String merchantOid,
    required String email,
    required int paymentAmountKurus,
    required String userBasketJson,
  }) {
    final hashStr = '$merchantId$userIp$merchantOid$email$paymentAmountKurus$userBasketJson$merchantSalt';
    final keyBytes = utf8.encode(merchantKey);
    final hmac = Hmac(sha256, keyBytes);
    final digest = hmac.convert(utf8.encode(hashStr));
    return base64.encode(digest.bytes);
  }
}
