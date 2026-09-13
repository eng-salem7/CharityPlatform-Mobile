import 'package:flutter_test/flutter_test.dart';
import 'package:charity_platform_mobile/main.dart';

void main() {
  testWidgets('App initialization test', (WidgetTester tester) async {
    await tester.pumpWidget(const CharityPlatformApp());
    expect(find.byType(CharityPlatformApp), findsOneWidget);
  });
}
