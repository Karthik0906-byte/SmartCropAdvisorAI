import 'package:flutter_test/flutter_test.dart';
import 'package:smart_crop_mobile/main.dart';

void main() {
  testWidgets('Smart Crop Advisor app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartCropAdvisorApp());

    expect(find.text('Smart Crop Advisor AI'), findsOneWidget);
    expect(find.text('Welcome, Farmer!'), findsOneWidget);
    expect(find.text('Explore Services'), findsOneWidget);
  });
}