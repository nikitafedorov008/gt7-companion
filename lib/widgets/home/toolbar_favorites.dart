import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../l10n/ui_messages.dart';
import '../../repositories/wishlist_repository.dart';

/// Local saved-car count in the position of GT7's Credits block.
class ToolbarFavorites extends StatelessWidget {
  const ToolbarFavorites({
    super.key,
    required this.onOpen,
    this.compact = false,
  });
  final VoidCallback onOpen;
  final bool compact;

  @override
  Widget build(BuildContext context) => Consumer<WishlistRepository>(
    builder: (context, wishlist, _) {
      final theme = Theme.of(context);
      final title = context.tr('Wishlist');
      final count = wishlist.isLoaded
          ? NumberFormat.decimalPattern(
              Localizations.localeOf(context).toString(),
            ).format(wishlist.ids.length)
          : '—';
      return Tooltip(
        message: '$title · $count',
        child: InkWell(
          key: const ValueKey('toolbar-favorites'),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!compact) ...[
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: .7,
                            ),
                          ),
                        ),
                        Text(
                          count,
                          key: const ValueKey('toolbar-favorites-count'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                SvgPicture.asset(
                  'assets/images/gt_toolbar_favorites.svg',
                  width: 30,
                  height: 30,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
