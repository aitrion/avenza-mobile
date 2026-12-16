import 'package:avenza_core/avenza_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig.parse', () {
    test('accepts a valid dev config and normalises the origin', () {
      final config = AppConfig.parse(const {
        'APP_ENV': 'dev',
        'API_BASE_URL': 'http://localhost:8080/',
        'HTTP_LOGS': 'true',
      });

      expect(config.environment, AppEnvironment.dev);
      expect(config.apiBaseUrl.toString(), 'http://localhost:8080');
      expect(config.httpLogs, isTrue);
    });

    test('allows http only in dev', () {
      expect(
        () => AppConfig.parse(const {
          'APP_ENV': 'staging',
          'API_BASE_URL': 'http://api.example.test',
        }),
        throwsA(
          isA<AppConfigException>().having(
            (e) => e.problems.single,
            'problem',
            contains('must use https for staging'),
          ),
        ),
      );
    });

    test('accepts https for prod', () {
      final config = AppConfig.parse(const {
        'APP_ENV': 'prod',
        'API_BASE_URL': 'https://api.example.test',
      });

      expect(config.environment.isProduction, isTrue);
      expect(config.httpLogs, isFalse);
    });

    test('reports every missing key at once', () {
      expect(
        () => AppConfig.parse(const {}),
        throwsA(
          isA<AppConfigException>().having(
            (e) => e.problems,
            'problems',
            hasLength(2),
          ),
        ),
      );
    });

    final invalid = <String, Map<String, String>>{
      'unknown environment': {
        'APP_ENV': 'production',
        'API_BASE_URL': 'https://api.example.test',
      },
      'relative URL': {'APP_ENV': 'dev', 'API_BASE_URL': 'localhost:8080'},
      'non-http scheme': {'APP_ENV': 'dev', 'API_BASE_URL': 'ftp://host'},
      'URL with path': {
        'APP_ENV': 'dev',
        'API_BASE_URL': 'http://localhost:8080/api/v1',
      },
      'URL with query': {
        'APP_ENV': 'dev',
        'API_BASE_URL': 'http://localhost:8080?x=1',
      },
      'URL with credentials': {
        'APP_ENV': 'dev',
        'API_BASE_URL': 'http://user:pass@localhost:8080',
      },
      'invalid HTTP_LOGS': {
        'APP_ENV': 'dev',
        'API_BASE_URL': 'http://localhost:8080',
        'HTTP_LOGS': 'yes',
      },
    };
    for (final MapEntry(:key, :value) in invalid.entries) {
      test('rejects $key', () {
        expect(
          () => AppConfig.parse(value),
          throwsA(isA<AppConfigException>()),
        );
      });
    }

    test('problems never echo configured values', () {
      try {
        AppConfig.parse(const {
          'APP_ENV': 'dev',
          'API_BASE_URL': 'http://user:secret@localhost:8080',
        });
        fail('expected AppConfigException');
      } on AppConfigException catch (e) {
        expect(e.toString(), isNot(contains('secret')));
      }
    });
  });
}
