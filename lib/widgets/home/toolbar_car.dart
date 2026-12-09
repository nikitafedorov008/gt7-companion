import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:provider/provider.dart';
import '../../l10n/ui_messages.dart';
import '../../repositories/car_catalog.dart';
import '../../repositories/telemetry_connection_repository.dart';
import '../../services/telemetry_service.dart';
import '../car_dealer/card_artwork.dart';
import '../gt_loading_indicator.dart';

/// The selected car changes only with its ID or connection state, not RPM.
class ToolbarCar extends StatelessWidget {
  const ToolbarCar({
    super.key,
    required this.onOpen,
    required this.onSettings,
    required this.onAction,
    this.busy = false,
  });
  final VoidCallback onOpen, onSettings;
  final ValueChanged<String> onAction;
  final bool busy;

  @override
  Widget build(BuildContext context) => Selector<TelemetryService, int>(
    selector: (_, service) => service.telemetry?.carId ?? 0,
    builder: (context, carId, _) =>
        Consumer2<TelemetryConnectionRepository, CarCatalog>(
          builder: (context, connection, catalog, _) {
            final theme = Theme.of(context), l10n = context.l10n;
            final mac =
                !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
            final phase = connection.phase;
            final ready =
                phase == ConnectionPhase.live || phase == ConnectionPhase.demo;
            final car = ready ? catalog.byPacketId(carId) : null;
            final pending =
                phase == ConnectionPhase.searching ||
                phase == ConnectionPhase.waiting;
            final title = ready
                ? car?.name ?? '${l10n.telemetryUnknownCar} · $carId'
                : switch (phase) {
                    ConnectionPhase.searching => l10n.telemetrySearchTitle,
                    ConnectionPhase.waiting => l10n.telemetryWaitingHelp,
                    ConnectionPhase.lost => l10n.toolbarSignalLost,
                    ConnectionPhase.choose => l10n.telemetryChoose,
                    _ => l10n.toolbarConnect,
                  };
            final specs = car == null
                ? ''
                : [car.power, car.weight, car.driveTrain, car.aspiration]
                      .where((value) => value.isNotEmpty && value != '---')
                      .map(context.tr)
                      .join(' / ');
            final status = phase == ConnectionPhase.demo
                ? l10n.telemetryDemoBadge
                : ready
                ? l10n.toolbarLive
                : pending
                ? l10n.telemetryPacketShort
                : l10n.toolbarConnection;
            return LayoutBuilder(
              builder: (context, bounds) {
                final wide = bounds.maxWidth >= 470;
                final tiny = bounds.maxWidth < 220;
                return Row(
                  children: [
                    Expanded(
                      child: Tooltip(
                        message: car == null
                            ? title
                            : '${car.name}\n${l10n.toolbarBaseSpecs}\n$specs${car.performancePoints.isEmpty ? '' : '\nPP ${car.performancePoints}'}',
                        child: InkWell(
                          key: const ValueKey('toolbar-car'),
                          onTap: busy ? null : onOpen,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: mac ? 3 : 5,
                            ),
                            child: Row(
                              children: [
                                if (bounds.maxWidth >= 180) ...[
                                  SizedBox(
                                    width: wide
                                        ? 100
                                        : tiny
                                        ? 44
                                        : 64,
                                    height: mac ? 36 : 48,
                                    child: car == null
                                        ? ColorFiltered(
                                            key: const ValueKey(
                                              'toolbar-car-placeholder',
                                            ),
                                            colorFilter: ColorFilter.mode(
                                              theme.colorScheme.onSurface
                                                  .withValues(alpha: .42),
                                              BlendMode.srcIn,
                                            ),
                                            child: const CardArtwork(
                                              url:
                                                  'https://www.gran-turismo.com/common/dist/gt7/carlist/car_thumbnails/car2167.png',
                                              fit: BoxFit.contain,
                                            ),
                                          )
                                        : CardArtwork(
                                            url: catalog.thumbnailUrl(carId),
                                            fit: BoxFit.contain,
                                          ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        !wide &&
                                                !ready &&
                                                !pending &&
                                                phase != ConnectionPhase.lost &&
                                                phase != ConnectionPhase.choose
                                            ? l10n.toolbarConnectShort
                                            : title,
                                        key: const ValueKey(
                                          'toolbar-car-title',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          if (pending)
                                            const SizedBox.square(
                                              dimension: 10,
                                              child: GtLoadingIndicator(),
                                            )
                                          else
                                            Icon(
                                              Icons.circle,
                                              size: 5,
                                              color: ready
                                                  ? theme.colorScheme.primary
                                                  : theme.colorScheme.onSurface
                                                        .withValues(alpha: .35),
                                            ),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              wide && specs.isNotEmpty
                                                  ? specs
                                                  : status,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .onSurface
                                                        .withValues(alpha: .6),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (wide &&
                                    car != null &&
                                    car.performancePoints.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.onSurface,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        child: Text(
                                          'PP ${car.performancePoints}',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .surfaceContainerLowest,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      key: const ValueKey('toolbar-connection-menu'),
                      tooltip: l10n.toolbarConnection,
                      enabled: !busy,
                      onSelected: (value) {
                        if (value == 'car' && car != null) {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            builder: (context) => SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          car.name,
                                          style: theme.textTheme.titleLarge,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: l10n.close,
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                        icon: const Icon(Icons.close),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 140,
                                    child: CardArtwork(
                                      url: catalog.thumbnailUrl(carId),
                                    ),
                                  ),
                                  Text(
                                    l10n.toolbarBaseSpecs,
                                    style: theme.textTheme.labelLarge,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(specs, style: theme.textTheme.bodyLarge),
                                  if (car.performancePoints.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Text(
                                        'PP ${car.performancePoints}',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                  SizedBox(
                                    height:
                                        MediaQuery.paddingOf(context).bottom +
                                        24,
                                  ),
                                ],
                              ),
                            ),
                          );
                        } else if (value == 'settings') {
                          onSettings();
                        } else {
                          onAction(value);
                        }
                      },
                      icon: SvgPicture.asset(
                        'assets/images/gt_toolbar_chevron.svg',
                        width: 18,
                        height: 12,
                        colorFilter: ColorFilter.mode(
                          theme.colorScheme.onSurface,
                          BlendMode.srcIn,
                        ),
                      ),
                      itemBuilder: (_) => [
                        if (car != null)
                          PopupMenuItem(value: 'car', child: Text(l10n.uiCar)),
                        PopupMenuItem(
                          value: 'settings',
                          child: Text(l10n.settings),
                        ),
                        PopupMenuItem(
                          value: 'search',
                          child: Text(l10n.telemetryRetry),
                        ),
                        PopupMenuItem(
                          value: 'manual',
                          child: Text(l10n.telemetryManual),
                        ),
                        PopupMenuItem(value: 'demo', child: Text(l10n.uiDemo)),
                        if (ready || pending || phase == ConnectionPhase.lost)
                          PopupMenuItem(
                            value: 'disconnect',
                            child: Text(l10n.uiDisconnect),
                          ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
  );
}
