import 'package:flutter_test/flutter_test.dart';
import 'package:siwarga/main.dart';

void main() {
  testWidgets('App renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SiWargaApp());
    expect(find.text('SiWarga'), findsOneWidget);
  });
}
