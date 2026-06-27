import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/report.dart';

abstract class ReportRepository {
  Future<List<Report>> getReports();
  Future<Report> submitReport({
    required String accommodationId,
    required String accommodationName,
    required String reportReason,
    required String description,
  });
  Future<Report> updateReportStatus(String reportId, String status);
}

class MockReportRepository implements ReportRepository {
  final List<Report> _reports = [
    Report(
      id: '201',
      accommodationId: '1',
      accommodationName: 'Sri Venkateswara Dharamshala',
      reportReason: 'Incorrect Phone Number',
      description: 'The phone number listed (+91 98765 43210) is wrong. The correct number is +91 99988 77766.',
      status: 'PENDING',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Report(
      id: '202',
      accommodationId: '4',
      accommodationName: 'Ganga Kripa Pilgrim Guest House',
      reportReason: 'Incorrect Pricing',
      description: 'The pricing has changed. It is no longer 450 INR; they are now charging 600 INR for double rooms.',
      status: 'PENDING',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Report(
      id: '203',
      accommodationId: '5',
      accommodationName: 'Sadhana Ashram Retreat',
      reportReason: 'Closed Permanently',
      description: 'I went to Tapovan yesterday and found out that this ashram is closed for renovations indefinitely.',
      status: 'RESOLVED',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  @override
  Future<List<Report>> getReports() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_reports);
  }

  @override
  Future<Report> submitReport({
    required String accommodationId,
    required String accommodationName,
    required String reportReason,
    required String description,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final report = Report(
      id: (_reports.length + 201).toString(),
      accommodationId: accommodationId,
      accommodationName: accommodationName,
      reportReason: reportReason,
      description: description,
      status: 'PENDING',
      createdAt: DateTime.now(),
    );
    _reports.insert(0, report);
    return report;
  }

  @override
  Future<Report> updateReportStatus(String reportId, String status) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index != -1) {
      final updatedReport = _reports[index].copyWith(status: status);
      _reports[index] = updatedReport;
      return updatedReport;
    }
    throw Exception('Report not found');
  }
}

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return MockReportRepository();
});
