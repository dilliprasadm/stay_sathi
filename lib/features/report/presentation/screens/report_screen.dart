import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../data/repositories/report_repository.dart';
import '../../../admin/presentation/providers/admin_providers.dart';
import '../../../place_details/presentation/providers/place_details_providers.dart';

/// Screen allowing users to report incorrect or outdated information for an accommodation.
class ReportScreen extends ConsumerStatefulWidget {
  final String id;

  const ReportScreen({
    super.key,
    required this.id,
  });

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _selectedReason;
  bool _isLoading = false;

  // Aligned strictly to Stitch M3 design criteria
  final List<String> _reasons = const [
    'Incorrect phone number',
    'Closed accommodation',
    'Incorrect address',
    'Incorrect pricing',
    'Duplicate listing',
    'Other',
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitReport(String accommodationName) async {
    final scaffoldContext = context;
    if (_selectedReason == null) {
      ScaffoldMessenger.of(scaffoldContext).showSnackBar(
        const SnackBar(
          content: Text('Please select a reason for reporting'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final repository = ref.read(reportRepositoryProvider);
        await repository.submitReport(
          accommodationId: widget.id,
          accommodationName: accommodationName,
          reason: _selectedReason!,
          description: _descriptionController.text.trim(),
        );

        if (scaffoldContext.mounted) {
          // Invalidate admin reports list if admin features exist
          ref.invalidate(adminReportsProvider);
          
          scaffoldContext.go('/report-success?accommodationId=${widget.id}');
        }
      } catch (e) {
        if (scaffoldContext.mounted) {
          ScaffoldMessenger.of(scaffoldContext).showSnackBar(
            const SnackBar(
              content: Text('Failed to submit report. Please try again.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final placeAsync = ref.watch(placeDetailsProvider(widget.id));

    return placeAsync.when(
      data: (place) {
        if (place == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Stay details not found')),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              'Report Incorrect Info',
              style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.marginMobile),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Originating Accommodation Header Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            place.title,
                            style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${place.city}, ${place.state}',
                            style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Reason Selector
                    Text(
                      'What is incorrect?',
                      style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedReason,
                      hint: const Text('Select a reason'),
                      items: _reasons
                          .map((r) => DropdownMenuItem(
                                value: r,
                                child: Text(r),
                              ))
                          .toList(),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onChanged: (val) {
                        setState(() {
                          _selectedReason = val;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Optional Description Text Area
                    Text(
                      'Details / Correction (Optional)',
                      style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: 'Describe what information is incorrect and provide correct details if available.',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    // Submit Button (Disabled while loading)
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                        text: 'Submit Report',
                        isLoading: _isLoading,
                        onPressed: _isLoading ? null : () => _submitReport(place.title),
                        icon: Icons.send,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      error: (e, s) => Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Failed to load stay details')),
      ),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
