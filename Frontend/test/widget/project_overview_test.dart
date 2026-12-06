import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tme_insight/providers/auth_provider.dart';
import 'package:tme_insight/screens/project_overview_screen.dart';

void main() {
  const sizes = [Size(1440, 900), Size(1000, 800), Size(390, 844)];

  for (final size in sizes) {
    testWidgets(
      'landing page lays out without overflow at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [currentUserProvider.overrideWithValue(null)],
            child: const MaterialApp(home: ProjectOverviewScreen()),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        final page = find.byType(Scrollable).first;
        for (var i = 0; i < 16; i++) {
          await tester.drag(page, const Offset(0, -700));
          await tester.pump(const Duration(milliseconds: 400));
        }
        await tester.pump(const Duration(seconds: 3));

        expect(tester.takeException(), isNull);
        expect(find.text('TME-Insight'), findsWidgets);
      },
    );
  }
}

