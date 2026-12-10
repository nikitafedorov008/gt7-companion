import 'dart:ui' show SemanticsFlag;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/l10n/ui_messages.dart';
import 'package:gt7_companion/widgets/home/section_heading.dart';

void main() {
  for (final width in [320.0, 390.0, 844.0, 1280.0, 1920.0]) {
    for (final language in ['ru', 'en']) {
      for (final scale in [1.0, 1.5]) {
        testWidgets(
          'Equal-level headings stay centred at $width / $language / $scale',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final semantics = tester.ensureSemantics();
              late List<String> titles;
            await tester.pumpWidget(
              MaterialApp(
                locale: Locale(language),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: Builder(
                  builder: (context) {
                    titles = [
                      context.l10n.homeNewsTitle,
                      context.l10n.homeCarsTitle,
                      context.l10n.uiDailyRaces,
                    ];
                    return Scaffold(
                      body: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            for (final title in titles)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: SectionHeading(title: title),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
            await tester.pumpAndSettle();
            for (final title in titles) {
              expect(
                tester.getCenter(find.text(title)).dx,
                closeTo(width / 2, .5),
              );
              expect(
                tester
                    .getSemantics(find.text(title))
                    .hasFlag(SemanticsFlag.isHeader),
                isTrue,
              );
            }
            final headings = find.byType(SectionHeading);
            for (var i = 0; i < 3; i++) {
              final rules = find.descendant(
                of: headings.at(i),
                matching: find.byType(DecoratedBox),
              );
              expect(rules, findsNWidgets(2));
              expect(
                tester.getSize(rules.first).width,
                closeTo(tester.getSize(rules.last).width, .5),
              );
            }
            semantics.dispose();
          expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
