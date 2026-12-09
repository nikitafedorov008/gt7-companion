import '../widgets/profile/gt7_my_page.dart';
import '../widgets/gt_loading_indicator.dart';
import 'package:gt7_companion/widgets/window_navigation_safe_area.dart';
import 'package:gt7_companion/l10n/ui_messages.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/profile/profile_bloc.dart';
import '../blocs/profile/profile_event.dart';
import '../blocs/profile/profile_state.dart';
import '../pages/login_page.dart';
import '../repositories/gt7_auth_repository.dart';

@RoutePage()
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? _lastLoadedPsnId;
  Gt7AuthRepositoryImpl? _auth;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final repo = context.read<Gt7AuthRepositoryImpl>();
      _auth = repo;
      repo.addListener(_profileChanged);
      repo.init().then((_) {
        if (mounted && repo.profile != null) _autoLoadDgEdgeEvents();
      });
    });
  }

  void _profileChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        if (_auth?.profile == null) _lastLoadedPsnId = null;
        _autoLoadDgEdgeEvents();
      }
    });
  }

  @override
  void dispose() {
    _auth?.removeListener(_profileChanged);
    super.dispose();
  }

  void _close() {
    AutoTabsRouter.of(context).setActiveIndex(0);
  }

  void _autoLoadDgEdgeEvents() {
    final repo = context.read<Gt7AuthRepositoryImpl>();
    final profile = repo.profile;
    if (profile == null || profile.npOnlineId.isEmpty) return;
    if (_lastLoadedPsnId == profile.npOnlineId) return;

    _lastLoadedPsnId = profile.npOnlineId;
    context.read<ProfileBloc>().add(
      ProfileEvent.loadPlayer(onlineId: profile.npOnlineId),
    );
  }

  Future<void> _login() async {
    final result = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const LoginPage()));
    if (result == true && mounted) {
      final repo = context.read<Gt7AuthRepositoryImpl>();
      if (repo.profile == null) await repo.fetchProfile();
      _autoLoadDgEdgeEvents();
      setState(() {});
    }
  }

  Future<void> _logout() async {
    final repo = context.read<Gt7AuthRepositoryImpl>();
    await repo.logout();
    _lastLoadedPsnId = null;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<Gt7AuthRepositoryImpl>();
    final theme = Theme.of(context);
    if (!repo.isAuthenticated) return _buildLoginPrompt(theme);
    return Scaffold(
      body: Gt7MyPage(
        onClose: _close,
        onLogout: _logout,
        recentRaces: _RacesSection(lastLoadedPsnId: repo.profile?.npOnlineId),
      ),
    );
  }

  Widget _buildLoginPrompt(ThemeData theme) {
    return Scaffold(
      appBar: WindowNavigationAppBar(
        child: AppBar(title: Text(context.tr('Profile'))),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_circle_outlined,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                context.tr('Sign in with PlayStation'),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                context.tr(
                  'Connect your PSN account to see your GT7 profile, stats, and race history.',
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _login,
                icon: const Icon(Icons.login),
                label: Text(context.tr('Sign in via PSN')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0070D1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Races section with DG-Edge events.
class _RacesSection extends StatelessWidget {
  const _RacesSection({required this.lastLoadedPsnId});
  final String? lastLoadedPsnId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                Icons.emoji_events,
                size: 20,
                color: theme.colorScheme.secondary,
              ),
              const SizedBox(width: 8),
              Text(
                context.tr('Recent Races'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (lastLoadedPsnId != null) ...[
                const SizedBox(width: 8),
                Text(
                  context.tr('@$lastLoadedPsnId'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              return state.when(
                initial: () => Text(
                  context.tr('Sign in to see your race history'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: GtLoadingIndicator()),
                ),
                error: (message) => Text(
                  context.tr('Error: $message'),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                loaded: (onlineId, events, pagination, csrfToken) {
                  if (events.isEmpty) {
                    return Text(
                      context.tr('No race events found'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: events.map((event) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(context.tr(event.eventType ?? 'Event')),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (event.trackName != null)
                                Text(context.tr('Track: ${event.trackName}')),
                              if (event.carName != null)
                                Text(context.tr('Car: ${event.carName}')),
                              if (event.playerResult != null)
                                Text(
                                  context.tr(
                                    'Position: ${event.playerResult!.globalPosition} / ${event.playerResult!.countryPosition}',
                                  ),
                                ),
                              if (event.playerResult?.time != null)
                                Text(
                                  context.tr(
                                    'Time: ${event.playerResult!.time}',
                                  ),
                                ),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (event.isActive)
                                Chip(label: Text(context.tr('Active'))),
                              if (event.isFuture)
                                Chip(label: Text(context.tr('Future'))),
                              if (event.isEnded)
                                Chip(label: Text(context.tr('Ended'))),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
