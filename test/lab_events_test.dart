import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quadrilibrium/app/app.dart';
import 'package:quadrilibrium/app/route_names.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> setViewport(
    WidgetTester tester,
    double width, {
    double height = 900,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('TEST 1 & 2: Add task validation and save updates Home', (
    WidgetTester tester,
  ) async {
    await setViewport(tester, 400);
    await tester.pumpWidget(
      const ProviderScope(
        child: QuadrilibriumApp(initialLocation: RouteNames.home),
      ),
    );
    await tester.pumpAndSettle();

    // Tap FAB '+' to open New Task
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('New Task'), findsOneWidget);

    // TEST 1: Submit empty title -> error shows, stays on screen
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a title'), findsOneWidget);
    expect(find.text('New Task'), findsOneWidget);

    // TEST 2: Enter valid title -> Save -> Saved SnackBar -> Home shows it
    await tester.enterText(
      find.byType(TextFormField).first,
      '  CS 442 Lab Report  ',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('CS 442 Lab Report'), findsOneWidget);
  });

  testWidgets('TEST 3 & 4: Tapping different tasks opens their own Detail', (
    WidgetTester tester,
  ) async {
    await setViewport(tester, 400);
    await tester.pumpWidget(
      const ProviderScope(
        child: QuadrilibriumApp(initialLocation: RouteNames.home),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('DSA Quiz'));
    await tester.tap(find.text('DSA Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('DSA Quiz'), findsOneWidget);
    expect(find.text('Mark as Completed'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Back').first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('ADA Project'));
    await tester.tap(find.text('ADA Project'));
    await tester.pumpAndSettle();
    expect(find.text('ADA Project'), findsOneWidget);
    expect(find.text('2 h'), findsOneWidget);
  });

  testWidgets('TEST 5 & 6: Delete task Cancel keeps it, Confirm removes it', (
    WidgetTester tester,
  ) async {
    await setViewport(tester, 400);
    await tester.pumpWidget(
      const ProviderScope(
        child: QuadrilibriumApp(initialLocation: RouteNames.home),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('DSA Quiz'));
    await tester.tap(find.text('DSA Quiz'));
    await tester.pumpAndSettle();

    // TEST 5: Delete -> Cancel
    await tester.tap(find.byTooltip('Delete task'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this item?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('DSA Quiz'), findsOneWidget);

    // TEST 6: Delete -> Confirm
    await tester.tap(find.byTooltip('Delete task'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('DSA Quiz'), findsNothing);
  });

  testWidgets('TEST 7 & 8: Complete, favourite, search, filter, and edit', (
    WidgetTester tester,
  ) async {
    await setViewport(tester, 400);
    await tester.pumpWidget(
      const ProviderScope(
        child: QuadrilibriumApp(initialLocation: RouteNames.home),
      ),
    );
    await tester.pumpAndSettle();

    // Mark first task complete
    await tester.ensureVisible(find.byTooltip('Mark complete').first);
    await tester.tap(find.byTooltip('Mark complete').first);
    await tester.pumpAndSettle();
    expect(find.text('1 of 4 completed'), findsOneWidget);

    // Search filter
    await tester.enterText(find.byType(TextField).first, 'ADA');
    await tester.pumpAndSettle();
    expect(find.text('ADA Project'), findsOneWidget);
    expect(find.text('SC Homework'), findsNothing);

    // Empty search result
    await tester.enterText(find.byType(TextField).first, 'NonExistentXYZ');
    await tester.pumpAndSettle();
    expect(find.text('No tasks match your search.'), findsOneWidget);

    // Clear search
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('ADA Project'), findsOneWidget);

    // Edit task via Detail
    await tester.ensureVisible(find.text('ADA Project'));
    await tester.tap(find.text('ADA Project'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit task'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Task'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).first,
      'ADA Graph Project',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('ADA Graph Project'), findsOneWidget);
  });

  testWidgets('Missing task ID shows Task not found gracefully', (
    WidgetTester tester,
  ) async {
    await setViewport(tester, 400);
    await tester.pumpWidget(
      ProviderScope(
        child: QuadrilibriumApp(
          initialLocation: RouteNames.taskDetailPath('does-not-exist'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Task not found'), findsOneWidget);
  });

  testWidgets('TEST 10: Responsive widths 360, 600, 1000 have no overflow', (
    WidgetTester tester,
  ) async {
    for (final width in [360.0, 600.0, 1000.0]) {
      await setViewport(tester, width);
      await tester.pumpWidget(
        const ProviderScope(
          child: QuadrilibriumApp(initialLocation: RouteNames.home),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Gold: Swipe to delete with Undo and Dark theme switch', (
    WidgetTester tester,
  ) async {
    await setViewport(tester, 400);
    await tester.pumpWidget(
      const ProviderScope(
        child: QuadrilibriumApp(initialLocation: RouteNames.home),
      ),
    );
    await tester.pumpAndSettle();

    // Swipe to delete 'DSA Quiz'
    await tester.ensureVisible(find.text('DSA Quiz'));
    await tester.drag(find.text('DSA Quiz'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('DSA Quiz'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);

    // Tap Undo
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('DSA Quiz'), findsOneWidget);

    // Switch to Settings and toggle Dark theme -> Light theme
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('dark_theme_switch')));
    await tester.tap(find.byKey(const Key('dark_theme_switch')));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);
  });
}
