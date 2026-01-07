import '../models/maintenance_request_model.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/logger_service.dart';

class MaintenanceRequestRepository {
  final String _table = 'maintenance_requests';

  Future<List<MaintenanceRequestModel>> getRequests() async {
    return SupabaseService.executeQuery<List<MaintenanceRequestModel>>(
      context: 'getRequests',
      query: () async {
        final response = await SupabaseService.client
            .from(_table)
            .select()
            .order('date_requested', ascending: false);
        
        return (response as List)
            .map((json) => MaintenanceRequestModel.fromJson(json as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<MaintenanceRequestModel?> getRequestById(String id) async {
    try {
      return SupabaseService.executeQuery<MaintenanceRequestModel>(
        context: 'getRequestById',
        query: () async {
          final response = await SupabaseService.client
              .from(_table)
              .select()
              .eq('id', id)
              .single();
          
          return MaintenanceRequestModel.fromJson(response);
        },
      );
    } catch (e) {
      if (e.toString().contains('PGRST116') || e.toString().contains('not found')) {
        LoggerService.warning('Maintenance request not found with id: $id');
        return null;
      }
      rethrow;
    }
  }

  Future<MaintenanceRequestModel> createRequest(MaintenanceRequestModel request) async {
    return SupabaseService.executeQuery<MaintenanceRequestModel>(
      context: 'createRequest',
      query: () async {
        final data = request.toJson();
        data.remove('id');
        data.remove('created_at');
        data.remove('updated_at');
        // date_requested will be set by database default if not provided
        if (!data.containsKey('date_requested') || data['date_requested'] == null) {
          data['date_requested'] = DateTime.now().toIso8601String();
        }
        
        final response = await SupabaseService.client
            .from(_table)
            .insert(data)
            .select()
            .single();
        
        return MaintenanceRequestModel.fromJson(response);
      },
    );
  }

  Future<MaintenanceRequestModel> updateRequest(MaintenanceRequestModel request) async {
    return SupabaseService.executeQuery<MaintenanceRequestModel>(
      context: 'updateRequest',
      query: () async {
        final data = request.toJson();
        data.remove('created_at');
        data['updated_at'] = DateTime.now().toIso8601String();
        
        final response = await SupabaseService.client
            .from(_table)
            .update(data)
            .eq('id', request.id)
            .select()
            .single();
        
        return MaintenanceRequestModel.fromJson(response);
      },
    );
  }

  Future<void> deleteRequest(String id) async {
    await SupabaseService.executeQuery<void>(
      context: 'deleteRequest',
      query: () async {
        await SupabaseService.client
            .from(_table)
            .delete()
            .eq('id', id);
      },
    );
  }
}

