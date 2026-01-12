import '../models/parking_slot_model.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/logger_service.dart';

class ParkingRepository {
  final String _table = 'parking_slots';

  Future<List<ParkingSlotModel>> getParkingSlots() async {
    return SupabaseService.executeQuery<List<ParkingSlotModel>>(
      context: 'getParkingSlots',
      query: () async {
        final response = await SupabaseService.client
            .from(_table)
            .select()
            .order('slot_number', ascending: true);
        
        LoggerService.info('Fetched ${(response as List).length} parking slots');
        
        return (response as List)
            .map((json) {
              try {
                return ParkingSlotModel.fromJson(json as Map<String, dynamic>);
              } catch (e, stackTrace) {
                LoggerService.error('Error parsing parking slot JSON', e, stackTrace);
                LoggerService.debug('Problematic JSON: $json');
                rethrow;
              }
            })
            .toList();
      },
    );
  }

  Future<ParkingSlotModel?> getParkingSlotById(String id) async {
    return SupabaseService.executeQuery<ParkingSlotModel?>(
      context: 'getParkingSlotById',
      query: () async {
        final response = await SupabaseService.client
            .from(_table)
            .select()
            .eq('id', id)
            .maybeSingle();

        if (response == null) return null;
        return ParkingSlotModel.fromJson(response);
      },
    );
  }

  Future<ParkingSlotModel> createParkingSlot(ParkingSlotModel slot) async {
    return SupabaseService.executeQuery<ParkingSlotModel>(
      context: 'createParkingSlot',
      query: () async {
        final data = slot.toJson();
        data.remove('id'); // Allow DB to generate ID
        
        final response = await SupabaseService.client
            .from(_table)
            .insert(data)
            .select()
            .single();
        
        return ParkingSlotModel.fromJson(response);
      },
    );
  }

  Future<ParkingSlotModel> updateParkingSlot(ParkingSlotModel slot) async {
    return SupabaseService.executeQuery<ParkingSlotModel>(
      context: 'updateParkingSlot',
      query: () async {
        final data = slot.toJson();
        final id = data['id'];
        data.remove('id');
        
        final response = await SupabaseService.client
            .from(_table)
            .update(data)
            .eq('id', id)
            .select()
            .single();
            
        return ParkingSlotModel.fromJson(response);
      },
    );
  }

  Future<void> deleteParkingSlot(String id) async {
    await SupabaseService.executeQuery<void>(
      context: 'deleteParkingSlot',
      query: () async {
        await SupabaseService.client
            .from(_table)
            .delete()
            .eq('id', id);
      },
    );
  }
}
