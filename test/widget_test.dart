import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_uas_roy_2303310425/main.dart';

void main() {
  testWidgets('Splash screen is shown before home page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const UasMobileApp());

    expect(find.text('Sport News'), findsOneWidget);
    expect(find.text('Mobile UAS - Roy 2303310425'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
