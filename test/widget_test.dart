import 'package:flutter_test/flutter_test.dart';

import 'package:atlaslantern_flutter/app/app.dart';

void main() {
  testWidgets('AtlasLantern app test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const AtlasLanternApp(),
    );

    expect(find.text('AtlasLantern'), findsOneWidget);
  });
}