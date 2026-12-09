import 'package:gt7_companion/l10n/ui_messages.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'window_navigation_safe_area.dart';
import 'home/toolbar_player.dart';
import 'home/toolbar_favorites.dart';
import 'telemetry/telemetry_panel.dart';
import '../models/sfx.dart';
import '../router/app_router.dart';
import '../services/sound_service.dart';
import '../services/music_service.dart';

/// Adaptive navigation bar used across the app.
/// - Desktop / Web: renders a top navigation bar.
/// - Mobile (iOS/Android): renders a bottom navigation bar with a centered circular button.
class AdaptiveNavBar extends StatelessWidget implements PreferredSizeWidget {
  const AdaptiveNavBar({super.key, this.topBar = false});
  final bool topBar;

  /// Regular macOS toolbar height, matching macos_ui's ToolBar default.
  static double heightFor(BuildContext context) =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS
      ? 52
      : MediaQuery.textScalerOf(context).scale(1) > 1.3
      ? 88
      : 72;

  bool get _isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  void _goHome(BuildContext context) {
    // Prefer tab switching when we're inside a TabsRouter; fallback to push/pop.
    TabsRouter? tabs;
    try {
      tabs = AutoTabsRouter.of(context);
    } catch (_) {
      tabs = null;
    }
    if (tabs != null) {
      // Tab transitions are sounded centrally by SoundNavigatorObserver.
      tabs.setActiveIndex(0);
      return;
    }

    final router = context.router;
    bool foundHome = false;
    context.sfx(Sfx.back);
    router.popUntil((r) {
      if (r.settings.name == '/home') foundHome = true;
      return r.isFirst || foundHome;
    });
    if (!foundHome) router.push(const HomePageRoute());
  }

  void _openPlaceholder(BuildContext context, String title) {
    TabsRouter? tabs;
    try {
      tabs = AutoTabsRouter.of(context);
    } catch (_) {
      tabs = null;
    }

    // Map placeholder buttons to tab indexes when possible.
    if (tabs != null) {
      if (title == 'Wishlist') {
        tabs.setActiveIndex(1);
        return;
      }
      if (title == 'Profile') {
        tabs.setActiveIndex(2);
        return;
      }
      // fallback -> open home
      tabs.setActiveIndex(0);
      return;
    }

    // If no TabsRouter present, preserve previous push behavior (legacy).
    final router = context.router;
    if (title == 'Screen A') {
      router.push(const ScreenARoute());
    } else if (title == 'Screen B') {
      router.push(const ScreenBRoute());
    } else {
      router.push(const ScreenARoute());
    }
  }

  Future<void> _openGtMenu(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final theme = Theme.of(context);
    final choice = await showDialog<String>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .22),
      builder: (dialogContext) => Align(
        alignment: Alignment.topLeft,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            width: 330,
            child: Material(
              color: theme.colorScheme.surface.withValues(alpha: .95),
              elevation: 18,
              shadowColor: Colors.black.withValues(alpha: .35),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WindowNavigationSafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.tr('GT Menu'),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ),
                          IconButton(
                            key: const ValueKey('gt-menu-close'),
                            tooltip: context.tr('Close'),
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            icon: const Icon(Icons.menu, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: theme.colorScheme.onSurface.withValues(alpha: .08),
                  ),
                  ToolbarPlayer(
                    inMenu: true,
                    onProfile: () => Navigator.of(dialogContext).pop('profile'),
                  ),
                  InkWell(
                    key: const ValueKey('gt-menu-settings'),
                    onTap: () => Navigator.of(dialogContext).pop('settings'),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      leading: const Icon(Icons.settings, size: 24),
                      title: Text(
                        context.l10n.settings,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: theme.colorScheme.onSurface.withValues(alpha: .08),
                  ),
                  const _AudioMenu(),
                  InkWell(
                    key: const ValueKey('gt-menu-apex'),
                    onTap: () => Navigator.of(dialogContext).pop('apex'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.newspaper_outlined, size: 24),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Beyond the Apex',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: theme.colorScheme.onSurface.withValues(alpha: .08),
                  ),
                  InkWell(
                    key: const ValueKey('gt-menu-home'),
                    onTap: () => Navigator.of(dialogContext).pop('home'),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      leading: const Icon(Icons.location_on_outlined, size: 24),
                      title: Text(
                        context.l10n.home,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!context.mounted) return;
    if (choice == 'home') _goHome(context);
    if (choice == 'profile') _openPlaceholder(context, 'Profile');
    if (choice == 'apex') {
      final tabs = AutoTabsRouter.of(context);
      final previousTab = tabs.activeIndex;
      final home = tabs.stackRouterOfIndex(0)!;
      tabs.setActiveIndex(0);
      if (home.current.name == ApexDisplayRoute.name) return;
      await home.push(const ApexDisplayRoute());
      if (context.mounted && tabs.activeIndex == 0) {
        tabs.setActiveIndex(previousTab);
      }
    }
    if (choice == 'settings' && context.mounted) {
      context.router.root.push(const SettingsDisplayRoute());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isMobile && !topBar) {
      final tabs = AutoTabsRouter.of(context);
      return SafeArea(
        top: false,
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  tooltip: context.l10n.home,
                  onPressed: () => _goHome(context),
                  icon: const Icon(Icons.public),
                ),
                IconButton(
                  tooltip: context.tr('Wishlist'),
                  onPressed: () => tabs.setActiveIndex(1),
                  icon: const Icon(Icons.flag_outlined),
                ),
                IconButton(
                  tooltip: context.l10n.telemetryInstruments,
                  onPressed: () => tabs.setActiveIndex(3),
                  icon: const Icon(Icons.speed),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      child: DecoratedBox(
        key: const ValueKey('gt-toolbar-background'),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(
                theme.colorScheme.onSurface.withValues(alpha: .09),
                theme.colorScheme.surfaceContainerLowest,
              ),
              theme.colorScheme.surfaceContainerLowest,
            ],
          ),
          border: Border(
            bottom: BorderSide(
              color: theme.colorScheme.onSurface.withValues(alpha: .1),
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: WindowNavigationSafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide =
                    constraints.maxWidth >= 1100 &&
                    MediaQuery.textScalerOf(context).scale(1) < 1.4;
                final roomy = constraints.maxWidth >= 550;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: roomy ? 12 : 4),
                  child: Row(
                    children: [
                      InkWell(
                        key: const ValueKey('gt-menu-button'),
                        onTap: () => _openGtMenu(context),
                        customBorder: const CircleBorder(),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  theme.colorScheme.onSurface.withValues(
                                    alpha: .95,
                                  ),
                                  theme.colorScheme.onSurface.withValues(
                                    alpha: .55,
                                  ),
                                  theme.colorScheme.onSurface.withValues(
                                    alpha: .7,
                                  ),
                                ],
                                stops: const [0, .7, 1],
                              ),
                              border: Border.all(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: .3,
                                ),
                              ),
                            ),
                            child: ClipOval(
                              child: OverflowBox(
                                maxWidth: 34,
                                maxHeight: 34,
                                child: SvgPicture.asset(
                                  'assets/images/gran_turismo_logotype.svg',
                                  width: 34,
                                  height: 34,
                                  colorFilter: ColorFilter.mode(
                                    theme.colorScheme.surface,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (constraints.maxWidth >= 550)
                        VerticalDivider(
                          width: 16,
                          indent: 8,
                          endIndent: 8,
                          thickness: .5,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: .3,
                          ),
                        )
                      else
                        const SizedBox(width: 8),
                      if (constraints.maxWidth >= 550) ...[
                        SizedBox(
                          key: const ValueKey('toolbar-companion'),
                          width: 136,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Companion',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: .6,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Gran Turismo',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('toolbar-compass'),
                          tooltip: context.l10n.home,
                          onPressed: () => _goHome(context),
                          icon: SvgPicture.asset(
                            'assets/images/gt_toolbar_compass.svg',
                            width: 28,
                            height: 28,
                          ),
                        ),
                        VerticalDivider(
                          width: 16,
                          indent: 8,
                          endIndent: 8,
                          thickness: .5,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: .3,
                          ),
                        ),
                      ],
                      if (roomy) ...[
                        SizedBox(
                          width: wide ? 142 : 44,
                          child: ToolbarFavorites(
                            compact: !wide,
                            onOpen: () => _openPlaceholder(context, 'Wishlist'),
                          ),
                        ),
                        VerticalDivider(
                          width: 16,
                          indent: 8,
                          endIndent: 8,
                          thickness: .5,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: .3,
                          ),
                        ),
                      ],
                      const Expanded(child: TelemetryPanel(toolbar: true)),
                      if (roomy)
                        VerticalDivider(
                          width: 20,
                          indent: 8,
                          endIndent: 8,
                          thickness: .5,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: .3,
                          ),
                        ),
                      SizedBox(
                        width: wide ? 344 : 80,
                        child: ToolbarPlayer(
                          key: const ValueKey('toolbar-player-host'),
                          compact: !wide,
                          onProfile: () => _openPlaceholder(context, 'Profile'),
                        ),
                      ),
                      if (wide) ...[
                        VerticalDivider(
                          width: 20,
                          indent: 8,
                          endIndent: 8,
                          thickness: .5,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: .3,
                          ),
                        ),
                        const _Clock(),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
    !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS ? 52 : 72,
  );
}

class _Clock extends StatelessWidget {
  const _Clock();
  @override
  Widget build(BuildContext context) => StreamBuilder<DateTime>(
    stream: Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now()),
    initialData: DateTime.now(),
    builder: (context, snapshot) {
      final time = snapshot.data ?? DateTime.now();
      final locale = Localizations.localeOf(context).toString();
      final theme = Theme.of(context);
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateFormat.Hm(locale).format(time),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              DateFormat('d MMM', locale).format(time),
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
      );
    },
  );
}

/// One control for both audio channels, in the header where a global setting belongs.
///
/// It reads both services, so each switch shows the stored state, and the icon
/// answers the only question worth a glance: is this app about to make a sound?
class _AudioMenu extends StatelessWidget {
  const _AudioMenu();

  @override
  Widget build(BuildContext context) {
    final sound = context.watch<SoundService>();
    final music = context.watch<MusicService>();
    final anyChannelOn = sound.enabled || music.enabled;

    return PopupMenuButton<String>(
      key: const ValueKey('gt-menu-sound'),
      tooltip: context.tr('Sound'),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Icon(
          anyChannelOn ? Icons.volume_up : Icons.volume_off,
          size: 24,
        ),
        title: Text(
          context.tr('Sound'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        trailing: const Icon(Icons.chevron_right, size: 20),
      ),
      onSelected: (channel) {
        if (channel == 'credits') {
          showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(context.tr('Music credits')),
              content: SingleChildScrollView(
                child: SelectableText(context.tr(MusicService.credits)),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.tr('Close')),
                ),
              ],
            ),
          );
          return;
        }
        if (channel == 'sound') {
          final turnOn = !sound.enabled;
          sound.setEnabled(turnOn);
          if (turnOn) context.sfx(Sfx.toggle);
        } else {
          final turnOn = !music.enabled;
          music.setEnabled(turnOn);
          if (turnOn) context.sfx(Sfx.toggle);
        }
      },
      itemBuilder: (context) => [
        CheckedPopupMenuItem(
          value: 'sound',
          checked: sound.enabled,
          child: Text(context.tr('Interface sounds')),
        ),
        CheckedPopupMenuItem(
          value: 'music',
          checked: music.enabled,
          child: Text(context.tr('Ambient music')),
        ),
        PopupMenuItem(
          value: 'credits',
          child: Text(context.tr('Music credits')),
        ),
      ],
    );
  }
}
