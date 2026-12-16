import 'dart:convert';
import 'dart:io';

import 'package:avenza_core/avenza_core.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every committed `config/*.json` must be accepted by `AppConfig.parse`,
/// exactly as `--dart-define-from-file` would pass it.
void main() {
  final files =
      Directory('config')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('config files exist', () {
    expect(
      files.map((f) => f.uri.pathSegments.last),
      containsAll(<String>[
        'dev.json',
        'dev.android.json',
        'dev.local.example.json',
      ]),
    );
  });

  for (final file in files) {
    test('${file.path} is a valid configuration', () {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      final values = json.map((key, value) => MapEntry(key, '$value'));

      final config = AppConfig.parse(values);

      expect(config.environment, AppEnvironment.dev);
      expect(config.apiBaseUrl.port, 8080);
    });
  }

  test('the Android emulator config targets the host alias', () {
    final json = jsonDecode(
      File('config/dev.android.json').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(json['API_BASE_URL'], 'http://10.0.2.2:8080');
  });
}
