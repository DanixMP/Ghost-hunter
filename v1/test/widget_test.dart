import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_hunter/app/app_controller.dart';
import 'package:ghost_hunter/app/ghost_hunter_app.dart';
import 'package:ghost_hunter/logging/csv_logger.dart';
import 'package:ghost_hunter/persistence/app_preferences.dart';
import 'package:ghost_hunter/signal/fake_signal_source.dart';

void main() {
  testWidgets('shows live evidence from an injected signal source', (
    tester,
  ) async {
    final controller = AppController(
      signalSource: FakeSignalSource(
        const [-60, -60, -60, -60, -60, -60, -60, -60, -60, -60],
        interval: const Duration(milliseconds: 5),
        loop: true,
      ),
      preferences: AppPreferences.memory(),
      logger: _TestCsvLogger(),
      requestPermission: false,
    );
    await tester.pumpWidget(GhostHunterApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Ghost Hunter'), findsOneWidget);
    expect(find.text('Live evidence'), findsOneWidget);
    expect(find.text('AREA CLEAR'), findsOneWidget);
    expect(find.text('-60 dBm'), findsAtLeastNWidgets(1));
    expect(find.byIcon(Icons.wifi_tethering), findsOneWidget);

    controller.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _TestCsvLogger extends CsvLogger {
  @override
  Future<void> initialize() async {}
}
