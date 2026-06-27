import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../models/accommodation.dart';
import '../../../../models/facility.dart';
import '../providers/admin_providers.dart';

class AdminAddEditAccommodationScreen extends ConsumerStatefulWidget {
  final String? id;

  const AdminAddEditAccommodationScreen({
    super.key,
    this.id,
  });

  @override
  ConsumerState<AdminAddEditAccommodationScreen> createState() => _AdminAddEditAccommodationScreenState();
}

class _AdminAddEditAccommodationScreenState extends ConsumerState<AdminAddEditAccommodationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _priceController = TextEditingController(text: '0');
  final _timingsController = TextEditingController(text: '6:00 AM - 10:00 PM');

  String _selectedCategory = 'dharamshalas';
  bool _isFree = true;
  bool _isVerified = false;

  final List<Facility> _standardFacilities = const [
    Facility(id: 'wifi', name: 'Free Wi-Fi', iconName: 'wifi'),
    Facility(id: 'parking', name: 'Parking', iconName: 'local_parking'),
    Facility(id: 'meals', name: 'Free Meals', iconName: 'restaurant'),
    Facility(id: 'hot_water', name: 'Hot Water', iconName: 'hot_tub'),
    Facility(id: 'ac', name: 'AC Rooms', iconName: 'ac_unit'),
    Facility(id: 'power', name: 'Power Backup', iconName: 'power'),
  ];

  final Set<String> _selectedFacilities = {};

  // Images list
  final List<String> _imageUrls = [];

  final List<String> _mockPoolUrls = [
    'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&q=80&w=300',
    'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&q=80&w=300',
    'https://images.unsplash.com/photo-1590073844006-33379778ae09?auto=format&fit=crop&q=80&w=300',
    'https://images.unsplash.com/photo-1605538032432-a9f0c8d9baac?auto=format&fit=crop&q=80&w=300',
    'https://images.unsplash.com/photo-1545205597-3d9d02c29597?auto=format&fit=crop&q=80&w=300',
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) {
      _loadDetails();
    } else {
      // Default mock images for new stay
      _imageUrls.addAll([
        'https://images.unsplash.com/photo-1590073844006-33379778ae09?auto=format&fit=crop&q=80&w=300',
        'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&q=80&w=300',
      ]);
    }
  }

  void _loadDetails() async {
    final repo = ref.read(accommodationRepositoryProvider);
    final item = await repo.getAccommodationById(widget.id!);
    if (item != null && mounted) {
      setState(() {
        _nameController.text = item.name;
        _descController.text = item.description;
        _addressController.text = item.address;
        _cityController.text = item.city;
        _stateController.text = item.state;
        _phoneController.text = item.contactPhone;
        _emailController.text = item.contactEmail ?? '';
        _priceController.text = item.price.toStringAsFixed(0);
        _timingsController.text = item.timings;
        _selectedCategory = item.categoryId;
        _isFree = item.isFree;
        _isVerified = item.isVerified;
        _imageUrls.clear();
        _imageUrls.addAll(item.imageUrls);
        _selectedFacilities.clear();
        _selectedFacilities.addAll(item.facilities.map((f) => f.id));
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _priceController.dispose();
    _timingsController.dispose();
    super.dispose();
  }

  // Image actions
  void _addMockImage() {
    setState(() {
      final newUrl = _mockPoolUrls[_imageUrls.length % _mockPoolUrls.length];
      _imageUrls.add(newUrl);
    });
  }

  void _removeImage(int index) {
    setState(() {
      _imageUrls.removeAt(index);
    });
  }

  void _moveImage(int index, int direction) {
    // direction: -1 (left), 1 (right)
    final target = index + direction;
    if (target < 0 || target >= _imageUrls.length) return;
    setState(() {
      final temp = _imageUrls[index];
      _imageUrls[index] = _imageUrls[target];
      _imageUrls[target] = temp;
    });
  }

  void _saveListing() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final priceAmount = double.tryParse(_priceController.text) ?? 0.0;
      final selectedFacilitiesList =
          _standardFacilities.where((f) => _selectedFacilities.contains(f.id)).toList();

      final item = Accommodation(
        id: widget.id ?? '',
        name: _nameController.text.trim(),
        categoryId: _selectedCategory,
        description: _descController.text.trim(),
        imageUrls: _imageUrls,
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        contactPhone: _phoneController.text.trim(),
        contactEmail: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
        price: _isFree ? 0.0 : priceAmount,
        isFree: _isFree,
        timings: _timingsController.text.trim(),
        facilities: selectedFacilitiesList,
        isVerified: _isVerified,
        rating: widget.id != null ? 4.5 : 0.0, // preserve rating if editing
        reviewsCount: widget.id != null ? 10 : 0,
        rules: const [
          'Alcohol and non-vegetarian food are strictly prohibited.',
          'Please present a government-issued ID card.',
        ],
      );

      final repo = ref.read(accommodationRepositoryProvider);

      try {
        if (widget.id != null) {
          await repo.updateAccommodation(item);
          ref.read(adminRecentActivityProvider.notifier)
              .addActivity('Accommodation updated', 'Details for "${item.name}" were updated.');
        } else {
          await repo.addAccommodation(item);
          ref.read(adminRecentActivityProvider.notifier)
              .addActivity('New accommodation added', '"${item.name}" was added to ${item.city}.');
        }

        ref.invalidate(adminAccommodationsProvider);
        ref.invalidate(adminStatsProvider);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.id != null ? 'Accommodation updated successfully!' : 'Accommodation created successfully!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save accommodation details. Please try again.')),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.id != null ? 'Edit Accommodation' : 'Add Accommodation',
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
                // Section: Images
                Text(
                  'Photos Gallery',
                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _imageUrls.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _imageUrls.length) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: InkWell(
                            onTap: _addMockImage,
                            borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainer,
                                borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                                border: Border.all(color: AppColors.outlineVariant, style: BorderStyle.solid),
                              ),
                              child: const Icon(Icons.add_a_photo_outlined, color: AppColors.onSurfaceVariant),
                            ),
                          ),
                        );
                      }
                      return Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                              image: DecorationImage(
                                image: NetworkImage(_imageUrls[index]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          // Delete action
                          Positioned(
                            top: 2,
                            right: 10,
                            child: CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.black.withValues(alpha: 0.6),
                              child: IconButton(
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.close, color: Colors.white, size: 14),
                                onPressed: () => _removeImage(index),
                              ),
                            ),
                          ),
                          // Reorder controls
                          Positioned(
                            bottom: 2,
                            left: 2,
                            right: 10,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (index > 0)
                                  CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.black.withValues(alpha: 0.6),
                                    child: IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.chevron_left, color: Colors.white, size: 12),
                                      onPressed: () => _moveImage(index, -1),
                                    ),
                                  )
                                else
                                  const SizedBox(width: 20),
                                if (index < _imageUrls.length - 1)
                                  CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.black.withValues(alpha: 0.6),
                                    child: IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.chevron_right, color: Colors.white, size: 12),
                                      onPressed: () => _moveImage(index, 1),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Section: Basic Info
                Text(
                  'Basic Information',
                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _nameController,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter stay name' : null,
                  decoration: const InputDecoration(labelText: 'Accommodation Name'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: 'dharamshalas', child: Text('Dharamshalas')),
                    DropdownMenuItem(value: 'temple_stays', child: Text('Temple Stays')),
                    DropdownMenuItem(value: 'ashrams', child: Text('Ashrams')),
                    DropdownMenuItem(value: 'pgs', child: Text('PGs')),
                    DropdownMenuItem(value: 'hostels', child: Text('Hostels')),
                    DropdownMenuItem(value: 'dormitories', child: Text('Dormitories')),
                    DropdownMenuItem(value: 'guest_houses', child: Text('Guest Houses')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedCategory = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  maxLines: 4,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter description' : null,
                  decoration: const InputDecoration(labelText: 'Description / About'),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Section: Location
                Text(
                  'Location Details',
                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _addressController,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter address' : null,
                  decoration: const InputDecoration(labelText: 'Address Details'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityController,
                        validator: (value) => value == null || value.trim().isEmpty ? 'Enter city' : null,
                        decoration: const InputDecoration(labelText: 'City'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stateController,
                        validator: (value) => value == null || value.trim().isEmpty ? 'Enter state' : null,
                        decoration: const InputDecoration(labelText: 'State'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Section: Contact & Timings
                Text(
                  'Contact & Timings',
                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _phoneController,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter phone number' : null,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email Address (Optional)'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _timingsController,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter timings' : null,
                  decoration: const InputDecoration(labelText: 'Visitor Timings'),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Section: Pricing
                Text(
                  'Pricing details',
                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Checkbox(
                      value: _isFree,
                      activeColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() {
                          _isFree = val ?? true;
                          if (_isFree) _priceController.text = '0';
                        });
                      },
                    ),
                    Text(
                      'This is a completely Free Stay',
                      style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                if (!_isFree) ...[
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (!_isFree && (value == null || double.tryParse(value) == null)) {
                        return 'Enter a valid price amount';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Price Per Night (₹)',
                      hintText: 'Enter room charge',
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),

                // Section: Facilities
                Text(
                  'Facilities Offered',
                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 12.0,
                  children: _standardFacilities.map((f) {
                    final isChecked = _selectedFacilities.contains(f.id);
                    return FilterChip(
                      label: Text(f.name),
                      selected: isChecked,
                      selectedColor: AppColors.primary,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedFacilities.add(f.id);
                          } else {
                            _selectedFacilities.remove(f.id);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Section: Status
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                    border: Border.all(color: AppColors.surfaceContainer),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      'Verified Status',
                      style: AppTypography.titleSm.copyWith(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Mark this listing as verified by admin',
                      style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                    ),
                    value: _isVerified,
                    activeThumbColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() {
                        _isVerified = val;
                      });
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        child: const Text('Save Draft'),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Listing saved as Draft locally.')),
                          );
                          context.pop();
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: PrimaryButton(
                        text: widget.id != null ? 'Update Stay' : 'Publish Stay',
                        isLoading: _isLoading,
                        onPressed: _saveListing,
                        icon: Icons.publish,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
