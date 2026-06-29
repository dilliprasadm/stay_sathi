import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../../models/search_criteria.dart';
import 'app_routes.dart';

import '../../features/admin/presentation/screens/admin_accommodations_screen.dart';
import '../../features/admin/presentation/screens/admin_add_edit_accommodation_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_report_details_screen.dart';
import '../../features/admin/presentation/screens/admin_reports_screen.dart';
import '../../features/explore/presentation/screens/explore_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/more/presentation/screens/more_screen.dart';
import '../../features/place_details/presentation/screens/place_details_screen.dart';
import '../../features/report/presentation/screens/report_screen.dart';
import '../../features/report/presentation/screens/report_success_screen.dart';
import '../../features/reviews/presentation/screens/reviews_screen.dart';
import '../../features/saved/presentation/screens/saved_screen.dart';
import '../../features/search/presentation/screens/search_results_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/search/presentation/screens/filter_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splashPath,
    routes: [
      GoRoute(
        name: AppRoutes.splash,
        path: AppRoutes.splashPath,
        builder: (context, state) => const SplashScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return AppMainLayout(child: child);
        },
        routes: [
          GoRoute(
            name: AppRoutes.home,
            path: AppRoutes.homePath,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            name: AppRoutes.explore,
            path: AppRoutes.explorePath,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ExploreScreen(),
            ),
          ),
          GoRoute(
            name: AppRoutes.saved,
            path: AppRoutes.savedPath,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SavedScreen(),
            ),
          ),
          GoRoute(
            name: AppRoutes.more,
            path: AppRoutes.morePath,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MoreScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        name: AppRoutes.search,
        path: AppRoutes.searchPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        name: AppRoutes.filters,
        path: AppRoutes.filtersPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const FilterScreen(),
      ),
      GoRoute(
        name: AppRoutes.searchResults,
        path: AppRoutes.searchResultsPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final criteria = SearchCriteria.fromQueryParameters(state.uri.queryParameters);
          return SearchResultsScreen(criteria: criteria);
        },
      ),
      GoRoute(
        name: AppRoutes.placeDetails,
        path: AppRoutes.placeDetailsPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return PlaceDetailsScreen(id: id);
        },
      ),
      GoRoute(
        name: AppRoutes.placeReviews,
        path: AppRoutes.placeReviewsPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ReviewsScreen(id: id);
        },
      ),
      GoRoute(
        name: AppRoutes.placeReport,
        path: AppRoutes.placeReportPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ReportScreen(id: id);
        },
      ),
      GoRoute(
        name: AppRoutes.reportSuccess,
        path: AppRoutes.reportSuccessPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final accommodationId = state.uri.queryParameters['accommodationId'] ?? '';
          return ReportSuccessScreen(accommodationId: accommodationId);
        },
      ),
      // Admin Routes
      GoRoute(
        name: AppRoutes.adminDashboard,
        path: AppRoutes.adminDashboardPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        name: AppRoutes.adminListings,
        path: AppRoutes.adminListingsPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdminAccommodationsScreen(),
      ),
      GoRoute(
        name: AppRoutes.addAccommodation,
        path: AppRoutes.addAccommodationPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdminAddEditAccommodationScreen(),
      ),
      GoRoute(
        name: AppRoutes.editAccommodation,
        path: AppRoutes.editAccommodationPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'];
          return AdminAddEditAccommodationScreen(id: id);
        },
      ),
      GoRoute(
        name: AppRoutes.adminReports,
        path: AppRoutes.adminReportsPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdminReportsScreen(),
      ),
      GoRoute(
        name: AppRoutes.adminReportDetails,
        path: AppRoutes.adminReportDetailsPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return AdminReportDetailsScreen(id: id);
        },
      ),
    ],
  );
});

class AppMainLayout extends StatelessWidget {
  final Widget child;

  const AppMainLayout({
    super.key,
    required this.child,
  });

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith(AppRoutes.explorePath)) {
      return 1;
    }
    if (location.startsWith(AppRoutes.savedPath)) {
      return 2;
    }
    if (location.startsWith(AppRoutes.morePath)) {
      return 3;
    }
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.goNamed(AppRoutes.home);
        break;
      case 1:
        context.goNamed(AppRoutes.explore);
        break;
      case 2:
        context.goNamed(AppRoutes.saved);
        break;
      case 3:
        context.goNamed(AppRoutes.more);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: Container(
        margin: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: bottomPadding > 0 ? bottomPadding : 16,
        ),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.0),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                backgroundColor: Colors.white.withValues(alpha: 0.65),
                elevation: 0,
                indicatorColor: AppColors.primary.withValues(alpha: 0.15),
                labelTextStyle: WidgetStateProperty.all(
                  AppTypography.labelSm.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              child: NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) => _onItemTapped(index, context),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home, color: AppColors.primary),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.explore_outlined),
                    selectedIcon: Icon(Icons.explore, color: AppColors.primary),
                    label: 'Explore',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.bookmark_outline),
                    selectedIcon: Icon(Icons.bookmark, color: AppColors.primary),
                    label: 'Saved',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.more_horiz),
                    selectedIcon: Icon(Icons.more_horiz, color: AppColors.primary),
                    label: 'More',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
