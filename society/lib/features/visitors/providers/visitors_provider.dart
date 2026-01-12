import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/visitor_model.dart';
import '../data/repositories/visitor_repository.dart';

final visitorRepositoryProvider = Provider<VisitorRepository>((ref) {
  return VisitorRepository();
});

final visitorsProvider = FutureProvider<List<VisitorModel>>((ref) {
  final repository = ref.watch(visitorRepositoryProvider);
  return repository.getVisitors();
});

class VisitorsNotifier extends StateNotifier<AsyncValue<List<VisitorModel>>> {
  VisitorsNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadVisitors();
  }

  final VisitorRepository repository;

  Future<void> loadVisitors() async {
    state = const AsyncValue.loading();
    try {
      final visitors = await repository.getVisitors();
      state = AsyncValue.data(visitors);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createVisitor(VisitorModel visitor) async {
    try {
      await repository.createVisitor(visitor);
      await loadVisitors();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateVisitor(VisitorModel visitor) async {
    try {
      await repository.updateVisitor(visitor);
      await loadVisitors();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteVisitor(String id) async {
    try {
      await repository.deleteVisitor(id);
      await loadVisitors();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final visitorsNotifierProvider = StateNotifierProvider<VisitorsNotifier, AsyncValue<List<VisitorModel>>>((ref) {
  final repository = ref.watch(visitorRepositoryProvider);
  return VisitorsNotifier(repository);
});

final visitorByIdProvider = FutureProvider.family<VisitorModel?, String>((ref, id) async {
  final repository = ref.watch(visitorRepositoryProvider);
  return repository.getVisitorById(id);
});
