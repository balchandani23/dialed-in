import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DialedApp());
    expect(find.byType(DialedApp), findsOneWidget);
  });
}