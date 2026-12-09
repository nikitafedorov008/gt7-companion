import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:provider/provider.dart';
import '../../l10n/ui_messages.dart';
import '../../pages/login_page.dart';
import '../../repositories/gt7_auth_repository.dart';
import '../gt_loading_indicator.dart';
import 'toolbar_player_stats.dart';

class ToolbarPlayer extends StatefulWidget {
  const ToolbarPlayer({
    super.key,
    required this.onProfile,
    this.compact = false,
    this.inMenu = false,
  });
  final VoidCallback onProfile;
  final bool compact;
  final bool inMenu;
  @override
  State<ToolbarPlayer> createState() => _ToolbarPlayerState();
}

class _ToolbarPlayerState extends State<ToolbarPlayer>
    with WidgetsBindingObserver {
  Timer? _refreshTimer;
  bool _foreground = true;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) _refreshStats();
  }

  void _refreshStats() {
    if (!mounted || !_foreground || widget.inMenu) return;
    final repo = context.read<Gt7AuthRepositoryImpl>();
    final now = DateTime.now(), fetched = repo.statsFetchedAt;
    if (repo.isAuthenticated &&
        !repo.isLoading &&
        (fetched == null ||
            now.difference(fetched) >= const Duration(minutes: 10) ||
            fetched.year != now.year ||
            fetched.month != now.month ||
            fetched.day != now.day)) {
      unawaited(repo.fetchProfile());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    super.dispose();
  }

  bool _signingIn = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!widget.inMenu) {
      _refreshTimer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => _refreshStats(),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<Gt7AuthRepositoryImpl>().init();
      _refreshStats();
    });
  }

  Future<void> _open(Gt7AuthRepositoryImpl repo) async {
    if (repo.isAuthenticated) {
      if (repo.profile == null) {
        await repo.fetchProfile();
      } else {
        widget.onProfile();
      }
      return;
    }
    setState(() => _signingIn = true);
    try {
      final result = await Navigator.of(
        context,
        rootNavigator: true,
      ).push<bool>(MaterialPageRoute(builder: (_) => const LoginPage()));
      if (result == true && repo.profile == null) await repo.fetchProfile();
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) => Consumer<Gt7AuthRepositoryImpl>(
    builder: (context, repo, _) {
      final theme = Theme.of(context), l10n = context.l10n;
      final mac = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
      final profile = repo.isAuthenticated ? repo.profile : null;
      final loading = repo.isLoading || _signingIn;
      final title = profile == null
          ? (repo.isAuthenticated
                ? l10n.toolbarProfileRetry
                : l10n.toolbarSignIn)
          : profile.nickName.isNotEmpty
          ? profile.nickName
          : profile.npOnlineId;
      if (!widget.inMenu && repo.isAuthenticated && profile != null) {
        return InkWell(
          key: const ValueKey('toolbar-player'),
          onTap: widget.onProfile,
          child: ToolbarPlayerStats(
            level: repo.stats?.profile.driverLevel,
            experience: repo.stats?.profile.exp,
            kilometres: repo.workoutKmAt(DateTime.now()),
            compact: widget.compact,
          ),
        );
      }
      final image = profile?.avatarUrl;
      final avatar = SizedBox.square(
        dimension: widget.compact ? (mac ? 24 : 30) : 34,
        child: loading
            ? const Padding(
                padding: EdgeInsets.all(6),
                child: GtLoadingIndicator(),
              )
            : ClipOval(
                child: image == null || image.isEmpty
                    ? Icon(
                        Icons.person_outline,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: .55,
                        ),
                      )
                    : Image.network(
                        image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.person_outline),
                      ),
              ),
      );
      if (widget.inMenu) {
        return InkWell(
          key: const ValueKey('gt-menu-profile'),
          onTap: loading ? null : () => _open(repo),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                avatar,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.toolbarMyPage,
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall,
                      ),
                      if (profile != null)
                        Text(
                          profile.npOnlineId,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: .55,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
      if (widget.compact) {
        return Tooltip(
          message: title,
          child: InkWell(
            key: const ValueKey('toolbar-player'),
            onTap: loading ? null : () => _open(repo),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 3,
                vertical: mac ? 2 : 4,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  avatar,
                  if (profile == null)
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                ],
              ),
            ),
          ),
        );
      }
      return Tooltip(
        message: title,
        child: InkWell(
          key: const ValueKey('toolbar-player'),
          onTap: loading ? null : () => _open(repo),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                avatar,
                if (!widget.compact) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge,
                        ),
                        if (profile != null && profile.npOnlineId.isNotEmpty)
                          Text(
                            [
                              profile.npOnlineId,
                              profile.countryCode,
                            ].where((s) => s.isNotEmpty).join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: .5,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
