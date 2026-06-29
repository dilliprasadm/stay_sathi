import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/accommodation.dart';
import '../../models/facility.dart';

abstract class AccommodationRepository {
  Future<List<Accommodation>> getAccommodations();
  Future<List<Accommodation>> searchAccommodations({
    String? query,
    String? categoryId,
    double? maxPrice,
    bool? onlyVerified,
  });
  Future<Accommodation?> getAccommodationById(String id);
  Future<Accommodation> addAccommodation(Accommodation accommodation);
  Future<Accommodation> updateAccommodation(Accommodation accommodation);
  Future<void> deleteAccommodation(String id);
  Future<List<Accommodation>> getSavedAccommodations();
  Future<void> toggleSaveAccommodation(String id);
  Future<bool> isAccommodationSaved(String id);
}

class MockAccommodationRepository implements AccommodationRepository {
  final List<Facility> _standardFacilities = const [
    Facility(id: 'wifi', name: 'Free Wi-Fi', iconName: 'wifi'),
    Facility(id: 'parking', name: 'Parking', iconName: 'local_parking'),
    Facility(id: 'meals', name: 'Free Meals', iconName: 'restaurant'),
    Facility(id: 'hot_water', name: 'Hot Water', iconName: 'hot_tub'),
    Facility(id: 'ac', name: 'AC Rooms', iconName: 'ac_unit'),
    Facility(id: 'power', name: 'Power Backup', iconName: 'power'),
  ];

  late final List<Accommodation> _accommodations;
  final Set<String> _savedIds = {'1', '3'}; // Pre-populate some favorites

  MockAccommodationRepository() {
    _accommodations = [
      Accommodation(
        id: '1',
        title: 'Sri Venkateswara Dharamshala',
        categoryId: 'dharamshalas',
        description: 'A spacious and highly popular pilgrim shelter located just a 5-minute walk from the main temple complex. It offers basic, clean rooms with single/double bed configurations, round-the-clock water supply, and common locker spaces for security.',
        images: [
          'https://images.unsplash.com/photo-1590073844006-33379778ae09?auto=format&fit=crop&q=80&w=600',
          'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&q=80&w=600',
        ],
        address: 'G-Car Street, near Main Temple Entrance',
        city: 'Tirupati',
        state: 'Andhra Pradesh',
        latitude: 13.6288,
        longitude: 79.4192,
        contactPhone: '+91 98765 43210',
        contactName: 'Sri Venkateswara Trust',
        price: 150.0,
        isFree: false,
        openingTime: '6:00 AM',
        closingTime: '11:00 PM',
        facilities: [
          _standardFacilities[1], // parking
          _standardFacilities[3], // hot water
          _standardFacilities[5], // power
        ],
        verified: true,
        rating: 4.6,
        reviewCount: 142,
        featured: true,
        lastUpdated: DateTime.now(),
        rules: [
          'Alcohol, smoking, and non-vegetarian food are strictly prohibited.',
          'Please carry official government ID cards (Aadhaar/Voter ID) for check-in.',
          'Main gate closes at 11:00 PM.',
        ],
      ),
      Accommodation(
        id: '2',
        title: 'Parmarth Niketan Ashram',
        categoryId: 'ashrams',
        description: 'Nestled on the holy banks of the River Ganges, Parmarth Niketan is the largest ashram in Rishikesh. Providing a clean, pure, and sacred atmosphere, it has over 1,000 rooms. Daily activities include morning prayers, yoga, meditation, and the world-famous Ganga Aarti.',
        images: [
          'https://images.unsplash.com/photo-1545205597-3d9d02c29597?auto=format&fit=crop&q=80&w=600',
          'https://images.unsplash.com/photo-1506126613408-eca07ce68773?auto=format&fit=crop&q=80&w=600',
        ],
        address: 'Main Ganges Canal Road, Swargashram',
        city: 'Rishikesh',
        state: 'Uttarakhand',
        latitude: 30.1182,
        longitude: 78.3142,
        contactPhone: '+91 135 244 0077',
        contactName: 'Parmarth Niketan Office',
        price: 0.0,
        isFree: true,
        openingTime: '4:00 AM',
        closingTime: '9:30 PM',
        facilities: [
          _standardFacilities[0], // wifi
          _standardFacilities[2], // meals
          _standardFacilities[3], // hot water
        ],
        verified: true,
        rating: 4.8,
        reviewCount: 389,
        featured: true,
        lastUpdated: DateTime.now(),
        rules: [
          'Participation in morning yoga and evening prayers is encouraged.',
          'Modest dress code required at all times.',
          'Strictly vegetarian food served. Outside food is not allowed.',
        ],
      ),
      Accommodation(
        id: '3',
        title: 'Sri Guru Ram Das Niwas',
        categoryId: 'dormitories',
        description: 'Managed directly by the SGPC, this massive hostel building offers free accommodation for pilgrims visiting the Golden Temple. It features clean dormitory halls with locker services, shared bathrooms, and access to the round-the-clock Langar (Free Community Kitchen).',
        images: [
          'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?auto=format&fit=crop&q=80&w=600',
        ],
        address: 'Golden Temple Complex, near Saragarhi Niwas',
        city: 'Amritsar',
        state: 'Punjab',
        latitude: 31.6200,
        longitude: 74.8765,
        contactPhone: '+91 183 255 3957',
        contactName: 'SGPC Office',
        price: 0.0,
        isFree: true,
        openingTime: '12:00 AM',
        closingTime: '11:59 PM',
        facilities: [
          _standardFacilities[2], // meals
          _standardFacilities[5], // power
        ],
        verified: true,
        rating: 4.7,
        reviewCount: 512,
        featured: true,
        lastUpdated: DateTime.now(),
        rules: [
          'Head covering is mandatory inside the complex.',
          'Tobacco, alcohol, and drug usage are strictly forbidden.',
          'Maximum stay limit is 3 consecutive days.',
        ],
      ),
      Accommodation(
        id: '4',
        title: 'Ganga Kripa Pilgrim Guest House',
        categoryId: 'guest_houses',
        description: 'A cozy, family-run guest house situated in the heart of ancient Varanasi, close to Dashashwamedh Ghat. Offers private double rooms with air conditioning, attached bathrooms, and a rooftop terrace overlooking the Ganges.',
        images: [
          'https://images.unsplash.com/photo-1605538032432-a9f0c8d9baac?auto=format&fit=crop&q=80&w=600',
        ],
        address: 'D-20/15, Dashashwamedh Road',
        city: 'Varanasi',
        state: 'Uttar Pradesh',
        latitude: 25.3075,
        longitude: 83.0102,
        contactPhone: '+91 94152 73921',
        contactName: null,
        price: 450.0,
        isFree: false,
        openingTime: '5:00 AM',
        closingTime: '11:30 PM',
        facilities: [
          _standardFacilities[0], // wifi
          _standardFacilities[3], // hot water
          _standardFacilities[4], // ac
          _standardFacilities[5], // power
        ],
        verified: false,
        rating: 4.1,
        reviewCount: 38,
        featured: false,
        lastUpdated: DateTime.now(),
        rules: [
          'Please maintain silence after 10:00 PM.',
          'Outside visitors are not permitted in guest rooms.',
        ],
      ),
      Accommodation(
        id: '5',
        title: 'Sadhana Ashram Retreat',
        categoryId: 'ashrams',
        description: 'A quiet, minimalistic ashram focused on intensive spiritual practice and self-discipline. Simple single rooms are provided with basic bedding. Meditation halls and library facilities are open to all resident seekers.',
        images: [
          'https://images.unsplash.com/photo-1506126613408-eca07ce68773?auto=format&fit=crop&q=80&w=600',
        ],
        address: 'Tapovan, Badrinath Road',
        city: 'Rishikesh',
        state: 'Uttarakhand',
        latitude: 30.1250,
        longitude: 78.3210,
        contactPhone: '+91 99971 88822',
        contactName: null,
        price: 200.0,
        isFree: false,
        openingTime: '5:00 AM',
        closingTime: '9:00 PM',
        facilities: [
          _standardFacilities[3], // hot water
        ],
        verified: false,
        rating: 4.3,
        reviewCount: 19,
        featured: false,
        lastUpdated: DateTime.now(),
        rules: [
          'Silence must be observed during meditation hours.',
          'Mobile phone usage is restricted in public areas.',
        ],
      ),
      Accommodation(
        id: '6',
        title: 'Hari Ki Pauri Dharamshala',
        categoryId: 'dharamshalas',
        description: 'A traditional and clean pilgrim dharamshala situated steps away from the sacred Hari Ki Pauri Ghat. Built to facilitate spiritual travelers, it offers basic, airy rooms, clean drinking water, and common dining spaces providing pure vegetarian meals.',
        images: [
          'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&q=80&w=600',
        ],
        address: 'Bhimoda Kund Road, near Haridwar Railway Station',
        city: 'Haridwar',
        state: 'Uttarakhand',
        latitude: 29.9560,
        longitude: 78.1700,
        contactPhone: '+91 1334 222 111',
        contactName: 'Haridwar Dharamshala Trust',
        price: 250.0,
        isFree: false,
        openingTime: '5:00 AM',
        closingTime: '10:00 PM',
        facilities: [
          _standardFacilities[1], // parking
          _standardFacilities[3], // hot water
        ],
        verified: true,
        rating: 4.5,
        reviewCount: 92,
        featured: false,
        lastUpdated: DateTime.now(),
        rules: [
          'Alcohol, smoking, and non-vegetarian food are strictly prohibited.',
          'Please register at the reception before 10:00 PM.',
        ],
      ),
    ];
  }

  @override
  Future<List<Accommodation>> getAccommodations() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_accommodations);
  }

  @override
  Future<List<Accommodation>> searchAccommodations({
    String? query,
    String? categoryId,
    double? maxPrice,
    bool? onlyVerified,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _accommodations.where((item) {
      if (query != null && query.isNotEmpty) {
        final q = query.toLowerCase();
        final matchName = item.title.toLowerCase().contains(q);
        final matchCity = item.city.toLowerCase().contains(q);
        final matchAddress = item.address.toLowerCase().contains(q);
        if (!matchName && !matchCity && !matchAddress) return false;
      }
      if (categoryId != null && categoryId.isNotEmpty) {
        if (item.categoryId != categoryId) return false;
      }
      if (maxPrice != null) {
        if (item.price > maxPrice) return false;
      }
      if (onlyVerified != null && onlyVerified) {
        if (!item.verified) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<Accommodation?> getAccommodationById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _accommodations.indexWhere((item) => item.id == id);
    return index != -1 ? _accommodations[index] : null;
  }

  @override
  Future<Accommodation> addAccommodation(Accommodation accommodation) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final newId = (_accommodations.length + 1).toString();
    final item = accommodation.copyWith(
      id: newId,
      rating: 0.0,
      reviewCount: 0,
    );
    _accommodations.insert(0, item);
    return item;
  }

  @override
  Future<Accommodation> updateAccommodation(Accommodation accommodation) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final index = _accommodations.indexWhere((item) => item.id == accommodation.id);
    if (index != -1) {
      _accommodations[index] = accommodation;
      return accommodation;
    }
    throw Exception('Accommodation not found');
  }

  @override
  Future<void> deleteAccommodation(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _accommodations.removeWhere((item) => item.id == id);
    _savedIds.remove(id);
  }

  @override
  Future<List<Accommodation>> getSavedAccommodations() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _accommodations.where((item) => _savedIds.contains(item.id)).toList();
  }

  @override
  Future<void> toggleSaveAccommodation(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (_savedIds.contains(id)) {
      _savedIds.remove(id);
    } else {
      _savedIds.add(id);
    }
  }

  @override
  Future<bool> isAccommodationSaved(String id) async {
    return _savedIds.contains(id);
  }
}

final accommodationRepositoryProvider = Provider<AccommodationRepository>((ref) {
  return MockAccommodationRepository();
});
