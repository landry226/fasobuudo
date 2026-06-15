import 'package:flutter_test/flutter_test.dart';
import 'package:fasobuudo/main.dart';

void main() {
  testWidgets('FasoBuudo app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FasoBuudoApp());
    expect(find.byType(FasoBuudoApp), findsOneWidget);
  });
}
