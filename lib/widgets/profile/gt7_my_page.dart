import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/ui_messages.dart';
import '../../models/gt7_user_profile.dart';
import '../../repositories/gt7_auth_repository.dart';
import '../../repositories/profile_dashboard_repository.dart';
import '../../services/gt7_api_service.dart';
import '../gt_loading_indicator.dart';
import 'gt7_stats_panel.dart';
import 'workout_panel.dart';

/// Official game My Page: rail, account hero, ratings and a scrolling dashboard.
class Gt7MyPage extends StatefulWidget {
  const Gt7MyPage({
    super.key,
    required this.onClose,
    required this.onLogout,
    required this.recentRaces,
    this.openExternal,
  });
  final VoidCallback onClose, onLogout;
  final Widget recentRaces;
  final Future<bool> Function(Uri)? openExternal;

  @override
  State<Gt7MyPage> createState() => _Gt7MyPageState();
}

class _Gt7MyPageState extends State<Gt7MyPage> {
  String _page = 'profile';
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _navigate(BuildContext context, Gt7UserProfile profile, String page) {
    if (page == 'profile' || page == 'races') {
      if (_scroll.hasClients) _scroll.jumpTo(0);
      setState(() => _page = page);
    } else {
      _open(context, profile, page);
    }
  }

  Future<void> _open(
    BuildContext context,
    Gt7UserProfile profile,
    String page,
  ) async {
    final locale = Localizations.localeOf(context).languageCode == 'ru'
        ? 'ru'
        : 'us';
    final url = Uri.https(
      'www.gran-turismo.com',
      '/$locale/gt7/user/mymenu/${profile.userId}/$page',
    );
    var opened = false;
    try {
      opened =
          await (widget.openExternal?.call(url) ??
              launchUrl(url, mode: LaunchMode.externalApplication));
    } catch (_) {
      /* Keep the native profile usable when the browser is unavailable. */
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.myPageOpenError)));
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => Consumer2<Gt7AuthRepositoryImpl, Gt7ApiService>(
    builder: (context, auth, api, _) {
      final p = auth.profile;
      if (p == null) {
        return Center(
          child: auth.isLoading
              ? const GtLoadingIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(context.l10n.myPageUnavailable),
                    TextButton(
                      onPressed: auth.fetchProfile,
                      child: Text(context.l10n.myPageRetry),
                    ),
                    TextButton(
                      onPressed: widget.onClose,
                      child: Text(context.l10n.close),
                    ),
                  ],
                ),
        );
      }
      final entries = <(String, String, String)>[
        ('profile', context.tr('Profile'), 'person'),
        ('races', context.l10n.myPageRaceResults, 'race'),
        ('notification', context.l10n.myPageNotifications, 'bell'),
        ('activity/0/', context.l10n.myPageFeed, 'feed'),
        ('milestone', context.l10n.myPageMilestones, 'milestone'),
        ('gallery/All/', context.tr('Gallery'), 'gallery'),
        ('friends', context.l10n.myPageFriends, 'friends'),
      ];
      return LayoutBuilder(
        builder: (context, bounds) {
          final wide =
              bounds.maxWidth >= 1100 &&
              MediaQuery.textScalerOf(context).scale(1) < 1.4;
          final infoWidth = (bounds.maxWidth * .145).clamp(170.0, 280.0);
          final stats = api.stats;
          final about = ProfilePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('About me'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 16),
                Text(
                  p.aboutMe.isEmpty ? context.l10n.myPageNoAbout : p.aboutMe,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
          final figures = api.fullStats == null
              ? ProfilePanel(
                  child: Column(
                    children: [
                      Text(context.l10n.myPageUnavailable),
                      TextButton(
                        onPressed: auth.fetchProfile,
                        child: Text(context.l10n.myPageRetry),
                      ),
                    ],
                  ),
                )
              : Gt7StatsPanel(
                  stats: api.fullStats!,
                  sportRaces: api.sportRaces,
                  gameLayout: true,
                );
          final workout = const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [MarathonPanel(), SizedBox(height: 16), WorkoutPanel()],
          );
          final theme = Theme.of(context);
          return Theme(
            data: theme.copyWith(
              textTheme: theme.textTheme.apply(fontSizeFactor: wide ? .88 : 1),
            ),
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (wide)
                    SizedBox(
                      width: (bounds.maxWidth * .146).clamp(172.0, 280.0),
                      child: _Rail(
                        profile: p,
                        entries: entries,
                        activePage: _page,
                        onOpen: (page) => _navigate(context, p, page),
                        onClose: widget.onClose,
                        onLogout: widget.onLogout,
                      ),
                    ),
                  Expanded(
                    child: CustomPaint(
                      painter: _Texture(
                        Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: .018),
                      ),
                      child: SingleChildScrollView(
                        key: const ValueKey('my-page-scroll'),
                        controller: _scroll,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!wide)
                              Row(
                                children: [
                                  IconButton(
                                    key: const ValueKey('my-page-close'),
                                    tooltip: context.l10n.close,
                                    onPressed: widget.onClose,
                                    icon: const ProfileGlyph('close'),
                                  ),
                                  Expanded(
                                    child: Text(
                                      context.l10n.myPageTitle,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    key: const ValueKey('my-page-navigation'),
                                    tooltip: context.l10n.myPageTitle,
                                    icon: const Icon(Icons.menu),
                                    onSelected: (page) {
                                      _navigate(context, p, page);
                                    },
                                    itemBuilder: (_) => [
                                      for (final entry in entries)
                                        PopupMenuItem(
                                          value: entry.$1,
                                          child: Row(
                                            children: [
                                              ProfileGlyph(entry.$3),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(entry.$2),
                                                    if (entry.$1 != 'profile' &&
                                                        entry.$1 != 'races')
                                                      Text(
                                                        context
                                                            .l10n
                                                            .myPageWebsite,
                                                        style: Theme.of(
                                                          context,
                                                        ).textTheme.labelSmall,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            if (_page == 'profile') ...[
                              _Hero(
                                profile: p,
                                wide: wide,
                                infoWidth: infoWidth,
                                loading: auth.isLoading,
                                onRefresh: () async {
                                  await auth.fetchProfile();
                                  if (context.mounted) {
                                    await context
                                        .read<ProfileDashboardRepository>()
                                        .load(force: true);
                                  }
                                },
                                onOfficial: () => _open(context, p, 'profile'),
                              ),
                              const SizedBox(height: 16),
                              Padding(
                                padding: EdgeInsets.only(
                                  left: wide ? infoWidth + 16 : 0,
                                ),
                                child: Gt7RatingRow(
                                  collectionLevel: stats?.collectionLevel,
                                  experience: api.fullStats?.profile.exp,
                                  license: stats?.license,
                                  driverRating: stats?.driverRating,
                                  driverRatingRatio: stats?.driverRatingRatio,
                                  safetyRating: stats?.safetyRating,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (auth.error != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          context.l10n.myPageUnavailable,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: auth.fetchProfile,
                                        child: Text(context.l10n.myPageRetry),
                                      ),
                                    ],
                                  ),
                                ),
                              if (wide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: infoWidth,
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          top: 220,
                                        ),
                                        child: about,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(flex: 4, child: workout),
                                    const SizedBox(width: 16),
                                    Expanded(flex: 6, child: figures),
                                  ],
                                )
                              else ...[
                                about,
                                const SizedBox(height: 16),
                                workout,
                                const SizedBox(height: 16),
                                figures,
                              ],
                            ] else ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                ),
                                child: Row(
                                  children: [
                                    const ProfileGlyph('race'),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        context.l10n.myPageRaceResults,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.headlineSmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                context.l10n.myPageDgEdge,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                              const SizedBox(height: 16),
                              widget.recentRaces,
                            ],
                            if (!wide)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: widget.onLogout,
                                  child: Text(context.tr('Sign out')),
                                ),
                              ),
                            SizedBox(
                              height: MediaQuery.paddingOf(context).bottom + 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class ProfileGlyph extends StatelessWidget {
  const ProfileGlyph(this.name, {super.key, this.color, this.size = 22});
  final String name;
  final Color? color;
  final double size;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/profile_$name.svg',
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(
      color ?? Theme.of(context).colorScheme.onSurface.withValues(alpha: .65),
      BlendMode.srcIn,
    ),
  );
}

class _Rail extends StatelessWidget {
  const _Rail({
    required this.profile,
    required this.activePage,
    required this.entries,
    required this.onOpen,
    required this.onClose,
    required this.onLogout,
  });
  final String activePage;
  final Gt7UserProfile profile;
  final List<(String, String, String)> entries;
  final ValueChanged<String> onOpen;
  final VoidCallback onClose, onLogout;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surface,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 32),
            ClipOval(
              child: _Photo(url: profile.avatarUrl, width: 72, height: 72),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                children: [
                  Text(
                    profile.nickName,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.npOnlineId,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            const Divider(indent: 20, endIndent: 20),
            for (final entry in entries)
              Material(
                color: entry.$1 == activePage
                    ? theme.colorScheme.onSurface.withValues(alpha: .55)
                    : Colors.transparent,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(20),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('my-page-nav-${entry.$1}'),
                  onTap: () => onOpen(entry.$1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        ProfileGlyph(
                          entry.$3,
                          size: 18,
                          color: entry.$1 == activePage
                              ? theme.colorScheme.surface
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.$2,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: entry.$1 == activePage
                                      ? theme.colorScheme.surface
                                      : null,
                                ),
                              ),
                              if (entry.$1 != 'profile' && entry.$1 != 'races')
                                Text(
                                  context.l10n.myPageWebsite,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 9,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: .4),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const Divider(indent: 20, endIndent: 20, height: 40),
            TextButton(
              key: const ValueKey('my-page-close'),
              onPressed: onClose,
              child: Row(
                children: [
                  ProfileGlyph('close', color: theme.colorScheme.error),
                  const SizedBox(width: 12),
                  Text(context.l10n.close),
                ],
              ),
            ),
            TextButton(
              onPressed: onLogout,
              child: Text(context.tr('Sign out')),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.profile,
    required this.wide,
    required this.infoWidth,
    required this.loading,
    required this.onRefresh,
    required this.onOfficial,
  });
  final Gt7UserProfile profile;
  final bool wide, loading;
  final double infoWidth;
  final VoidCallback onRefresh, onOfficial;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = wide
        ? 190.0
        : MediaQuery.textScalerOf(context).scale(1) > 1.3
        ? 340.0
        : 280.0;
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: _Photo(
              url: profile.coverUrl,
              fit: BoxFit.cover,
              fallback: const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    theme.colorScheme.surfaceContainerLowest.withValues(
                      alpha: .62,
                    ),
                    theme.colorScheme.surfaceContainerLowest.withValues(
                      alpha: .96,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (profile.driverUrl != null)
            Positioned(
              left: wide ? infoWidth + 16 : null,
              right: wide ? null : 8,
              bottom: 0,
              child: _Photo(
                url: profile.driverUrl,
                width: wide ? 155 : 110,
                height: wide ? 190 : 180,
                fit: BoxFit.contain,
                fallback: const SizedBox.shrink(),
              ),
            ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Row(
              children: [
                const ProfileGlyph('person'),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('Profile'),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (loading)
                  const GtLoadingIndicator(size: 24)
                else
                  IconButton(
                    key: const ValueKey('my-page-refresh'),
                    tooltip: context.l10n.myPageRefresh,
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            top: wide ? 76 : 66,
            width: wide ? infoWidth - 24 : 160,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurface,
                backgroundColor: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: .8),
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              onPressed: onOfficial,
              child: Row(
                children: [
                  Expanded(child: Text(context.l10n.myPagePlayerProfile)),
                  const ProfileGlyph('external', size: 14),
                ],
              ),
            ),
          ),
          Positioned(
            left: wide ? infoWidth + 176 : 12,
            bottom: 20,
            right: wide ? 16 : 125,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  profile.nickName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(profile.npOnlineId, style: theme.textTheme.bodySmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    Text(
                      '${_flag(profile.countryCode)} ${profile.countryCode}'
                          .trim(),
                      style: theme.textTheme.labelMedium,
                    ),
                    Text(
                      '${context.read<Gt7ApiService>().stats?.followers ?? '—'} ${context.tr('Followers')}',
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _flag(String code) => RegExp(r'^[A-Z]{2}$').hasMatch(code)
    ? String.fromCharCodes(code.runes.map((rune) => rune + 127397))
    : '';

class _Photo extends StatelessWidget {
  const _Photo({
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallback,
  });
  final String? url;
  final double? width, height;
  final BoxFit fit;
  final Widget? fallback;
  @override
  Widget build(BuildContext context) {
    final missing =
        fallback ??
        ColoredBox(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .07),
          child: const Center(child: ProfileGlyph('person', size: 36)),
        );
    return SizedBox(
      width: width,
      height: height,
      child: url == null || url!.isEmpty
          ? missing
          : Image.network(url!, fit: fit, errorBuilder: (_, _, _) => missing),
    );
  }
}

class _Texture extends CustomPainter {
  const _Texture(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = .6;
    for (double x = -size.height; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), pen);
    }
  }

  @override
  bool shouldRepaint(covariant _Texture old) => old.color != color;
}
