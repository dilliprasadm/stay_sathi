import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/repositories/accommodation_repository.dart';
import '../../../../models/accommodation.dart';

final savedAccommodationsProvider = FutureProvider<List<Accommodation>>((ref) async {
  final repository = ref.watch(accommodationRepositoryProvider);
  return repository.getSavedAccommodations();
});
