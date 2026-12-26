import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitflow_workout/main.dart';

void main() {
  testWidgets('FitFlowApp renders without crashing', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FitFlowApp());
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(FitFlowApp), findsOneWidget);
  });
}
