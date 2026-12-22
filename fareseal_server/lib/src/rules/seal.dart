/// The seal: a SHA-256 chain over the trip's events and an Ed25519 signature
/// made by a key that never leaves the phone.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart' as c;
import 'package:cryptography/cryptography.dart';

String sha256Hex(String text) => c.sha256.convert(utf8.encode(text)).toString();

/// The first link of a chain, tied to the phone that wrote it.
String chainStart(String device) => sha256Hex('FareSeal|$device');

/// Adds one event to the chain. [line] is the exact text the phone wrote,
/// so nothing is re-encoded on the way.
String chainNext(String head, String line) => sha256Hex('$head|$line');

/// Adds several events in order.
String chainAll(String head, Iterable<String> lines) =>
    lines.fold(head, chainNext);

/// A short name for a phone, taken from its public key.
String deviceCode(List<int> publicKey) =>
    'FS-${c.sha256.convert(publicKey).toString().substring(0, 10).toUpperCase()}';

/// Checks an Ed25519 signature over [text]. A malformed key or signature is
/// a failed check, not an error.
Future<bool> signatureHolds({
  required String text,
  required String signatureBase64,
  required List<int> publicKey,
}) async {
  try {
    final bytes = base64.decode(base64.normalize(signatureBase64));
    if (bytes.length != 64 || publicKey.length != 32) return false;
    return await Ed25519().verify(
      utf8.encode(text),
      signature: Signature(
        bytes,
        publicKey: SimplePublicKey(publicKey, type: KeyPairType.ed25519),
      ),
    );
  } on FormatException {
    return false;
  } on ArgumentError {
    return false;
  }
}
