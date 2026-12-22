import 'package:by3ly/core/app_services/remote_services/force_update_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final c = ForceUpdateService.compareVersions;
  test('compareVersions', () {
    expect(c('1.0.0+2', '1.0.1'), lessThan(0));
    expect(c('1.0.0+2', '1.0.0'), 0);
    expect(c('1.0.0+2', '1.0.0+3'), lessThan(0));
    expect(c('1.0.0+3', '1.0.0+3'), 0);
    expect(c('1.2.0+1', '1.10.0'), lessThan(0));
    expect(c('2.0.0+1', '1.9.9+99'), greaterThan(0));
    expect(c('1.0+5', '1.0.0'), 0);
  });

  test('update is required only when the installed version is lower', () {
    final outdated = ForceUpdateService.isOutdated;
    expect(outdated('1.1.1', '1.1.2'), isTrue);
    expect(outdated('1.2.0', '1.3.0'), isTrue);
    expect(outdated('1.1.2', '1.1.2'), isFalse);
    expect(outdated('1.1.3', '1.1.2'), isFalse);
    expect(outdated('1.1.10', '1.1.9'), isFalse);
  });
}
