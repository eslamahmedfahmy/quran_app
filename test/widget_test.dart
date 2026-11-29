import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/widget/error_retry.dart';

void main() {
  testWidgets('ErrorRetry shows the message and calls onRetry', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorRetry(
            message: 'No Internet Connection',
            onRetry: () => retries++,
          ),
        ),
      ),
    );

    expect(find.text('No Internet Connection'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });
}
