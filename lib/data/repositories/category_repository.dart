import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getCategories();
}

class MockCategoryRepository implements CategoryRepository {
  final List<Category> _categories = const [
    Category(
      id: 'dharamshalas',
      title: 'Dharamshalas',
      iconPath: 'assets/icons/dharamshala.svg',
      description: 'Traditional pilgrim guest houses, clean and budget-friendly.',
    ),
    Category(
      id: 'temple_stays',
      title: 'Temple Stays',
      iconPath: 'assets/icons/temple.svg',
      description: 'Peaceful rooms managed directly inside or adjacent to temples.',
    ),
    Category(
      id: 'ashrams',
      title: 'Ashrams',
      iconPath: 'assets/icons/ashram.svg',
      description: 'Spiritual retreats focusing on yoga, meditation, and simplicity.',
    ),
    Category(
      id: 'pgs',
      title: 'PGs',
      iconPath: 'assets/icons/pg.svg',
      description: 'Paying guest rooms for students and working professionals.',
    ),
    Category(
      id: 'hostels',
      title: 'Hostels',
      iconPath: 'assets/icons/hostel.svg',
      description: 'Social and affordable shared dormitory spaces.',
    ),
    Category(
      id: 'dormitories',
      title: 'Dormitories',
      iconPath: 'assets/icons/dormitory.svg',
      description: 'Budget-friendly shared hall beds for overnight travelers.',
    ),
    Category(
      id: 'guest_houses',
      title: 'Guest Houses',
      iconPath: 'assets/icons/guest_house.svg',
      description: 'Comfortable and private home-style accommodations.',
    ),
  ];

  @override
  Future<List<Category>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _categories;
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return MockCategoryRepository();
});
