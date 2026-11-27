import 'package:fitpal/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App initialization smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FitPalApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FitPalApp), findsOneWidget);
  });
}
