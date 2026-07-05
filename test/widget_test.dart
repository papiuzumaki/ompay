import 'package:flutter_test/flutter_test.dart';
import 'package:ompay/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const OmPayApp());
    expect(find.byType(OmPayApp), findsOneWidget);
  });
}
