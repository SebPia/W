// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pmstack_flutter/app.dart';
import 'package:pmstack_flutter/features/core/providers/service_api_provider.dart';
import 'package:pmstack_flutter/services/fake_service_api.dart';

void main() {
  testWidgets('App shows dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serviceApiProvider.overrideWithValue(FakeServiceApi()),
        ],
        child: const App(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('pmstack'), findsWidgets);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Stop'), findsOneWidget);
    expect(find.text('Restart'), findsOneWidget);
  });
}
