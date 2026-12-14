import 'package:by3ly/core/general_models/app_version_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppVersionModel.fromJson', () {
    test('parses a full payload', () {
      final model = AppVersionModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': {
          'version': '1.1.3',
          'android': '1.1.3',
          'ios': '1.1.2',
          'update_message': 'Update please',
        },
      });
      expect(model.status, isTrue);
      expect(model.data.version, '1.1.3');
      expect(model.data.ios, '1.1.2');
      expect(model.data.updateMessage, 'Update please');
    });

    test('accepts the status as a number or a string', () {
      expect(AppVersionModel.fromJson({'status': 1}).status, isTrue);
      expect(AppVersionModel.fromJson({'status': 0}).status, isFalse);
      expect(AppVersionModel.fromJson({'status': 'true'}).status, isTrue);
      expect(AppVersionModel.fromJson({'status': '1'}).status, isTrue);
      expect(AppVersionModel.fromJson({'status': null}).status, isFalse);
    });

    test('tolerates missing, empty-list and numeric fields', () {
      final empty = AppVersionModel.fromJson({'status': true, 'data': []});
      expect(empty.data.version, isEmpty);
      expect(empty.message, isEmpty);

      final numeric = AppVersionModel.fromJson({
        'status': true,
        'data': {'version': 2, 'android': null},
      });
      expect(numeric.data.version, '2');
      expect(numeric.data.android, isEmpty);
    });

    test('round-trips through toJson', () {
      final json = {
        'status': true,
        'message': 'ok',
        'data': {
          'version': '1.0.0',
          'android': '1.0.0',
          'ios': '1.0.0',
          'update_message': '',
        },
      };
      expect(AppVersionModel.fromJson(json).toJson(), json);
    });
  });
}
