import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiddo/main.dart';

void main() {
  testWidgets('Splash screen shows app name', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: KiddoLearnApp(),
      ),
    );

    // Verify that our app name is present.
    expect(find.text('KiddoLearn'), findsOneWidget);
  });
}
