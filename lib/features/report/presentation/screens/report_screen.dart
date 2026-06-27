import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../data/repositories/report_repository.dart';
import '../../../place_details/presentation/providers/place_details_providers.dart';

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

  final List<String> _reasons = [
    'Incorrect Phone Number',
    'Incorrect Pricing',
    'Closed Permanently / Renovating',
    'Incorrect Location / Address',
    'Incorrect Timings',
    'Missing / Wrong Facilities',
    'Other Issues',
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitReport(String accommodationName) async {
    if (_selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a reason for reporting')),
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
          reportReason: _selectedReason!,
          description: _descriptionController.text.trim(),
        );

        if (mounted) {
          context.go('/report-success');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to submit report. Please try again.')),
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
                    // Header Card
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            place.name,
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

                    // Selector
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

                    // Description text box
                    Text(
                      'Details / Correction',
                      style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 5,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please provide description details about what is wrong';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        hintText: 'Describe what information is wrong. If possible, provide correct details (e.g. the correct phone number or timings).',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    // Submit Trigger
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                        text: 'Submit Report',
                        isLoading: _isLoading,
                        onPressed: () => _submitReport(place.name),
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
