import '../repositories/profile_dashboard_repository.dart';
import '../services/card_artwork_service.dart';
import '../services/gt_news_service.dart';
import '../repositories/gt_news_repository.dart';
import '../repositories/dealer_catalog_repository.dart';
import '../repositories/wishlist_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../blocs/profile/profile_bloc.dart';
import '../blocs/throttle_brake_graph/throttle_brake_graph_bloc.dart';
import '../repositories/gt7_auth_repository.dart';
import '../repositories/profile_repository.dart';
import '../repositories/sport_repository.dart';
import '../services/gt7_api_service.dart';
import '../services/gt7_auth_service.dart';
import '../services/telemetry_service.dart';
import '../services/console_discovery_service.dart';
import '../repositories/telemetry_connection_repository.dart';
import '../services/gt7info_service.dart';
import '../services/gtdb_service.dart';
import '../services/dg_edge_service.dart';
import '../services/gtsh_rank_service.dart';
import '../repositories/car_catalog.dart';
import '../repositories/car_repository.dart';
import '../repositories/track_catalog.dart';
import '../repositories/track_repository.dart';
import '../services/sound_service.dart';
import '../services/music_service.dart';
import '../services/apex_service.dart';
import '../services/app_settings_service.dart';
import '../services/brand_central_service.dart';
import '../repositories/brand_central_repository.dart';
import '../services/gtplus_service.dart';
import '../services/gt_auto_parts_service.dart';
import '../repositories/gt_auto_repository.dart';

/// Top-level provider scope used by the application.
///
/// Extracted from `App` so that the widget tree can be more easily
/// instantiated in tests or preview environments without dragging along the
/// entire `MaterialApp/CupertinoApp/FluentApp` configuration.
class AppScope extends StatelessWidget {
  final Widget child;

  const AppScope({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppSettingsService()..load()),
        Provider(
          create: (_) => GtNewsService(),
          dispose: (_, source) => source.dispose(),
        ),
        ChangeNotifierProxyProvider<GtNewsService, GtNewsRepository>(
          create: (context) => GtNewsRepository(
            context.read<GtNewsService>(),
            context.read<AppSettingsService>(),
          ),
          update: (context, source, repo) =>
              repo ??
              GtNewsRepository(source, context.read<AppSettingsService>()),
        ),
        // Interface sound: the stored preference, the volume and the debounce.
        // It depends on nothing, so it can be built first.
        ChangeNotifierProvider(create: (context) => SoundService()..load()),
        // Ambient music is a channel of its own: separate preference, separate
        // volume, and it stops when the app leaves the foreground.
        ChangeNotifierProvider(create: (context) => MusicService()..load()),
        ChangeNotifierProvider(create: (context) => TelemetryService()),
        Provider(
          create: (_) => ConsoleDiscoveryService(),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProxyProvider2<
          AppSettingsService,
          TelemetryService,
          TelemetryConnectionRepository
        >(
          lazy: false,
          create: (context) => TelemetryConnectionRepository(
            context.read<AppSettingsService>(),
            context.read<TelemetryService>(),
            context.read<ConsoleDiscoveryService>(),
          ),
          update: (context, settings, telemetry, instance) =>
              instance ??
              TelemetryConnectionRepository(
                settings,
                telemetry,
                context.read<ConsoleDiscoveryService>(),
              ),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              ApexService(appSettings: context.read<AppSettingsService>()),
        ),
        // Records the route from the packet positions so the HUD can draw a
        // track map. It follows the telemetry service, so it needs it first.
        ChangeNotifierProvider(
          create: (context) => TrackTraceRepository(
            Provider.of<TelemetryService>(context, listen: false),
          ),
        ),
        // The catalogue of cars the telemetry packet can refer to: loads the two
        // bundled assets once and answers id → name / photo.
        Provider<CardArtworkService>(create: (_) => const CardArtworkService()),
        ChangeNotifierProvider(create: (context) => CarCatalog()..load()),
        Provider(
          create: (_) => BrandCentralService(),
          dispose: (_, source) => source.dispose(),
        ),
        ChangeNotifierProxyProvider<
          BrandCentralService,
          BrandCentralRepository
        >(
          create: (context) => BrandCentralRepository(
            context.read<BrandCentralService>(),
            appSettings: context.read<AppSettingsService>(),
          ),
          update: (context, service, repository) =>
              repository ??
              BrandCentralRepository(
                service,
                appSettings: context.read<AppSettingsService>(),
              ),
        ),
        ChangeNotifierProxyProvider<
          BrandCentralService,
          DealerCatalogRepository
        >(
          create: (context) =>
              DealerCatalogRepository(context.read<BrandCentralService>())
                ..load(),
          update: (_, source, repository) =>
              repository ?? (DealerCatalogRepository(source)..load()),
        ),
        ChangeNotifierProvider(create: (_) => WishlistRepository()..load()),
        // Independent workshop sources, composed after the official car catalogue.
        Provider(
          create: (_) => GtPlusService(),
          dispose: (_, service) => service.dispose(),
        ),
        Provider(
          create: (_) => GtAutoPartsService(),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProxyProvider3<
          CarCatalog,
          GtPlusService,
          GtAutoPartsService,
          GtAutoRepository
        >(
          create: (context) => GtAutoRepository(
            context.read<CarCatalog>(),
            context.read<GtPlusService>(),
            context.read<GtAutoPartsService>(),
          ),
          update: (_, catalog, plus, parts, repository) =>
              repository ?? GtAutoRepository(catalog, plus, parts),
        ),
        // The course database, for naming a circuit from the lap we measured:
        // GT7 never sends a track id.
        ChangeNotifierProvider(create: (context) => TrackCatalog()..load()),
        ChangeNotifierProvider(create: (context) => GT7InfoService()),
        ChangeNotifierProvider(create: (context) => GTDBService()),
        ChangeNotifierProvider(create: (context) => DgEdgeService()),
        ChangeNotifierProvider(create: (context) => GtshRankService()),
        // GT7 PSN Auth
        ChangeNotifierProvider(create: (context) => Gt7AuthService()),
        ChangeNotifierProxyProvider<Gt7AuthService, Gt7ApiService>(
          create: (context) => Gt7ApiService(
            Provider.of<Gt7AuthService>(context, listen: false),
          ),
          update: (context, authService, apiService) {
            return apiService ?? Gt7ApiService(authService);
          },
        ),
        ChangeNotifierProxyProvider2<
          Gt7AuthService,
          Gt7ApiService,
          Gt7AuthRepositoryImpl
        >(
          create: (context) => Gt7AuthRepositoryImpl(
            Provider.of<Gt7AuthService>(context, listen: false),
            Provider.of<Gt7ApiService>(context, listen: false),
          ),
          update: (context, authService, apiService, repo) {
            return repo ?? Gt7AuthRepositoryImpl(authService, apiService);
          },
        ),
        ChangeNotifierProxyProvider2<
          Gt7AuthRepositoryImpl,
          Gt7ApiService,
          ProfileDashboardRepository
        >(
          create: (context) => ProfileDashboardRepository(
            context.read<Gt7AuthRepositoryImpl>(),
            context.read<Gt7ApiService>(),
          ),
          update: (_, auth, api, repo) =>
              repo ?? ProfileDashboardRepository(auth, api),
        ),
        // repository that merges daily races from both sources
        ChangeNotifierProxyProvider2<
          DgEdgeService,
          GtshRankService,
          SportRepository
        >(
          create: (context) => SportRepositoryImpl(
            Provider.of<DgEdgeService>(context, listen: false),
            Provider.of<GtshRankService>(context, listen: false),
          ),
          update: (context, dg, gtsh, repository) {
            return repository ?? SportRepositoryImpl(dg, gtsh);
          },
        ),
        ChangeNotifierProvider<ProfileRepositoryImpl>(
          create: (context) => ProfileRepositoryImpl(
            Provider.of<DgEdgeService>(context, listen: false),
          ),
        ),
        Provider<ProfileBloc>(
          create: (context) => ProfileBloc(
            Provider.of<ProfileRepositoryImpl>(context, listen: false),
          ),
          dispose: (context, bloc) => bloc.close(),
        ),
        Provider<ThrottleBrakeGraphBloc>(
          create: (context) => ThrottleBrakeGraphBloc(
            Provider.of<TelemetryService>(context, listen: false),
          ),
          dispose: (context, bloc) => bloc.close(),
        ),
        ChangeNotifierProxyProvider3<
          GT7InfoService,
          GTDBService,
          DealerCatalogRepository,
          CarRepository
        >(
          create: (context) => CarRepository(
            context.read<GT7InfoService>(),
            context.read<GTDBService>(),
            catalog: context.read<DealerCatalogRepository>(),
          ),
          update: (context, gt7InfoService, gtdbService, catalog, repository) =>
              repository ??
              CarRepository(gt7InfoService, gtdbService, catalog: catalog),
        ),
      ],
      child: child,
    );
  }
}
