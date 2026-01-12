import '../models/visitor_model.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/logger_service.dart';

class VisitorRepository {
  final String _table = 'visitors';

  Future<List<VisitorModel>> getVisitors() async {
    return SupabaseService.executeQuery<List<VisitorModel>>(
      context: 'getVisitors',
      query: () async {
        final response = await SupabaseService.client
            .from(_table)
            .select()
            .order('entry_time', ascending: false);
        
        LoggerService.info('Fetched ${(response as List).length} visitors');
        
        return (response as List)
            .map((json) {
              try {
                return VisitorModel.fromJson(json as Map<String, dynamic>);
              } catch (e, stackTrace) {
                LoggerService.error('Error parsing visitor JSON', e, stackTrace);
                LoggerService.debug('Problematic JSON: $json');
                rethrow;
              }
            })
            .toList();
      },
    );
  }

  Future<VisitorModel?> getVisitorById(String id) async {
    return SupabaseService.executeQuery<VisitorModel?>(
      context: 'getVisitorById',
      query: () async {
        final response = await SupabaseService.client
            .from(_table)
            .select()
            .eq('id', id)
            .maybeSingle();

        if (response == null) return null;
        return VisitorModel.fromJson(response);
      },
    );
  }

  Future<VisitorModel> createVisitor(VisitorModel visitor) async {
    return SupabaseService.executeQuery<VisitorModel>(
      context: 'createVisitor',
      query: () async {
        final data = visitor.toJson();
        data.remove('id'); // Allow DB to generate ID
        
        LoggerService.debug('Creating visitor with data: ${data.keys.toList()}');
        
        final response = await SupabaseService.client
            .from(_table)
            .insert(data)
            .select()
            .single();
        
        LoggerService.info('Successfully created visitor: ${response['id']}');
        return VisitorModel.fromJson(response);
      },
    );
  }

  Future<VisitorModel> updateVisitor(VisitorModel visitor) async {
    return SupabaseService.executeQuery<VisitorModel>(
      context: 'updateVisitor',
      query: () async {
        final data = visitor.toJson();
        final id = data['id'];
        data.remove('id');
        data.remove('created_at'); // Don't update created_at
        
        final response = await SupabaseService.client
            .from(_table)
            .update(data)
            .eq('id', id)
            .select()
            .single();
            
        return VisitorModel.fromJson(response);
      },
    );
  }

  Future<void> deleteVisitor(String id) async {
    await SupabaseService.executeQuery<void>(
      context: 'deleteVisitor',
      query: () async {
        await SupabaseService.client
            .from(_table)
            .delete()
            .eq('id', id);
      },
    );
  }
}
