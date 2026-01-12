import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/maintenance_payment_model.dart';
import '../../../../core/services/supabase_service.dart';

class MaintenancePaymentRepository {
  final SupabaseClient _supabase = SupabaseService.client;

  Future<List<MaintenancePaymentModel>> getMaintenancePayments() async {
    try {
      final response = await _supabase
          .from('maintenance_payments')
          .select('*')
          .order('year', ascending: false)
          .order('month', ascending: false)
          .order('flat_number', ascending: true);

      final List<dynamic> data = response as List<dynamic>;
      if (data.isEmpty) {
        return [];
      }
      return data.map((json) => MaintenancePaymentModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch maintenance payments: $e');
    }
  }

  Future<MaintenancePaymentModel?> getMaintenancePaymentById(String id) async {
    try {
      final response = await _supabase
          .from('maintenance_payments')
          .select('*')
          .eq('id', id)
          .single();

      return MaintenancePaymentModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch maintenance payment: $e');
    }
  }

  Future<MaintenancePaymentModel> createMaintenancePayment(
      MaintenancePaymentModel payment) async {
    try {
      final response = await _supabase
          .from('maintenance_payments')
          .insert(payment.toJson())
          .select()
          .single();

      return MaintenancePaymentModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create maintenance payment: $e');
    }
  }

  Future<MaintenancePaymentModel> updateMaintenancePayment(
      MaintenancePaymentModel payment) async {
    try {
      final response = await _supabase
          .from('maintenance_payments')
          .update(payment.toJson())
          .eq('id', payment.id)
          .select()
          .single();

      return MaintenancePaymentModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update maintenance payment: $e');
    }
  }

  Future<void> deleteMaintenancePayment(String id) async {
    try {
      await _supabase.from('maintenance_payments').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete maintenance payment: $e');
    }
  }
}

