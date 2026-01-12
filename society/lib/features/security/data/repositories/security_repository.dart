import '../../../../core/services/supabase_service.dart';
import '../models/security_guard_model.dart';
import '../models/emergency_alert_model.dart';

class SecurityRepository {
  final String _guardsTable = 'security_guards';
  final String _alertsTable = 'emergency_alerts';

  // Guards
  Future<List<SecurityGuardModel>> getGuards() async {
    return SupabaseService.executeQuery<List<SecurityGuardModel>>(
      context: 'getGuards',
      query: () async {
        final response = await SupabaseService.client
            .from(_guardsTable)
            .select()
            .order('name', ascending: true);
        
        return (response as List)
            .map((json) => SecurityGuardModel.fromJson(json as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<void> createGuard(SecurityGuardModel guard) async {
    await SupabaseService.executeQuery<void>(
      context: 'createGuard',
      query: () async {
        final json = guard.toJson();
        json.remove('id');
        await SupabaseService.client.from(_guardsTable).insert(json);
      },
    );
  }

  // Alerts
  Future<List<EmergencyAlertModel>> getActiveAlerts() async {
    return SupabaseService.executeQuery<List<EmergencyAlertModel>>(
      context: 'getActiveAlerts',
      query: () async {
        final response = await SupabaseService.client
            .from(_alertsTable)
            .select()
            .eq('status', 'active')
            .order('timestamp', ascending: false);
        
        return (response as List)
            .map((json) => EmergencyAlertModel.fromJson(json as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<void> createAlert(EmergencyAlertModel alert) async {
    await SupabaseService.executeQuery<void>(
      context: 'createAlert',
      query: () async {
        final json = alert.toJson();
        json.remove('id');
        await SupabaseService.client.from(_alertsTable).insert(json);
      },
    );
  }

  Future<void> resolveAlert(String alertId, String resolvedBy) async {
    await SupabaseService.executeQuery<void>(
      context: 'resolveAlert',
      query: () async {
        await SupabaseService.client.from(_alertsTable).update({
          'status': 'resolved',
          'resolved_by': resolvedBy,
          'resolved_at': DateTime.now().toIso8601String(),
        }).eq('id', alertId);
      },
    );
  }
}
