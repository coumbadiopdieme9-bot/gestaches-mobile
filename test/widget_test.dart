import 'package:flutter_test/flutter_test.dart';
import 'package:gestaches/app.dart';

void main() {
  testWidgets('Gestaches démarre', (WidgetTester tester) async {
    await tester.pumpWidget(const GestachesApp());

    expect(find.byType(GestachesApp), findsOneWidget);
  });
}