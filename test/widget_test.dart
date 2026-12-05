import 'package:flutter_test/flutter_test.dart';
import 'package:duc_edu_app/main.dart';

void main() {
  testWidgets('App builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const DucEduApp());
    expect(find.text('Login'), findsOneWidget);
  });
}