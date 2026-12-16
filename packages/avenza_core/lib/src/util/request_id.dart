import 'dart:math';

/// Produces a value for the `X-Request-ID` header.
typedef RequestIdGenerator = String Function();

final Random _secureRandom = Random.secure();

/// Returns a random RFC 4122 version 4 UUID, for example
/// `0f8fad5b-d9cb-469f-a165-70867728950e`.
///
/// Used for `X-Request-ID` and, later, `Idempotency-Key`. Pass [random] only
/// in tests.
String generateUuidV4([Random? random]) {
  final rng = random ?? _secureRandom;
  final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
