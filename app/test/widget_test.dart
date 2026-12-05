import 'package:flutter_test/flutter_test.dart';
import 'package:app/main.dart';

void main() {
  testWidgets('App shows title', (WidgetTester tester) async {
    await tester.pumpWidget(const YarKharidApp());
    expect(find.text('یار خرید'), findsOneWidget);
  });
}