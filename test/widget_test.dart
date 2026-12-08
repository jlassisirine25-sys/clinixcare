import 'package:flutter_test/flutter_test.dart';
import 'package:clinix_care/main.dart';

void main() {
  testWidgets('ClinixCare smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ClinixCareApp());
    expect(find.byType(ClinixCareApp), findsOneWidget);
  });
}