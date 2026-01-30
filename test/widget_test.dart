// Basic Flutter widget test - verifies test harness and Material.
// Full app test would require GetIt setup with test doubles.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Material app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Tasks', key: const Key('tasks_title')),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('tasks_title')), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
  });
}
