import 'package:flutter_test/flutter_test.dart';
import 'package:ratpdf/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: RatPdfApp(),
      ),
    );

    // Verify splash screen renders
    expect(find.text('RatPDF'), findsOneWidget);
  });
}
