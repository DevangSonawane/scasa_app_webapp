import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/logger_service.dart';
import '../models/amenity_model.dart';
import '../models/booking_model.dart';

class AmenityRepository {
  final String _amenitiesTable = 'amenities';
  final String _bookingsTable = 'amenity_bookings';

  // Amenities
  Future<List<AmenityModel>> getAmenities() async {
    return SupabaseService.executeQuery<List<AmenityModel>>(
      context: 'getAmenities',
      query: () async {
        final response = await SupabaseService.client
            .from(_amenitiesTable)
            .select()
            .order('name', ascending: true);
        
        return (response as List)
            .map((json) => AmenityModel.fromJson(json as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<AmenityModel?> getAmenityById(String id) async {
    return SupabaseService.executeQuery<AmenityModel?>(
      context: 'getAmenityById',
      query: () async {
        final response = await SupabaseService.client
            .from(_amenitiesTable)
            .select()
            .eq('id', id)
            .maybeSingle();

        if (response == null) return null;
        return AmenityModel.fromJson(response);
      },
    );
  }

  Future<void> createAmenity(AmenityModel amenity) async {
    await SupabaseService.executeQuery<void>(
      context: 'createAmenity',
      query: () async {
        final json = amenity.toJson();
        json.remove('id'); // Allow DB to generate ID
        await SupabaseService.client.from(_amenitiesTable).insert(json);
      },
    );
  }

  // Bookings
  Future<List<BookingModel>> getBookingsForAmenity(String amenityId) async {
    return SupabaseService.executeQuery<List<BookingModel>>(
      context: 'getBookingsForAmenity',
      query: () async {
        final response = await SupabaseService.client
            .from(_bookingsTable)
            .select()
            .eq('amenity_id', amenityId)
            .order('start_time', ascending: true);
        
        return (response as List)
            .map((json) => BookingModel.fromJson(json as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<void> createBooking(BookingModel booking) async {
    await SupabaseService.executeQuery<void>(
      context: 'createBooking',
      query: () async {
        final json = booking.toJson();
        json.remove('id');
        await SupabaseService.client.from(_bookingsTable).insert(json);
      },
    );
  }
}
