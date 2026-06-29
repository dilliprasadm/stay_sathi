class AppRoutes {
  AppRoutes._();

  // Route Names
  static const String splash = 'splash';
  static const String home = 'home';
  static const String explore = 'explore';
  static const String saved = 'saved';
  static const String more = 'more';
  static const String search = 'search';
  static const String searchResults = 'searchResults';
  static const String filters = 'filters';
  static const String placeDetails = 'placeDetails';
  static const String placeReviews = 'placeReviews';
  static const String placeReport = 'placeReport';
  static const String reportSuccess = 'reportSuccess';
  
  // Admin Route Names
  static const String adminDashboard = 'adminDashboard';
  static const String adminListings = 'adminListings';
  static const String addAccommodation = 'addAccommodation';
  static const String editAccommodation = 'editAccommodation';
  static const String adminReports = 'adminReports';
  static const String adminReportDetails = 'adminReportDetails';
 
  // Route Paths
  static const String splashPath = '/splash';
  static const String homePath = '/home';
  static const String explorePath = '/explore';
  static const String savedPath = '/saved';
  static const String morePath = '/more';
  static const String searchPath = '/search';
  static const String searchResultsPath = '/search-results';
  static const String filtersPath = '/filters';
  static const String placeDetailsPath = '/place/:id';
  static const String placeReviewsPath = '/place/:id/reviews';
  static const String placeReportPath = '/place/:id/report';
  static const String reportSuccessPath = '/report-success';

  // Admin Route Paths
  static const String adminDashboardPath = '/admin';
  static const String adminListingsPath = '/admin/accommodations';
  static const String addAccommodationPath = '/admin/accommodations/add';
  static const String editAccommodationPath = '/admin/accommodations/edit/:id';
  static const String adminReportsPath = '/admin/reports';
  static const String adminReportDetailsPath = '/admin/reports/:id';
}
