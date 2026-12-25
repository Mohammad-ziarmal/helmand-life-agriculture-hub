import 'package:flutter_test/flutter_test.dart';
import 'package:helmand_hub/main.dart';

void main() {
  test('translations exist for 3 languages', () {
    for (final k in ['appName', 'welcome', 'search', 'home']) {
      expect(tr[k]!['ps'], isNotEmpty);
      expect(tr[k]!['fa'], isNotEmpty);
      expect(tr[k]!['en'], isNotEmpty);
    }
  });
  test('8 modules defined', () {
    expect(modules.length, 8);
    expect(modules.map((m) => m.id).toSet().length, 8);
  });
}
