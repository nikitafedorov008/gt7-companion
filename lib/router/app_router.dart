import '../widgets/news/news_article_display.dart';
import '../widgets/news/news_archive_display.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../widgets/gt_auto/gt_auto_display.dart';
import '../widgets/apex/apex_display.dart';
import '../widgets/settings/settings_display.dart';
import '../widgets/brand_central/brand_central_display.dart';
import '../pages/home_page.dart';
import '../widgets/nested_widget.dart';
import '../widgets/car_dealer/used/used_car_display.dart';
import '../widgets/car_dealer/legendary/legendary_car_display.dart';
import '../pages/home_shell.dart';
import '../pages/profile_page.dart';
import '../pages/wishlist_page.dart';
import '../pages/empty_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen|Page')
class AppRouter extends RootStackRouter {
  @override
  RouteType get defaultRouteType => RouteType.adaptive();

  @override
  List<AutoRouteGuard> get guards => [];

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SettingsDisplayRoute.page, path: '/settings'),
    AutoRoute(
      page: NestedWidgetRoute.page,
      initial: true,
      children: [
        AutoRoute(
          page: HomeShellRoute.page,
          initial: true,
          path: 'home',
          children: [
            AutoRoute(page: HomePageRoute.page, initial: true, path: 'start'),
            AutoRoute(page: UsedCarDisplayRoute.page, path: 'used'),
            AutoRoute(page: LegendaryCarDisplayRoute.page, path: 'legendary'),
            AutoRoute(
              page: BrandCentralDisplayRoute.page,
              path: 'brand-central',
            ),
            AutoRoute(page: GTAutoDisplayRoute.page, path: 'gtauto'),
            AutoRoute(page: ApexDisplayRoute.page, path: 'apex'),
            AutoRoute(page: NewsArticleDisplayRoute.page, path: 'news'),
            AutoRoute(page: NewsArchiveDisplayRoute.page, path: 'all-news'),
          ],
        ),
        AutoRoute(page: WishlistPageRoute.page, path: 'wishlist'),
        AutoRoute(page: ProfilePageRoute.page, path: 'profile'),
        AutoRoute(page: TelemetryDetailsScreenRoute.page, path: 'telemetry'),

        AutoRoute(page: ScreenARoute.page, path: 'a'),
        AutoRoute(page: ScreenBRoute.page, path: 'b'),
      ],
    ),
  ];
}
