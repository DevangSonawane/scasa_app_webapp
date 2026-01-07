import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/maintenance_request_model.dart';
import '../data/repositories/maintenance_request_repository.dart';

final maintenanceRequestRepositoryProvider = Provider<MaintenanceRequestRepository>((ref) {
  return MaintenanceRequestRepository();
});

final maintenanceRequestsProvider = FutureProvider<List<MaintenanceRequestModel>>((ref) {
  final repository = ref.watch(maintenanceRequestRepositoryProvider);
  return repository.getRequests();
});

class MaintenanceRequestsNotifier extends StateNotifier<AsyncValue<List<MaintenanceRequestModel>>> {
  MaintenanceRequestsNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadRequests();
  }

  final MaintenanceRequestRepository repository;

  Future<void> loadRequests() async {
    state = const AsyncValue.loading();
    try {
      final requests = await repository.getRequests();
      state = AsyncValue.data(requests);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createRequest(MaintenanceRequestModel request) async {
    try {
      await repository.createRequest(request);
      await loadRequests();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateRequest(MaintenanceRequestModel request) async {
    try {
      await repository.updateRequest(request);
      await loadRequests();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteRequest(String id) async {
    try {
      await repository.deleteRequest(id);
      await loadRequests();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final maintenanceRequestsNotifierProvider = StateNotifierProvider<MaintenanceRequestsNotifier, AsyncValue<List<MaintenanceRequestModel>>>((ref) {
  final repository = ref.watch(maintenanceRequestRepositoryProvider);
  return MaintenanceRequestsNotifier(repository);
});

