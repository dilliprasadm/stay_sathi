import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../data/repositories/category_repository.dart';
import '../../../../data/repositories/report_repository.dart';
import '../../../../models/accommodation.dart';
import '../../../../models/report.dart';

// Statistics model
class AdminStats {
  final int totalAccommodations;
  final int verifiedListings;
  final int openReports;
  final int totalCategories;

  const AdminStats({
    required this.totalAccommodations,
    required this.verifiedListings,
    required this.openReports,
    required this.totalCategories,
  });
}

// Stats Provider
final adminStatsProvider = FutureProvider<AdminStats>((ref) async {
  final accommodationRepo = ref.watch(accommodationRepositoryProvider);
  final reportRepo = ref.watch(reportRepositoryProvider);
  final categoryRepo = ref.watch(categoryRepositoryProvider);

  final accommodations = await accommodationRepo.getAccommodations();
  final reports = await reportRepo.getReports();
  final categories = await categoryRepo.getCategories();

  final verified = accommodations.where((a) => a.isVerified).length;
  final openReports = reports.where((r) => r.status == 'PENDING').length;

  return AdminStats(
    totalAccommodations: accommodations.length,
    verifiedListings: verified,
    openReports: openReports,
    totalCategories: categories.length,
  );
});

// Recent activity item model
class ActivityItem {
  final String title;
  final String description;
  final DateTime timestamp;

  const ActivityItem({
    required this.title,
    required this.description,
    required this.timestamp,
  });
}

// Recent activities notifier
class RecentActivityNotifier extends StateNotifier<List<ActivityItem>> {
  RecentActivityNotifier()
      : super([
          ActivityItem(
            title: 'New accommodation added',
            description: '"Ganga Kripa Pilgrim Guest House" was added to Varanasi.',
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          ),
          ActivityItem(
            title: 'Report resolved',
            description: 'Report #203 for "Sadhana Ashram Retreat" was resolved.',
            timestamp: DateTime.now().subtract(const Duration(hours: 4)),
          ),
          ActivityItem(
            title: 'Report submitted',
            description: 'New incorrect information report submitted for "Sri Venkateswara Dharamshala".',
            timestamp: DateTime.now().subtract(const Duration(hours: 6)),
          ),
          ActivityItem(
            title: 'Accommodation updated',
            description: '"Sri Guru Ram Das Niwas" rules updated.',
            timestamp: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ]);

  void addActivity(String title, String description) {
    state = [
      ActivityItem(title: title, description: description, timestamp: DateTime.now()),
      ...state,
    ];
  }
}

final adminRecentActivityProvider = StateNotifierProvider<RecentActivityNotifier, List<ActivityItem>>((ref) {
  return RecentActivityNotifier();
});

// Admin reports queue provider
final adminReportsProvider = FutureProvider<List<Report>>((ref) async {
  final repository = ref.watch(reportRepositoryProvider);
  return repository.getReports();
});

// Admin listings list provider
final adminAccommodationsProvider = FutureProvider<List<Accommodation>>((ref) async {
  final repository = ref.watch(accommodationRepositoryProvider);
  return repository.getAccommodations();
});
