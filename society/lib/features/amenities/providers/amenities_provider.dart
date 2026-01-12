import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/amenity_model.dart';
import '../data/models/booking_model.dart';
import '../data/repositories/amenity_repository.dart';

final amenityRepositoryProvider = Provider<AmenityRepository>((ref) {
  return AmenityRepository();
});

final amenitiesProvider = FutureProvider<List<AmenityModel>>((ref) {
  final repository = ref.watch(amenityRepositoryProvider);
  return repository.getAmenities();
});

final bookingsForAmenityProvider = FutureProvider.family<List<BookingModel>, String>((ref, amenityId) {
  final repository = ref.watch(amenityRepositoryProvider);
  return repository.getBookingsForAmenity(amenityId);
});

class AmenitiesNotifier extends StateNotifier<AsyncValue<List<AmenityModel>>> {
  AmenitiesNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadAmenities();
  }

  final AmenityRepository repository;

  Future<void> loadAmenities() async {
    state = const AsyncValue.loading();
    try {
      final amenities = await repository.getAmenities();
      state = AsyncValue.data(amenities);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createAmenity(AmenityModel amenity) async {
    try {
      await repository.createAmenity(amenity);
      await loadAmenities();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createBooking(BookingModel booking) async {
    try {
      await repository.createBooking(booking);
      // We might want to refresh bookings provider too, but that requires invalidating it
    } catch (e) {
      rethrow;
    }
  }
}

final amenitiesNotifierProvider = StateNotifierProvider<AmenitiesNotifier, AsyncValue<List<AmenityModel>>>((ref) {
  final repository = ref.watch(amenityRepositoryProvider);
  return AmenitiesNotifier(repository);
});
