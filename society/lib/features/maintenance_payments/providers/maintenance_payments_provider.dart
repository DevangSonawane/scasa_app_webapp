import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/maintenance_payment_model.dart';
import '../data/repositories/maintenance_payment_repository.dart';

final maintenancePaymentRepositoryProvider =
    Provider<MaintenancePaymentRepository>((ref) {
  return MaintenancePaymentRepository();
});

final maintenancePaymentsProvider =
    FutureProvider<List<MaintenancePaymentModel>>((ref) {
  final repository = ref.watch(maintenancePaymentRepositoryProvider);
  return repository.getMaintenancePayments();
});

final maintenancePaymentByIdProvider =
    FutureProvider.family<MaintenancePaymentModel?, String>((ref, id) {
  final repository = ref.watch(maintenancePaymentRepositoryProvider);
  return repository.getMaintenancePaymentById(id);
});

class MaintenancePaymentsNotifier
    extends StateNotifier<AsyncValue<List<MaintenancePaymentModel>>> {
  MaintenancePaymentsNotifier(this.repository)
      : super(const AsyncValue.loading()) {
    loadPayments();
  }

  final MaintenancePaymentRepository repository;

  Future<void> loadPayments() async {
    state = const AsyncValue.loading();
    try {
      final payments = await repository.getMaintenancePayments();
      state = AsyncValue.data(payments);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createPayment(MaintenancePaymentModel payment) async {
    try {
      await repository.createMaintenancePayment(payment);
      await loadPayments();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updatePayment(MaintenancePaymentModel payment) async {
    try {
      await repository.updateMaintenancePayment(payment);
      await loadPayments();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deletePayment(String id) async {
    try {
      await repository.deleteMaintenancePayment(id);
      await loadPayments();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final maintenancePaymentsNotifierProvider = StateNotifierProvider<
    MaintenancePaymentsNotifier, AsyncValue<List<MaintenancePaymentModel>>>((ref) {
  final repository = ref.watch(maintenancePaymentRepositoryProvider);
  return MaintenancePaymentsNotifier(repository);
});

