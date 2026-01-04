import 'package:synapse_core/src/utils/logger/log_level.dart';
import 'package:synapse_core/src/utils/logger/logger.dart';
import 'package:test/test.dart';

/// Logger クラスのユニットテスト（LogService 無しで動作するテスト）
void main() {
  group('Logger', () {
    group('constructor', () {
      test('creates with name and default category', () {
        const logger = Logger('TestLogger');
        expect(logger.name, equals('TestLogger'));
        expect(logger.category, equals(LogCategory.general));
      });

      test('creates with name and custom category', () {
        const logger = Logger('ParserLogger', category: LogCategory.parser);
        expect(logger.name, equals('ParserLogger'));
        expect(logger.category, equals(LogCategory.parser));
      });
    });

    group('factory constructors', () {
      test('Logger.app creates with app category', () {
        final logger = Logger.app('AppComponent');
        expect(logger.name, equals('AppComponent'));
        expect(logger.category, equals(LogCategory.app));
      });

      test('Logger.db creates with db category', () {
        final logger = Logger.db('DatabaseService');
        expect(logger.name, equals('DatabaseService'));
        expect(logger.category, equals(LogCategory.db));
      });

      test('Logger.parser creates with parser category', () {
        final logger = Logger.parser('JsonParser');
        expect(logger.name, equals('JsonParser'));
        expect(logger.category, equals(LogCategory.parser));
      });

      test('Logger.watcher creates with watcher category', () {
        final logger = Logger.watcher('FileWatcher');
        expect(logger.name, equals('FileWatcher'));
        expect(logger.category, equals(LogCategory.watcher));
      });

      test('Logger.ui creates with ui category', () {
        final logger = Logger.ui('WidgetTree');
        expect(logger.name, equals('WidgetTree'));
        expect(logger.category, equals(LogCategory.ui));
      });

      test('Logger.export creates with export category', () {
        final logger = Logger.export('Exporter');
        expect(logger.name, equals('Exporter'));
        expect(logger.category, equals(LogCategory.export));
      });
    });

    group('properties', () {
      test('name property returns correct value', () {
        const logger = Logger('MyComponentName');
        expect(logger.name, equals('MyComponentName'));
      });

      test('category property returns correct value', () {
        const logger = Logger('Test', category: LogCategory.network);
        expect(logger.category, equals(LogCategory.network));
      });

      test('handles empty name', () {
        const logger = Logger('');
        expect(logger.name, equals(''));
      });

      test('handles special characters in name', () {
        const logger = Logger('My-Logger_v2.0!@#');
        expect(logger.name, equals('My-Logger_v2.0!@#'));
      });

      test('handles unicode in name', () {
        const logger = Logger('日本語ロガー');
        expect(logger.name, equals('日本語ロガー'));
      });

      test('all categories are accessible', () {
        for (final category in LogCategory.values) {
          final logger = Logger('Test', category: category);
          expect(logger.category, equals(category));
        }
      });
    });
  });
}
