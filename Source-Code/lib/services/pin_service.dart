import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Holds a salted SHA-256 digest pair for the local 4-digit Vault PIN.
class PinCredentials {
  const PinCredentials({
    required this.hash,
    required this.salt,
  });

  final String hash;
  final String salt;
}

/// Offline salted SHA-256 PIN hashing and constant-time verification service.
///
/// The plaintext PIN is never written to storage.
class PinService {
  const PinService();

  static const int pinLength = 4;

  static bool isValidPin(String pin) =>
      pin.length == pinLength && RegExp(r'^\d{4}$').hasMatch(pin);

  /// Creates a random 16-byte salt and hashes [pin] with SHA-256.
  PinCredentials createCredentials(String pin) {
    if (!isValidPin(pin)) {
      throw ArgumentError('PIN must be exactly $pinLength digits.');
    }
    final random = Random.secure();
    final saltBytes = List<int>.generate(16, (_) => random.nextInt(256));
    final salt = base64UrlEncode(saltBytes);
    final hash = hashPin(pin, salt);
    return PinCredentials(hash: hash, salt: salt);
  }

  /// Computes the SHA-256 digest for [pin] combined with [salt].
  String hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }

  /// Constant-time check comparing [pin] against stored [expectedHash] & [salt].
  bool verifyPin({
    required String pin,
    required String? expectedHash,
    required String? salt,
  }) {
    if (expectedHash == null ||
        expectedHash.isEmpty ||
        salt == null ||
        salt.isEmpty ||
        !isValidPin(pin)) {
      return false;
    }
    final candidate = hashPin(pin, salt);
    if (candidate.length != expectedHash.length) return false;
    var diff = 0;
    for (var i = 0; i < candidate.length; i++) {
      diff |= candidate.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }
}
