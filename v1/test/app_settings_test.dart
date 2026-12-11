import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_hunter/models/app_settings.dart';

void main() {
  test('missing or unknown theme falls back to Educational', () {
    expect(
      AppSettings.fromJson(const {}).visualTheme,
      GhostHunterVisualTheme.educational,
    );
    expect(
      AppSettings.fromJson(const {'visualTheme': 'removedTheme'}).visualTheme,
      GhostHunterVisualTheme.educational,
    );
  });

  test('theme round-trips through settings JSON', () {
    const settings = AppSettings(visualTheme: GhostHunterVisualTheme.fieldTool);

    expect(
      AppSettings.fromJson(settings.toJson()).visualTheme,
      GhostHunterVisualTheme.fieldTool,
    );
  });
}
