// START_MODULE_CONTRACT
// PURPOSE: Consistent GT7-inspired titles for equal-level home sections.
// SCOPE: Centred text and balanced, subdued side rules; no page navigation.
// DEPENDS: M-THEME
// LINKS: M-HOME-HEADINGS, V-M-HOME-HEADINGS
// END_MODULE_CONTRACT
// START_MODULE_MAP
// SectionHeading - Responsive, accessible home section heading.
// END_MODULE_MAP

import 'package:flutter/material.dart';

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: LayoutBuilder(
      builder: (context, bounds) {
        final theme = Theme.of(context);
        final line = theme.colorScheme.onSurface.withValues(alpha: .22);
        Widget rule(bool reverse) => SizedBox(
          height: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: reverse ? Alignment.centerRight : Alignment.centerLeft,
                end: reverse ? Alignment.centerLeft : Alignment.centerRight,
                colors: [line.withValues(alpha: 0), line],
              ),
            ),
          ),
        );
        return Row(
          children: [
            Expanded(child: rule(false)),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: bounds.maxWidth * .76),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: bounds.maxWidth < 600 ? 16 : 18,
                  fontWeight: FontWeight.w500,
                  letterSpacing: .6,
                  color: theme.colorScheme.onSurface.withValues(alpha: .88),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: rule(true)),
          ],
        );
      },
    ),
  );
}
