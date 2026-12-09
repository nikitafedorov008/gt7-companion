import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:gt7_companion/repositories/wishlist_repository.dart';
import 'toolbar_test.dart' show pumpToolbar;

void main() {
  for (final locale in ['en', 'ru']) {
    for (final width in [320.0, 390.0, 600.0, 820.0, 1024.0, 1280.0, 1920.0]) {
      for (final scale in [1.0, 1.5]) {
        testWidgets(
          'GT header $locale fits $width / $scale with car and player',
          (tester) async {
            await pumpToolbar(tester, width, scale, locale);
            expect(tester.takeException(), isNull);
            for (final key in [
              'gt-menu-button',
              'toolbar-car',
              'toolbar-player',
              'toolbar-connection-menu',
            ]) {
              final finder = find.byKey(ValueKey(key));
              expect(finder, findsOneWidget);
              final bounds = tester.getRect(finder);
              expect(bounds.left, greaterThanOrEqualTo(0));
              expect(bounds.right, lessThanOrEqualTo(width));
            }
            expect(
              find.byTooltip(locale == 'ru' ? 'Профиль' : 'Profile'),
              findsNothing,
            );
            if (width >= 650) {
              expect(
                find.byKey(const ValueKey('toolbar-favorites')),
                findsOneWidget,
              );
              expect(
                find.byTooltip(locale == 'ru' ? 'Звук' : 'Sound'),
                findsNothing,
              );
            }
            await tester.pumpWidget(const SizedBox());
          },
          variant: TargetPlatformVariant({TargetPlatform.macOS}),
        );
      }
    }
  }
  for (final width in [390.0, 1280.0]) {
    testWidgets('sound controls live in GT menu at $width', (tester) async {
      await pumpToolbar(tester, width, 1, 'en');
      expect(find.byKey(const ValueKey('gt-menu-sound')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('gt-menu-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('gt-menu-sound')));
      await tester.pumpAndSettle();
      expect(find.text('Interface sounds'), findsOneWidget);
      expect(find.text('Ambient music'), findsOneWidget);
      expect(find.text('Music credits'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant({TargetPlatform.macOS}));
  }
  testWidgets('favorites replaces Credits and tracks saved cars', (
    tester,
  ) async {
    await pumpToolbar(tester, 1280, 1, 'en');
    final block = find.byKey(const ValueKey('toolbar-favorites'));
    final counter = find.byKey(const ValueKey('toolbar-favorites-count'));
    expect(tester.widget<Text>(counter).data, '0');
    final context = tester.element(block);
    await context.read<WishlistRepository>().toggle('car2167');
    await tester.pump();
    expect(tester.widget<Text>(counter).data, '1');
    expect(
      tester.getRect(block).right,
      lessThan(tester.getRect(find.byKey(const ValueKey('toolbar-car'))).left),
    );
    expect(
      find.byKey(const ValueKey('toolbar-car-placeholder')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant({TargetPlatform.macOS}));
}
