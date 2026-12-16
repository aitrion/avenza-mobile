import 'dart:math';

import 'package:avenza_core/avenza_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final uuidV4 = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  test('generates RFC 4122 version 4 UUIDs', () {
    for (var i = 0; i < 200; i++) {
      expect(generateUuidV4(), matches(uuidV4));
    }
  });

  test('generates unique values', () {
    final ids = {for (var i = 0; i < 1000; i++) generateUuidV4()};
    expect(ids, hasLength(1000));
  });

  test('is deterministic for a seeded random', () {
    expect(generateUuidV4(Random(1)), generateUuidV4(Random(1)));
  });
}
