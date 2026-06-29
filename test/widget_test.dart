import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stay_sathi/main.dart';
import 'package:stay_sathi/features/splash/presentation/providers/splash_providers.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Override splash initialization to bypass geolocator/timers block
          appInitializationProvider.overrideWith((ref) => Future.value(null)),
        ],
        child: const StaySathiApp(),
      ),
    );
    expect(find.byType(StaySathiApp), findsOneWidget);
    
    // Pump frames to process the initial splash navigation without timing out
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  });
}
