import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/parking_slot_model.dart';
import '../data/repositories/parking_repository.dart';

final parkingRepositoryProvider = Provider<ParkingRepository>((ref) {
  return ParkingRepository();
});

final parkingSlotsProvider = FutureProvider<List<ParkingSlotModel>>((ref) {
  final repository = ref.watch(parkingRepositoryProvider);
  return repository.getParkingSlots();
});

class ParkingNotifier extends StateNotifier<AsyncValue<List<ParkingSlotModel>>> {
  ParkingNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadParkingSlots();
  }

  final ParkingRepository repository;

  Future<void> loadParkingSlots() async {
    state = const AsyncValue.loading();
    try {
      final slots = await repository.getParkingSlots();
      state = AsyncValue.data(slots);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createParkingSlot(ParkingSlotModel slot) async {
    try {
      await repository.createParkingSlot(slot);
      await loadParkingSlots();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateParkingSlot(ParkingSlotModel slot) async {
    try {
      await repository.updateParkingSlot(slot);
      await loadParkingSlots();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteParkingSlot(String id) async {
    try {
      await repository.deleteParkingSlot(id);
      await loadParkingSlots();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> assignParkingSlot(String slotId, String residentId, String residentName, String vehicleNumber) async {
    try {
      final currentSlot = state.value?.firstWhere((s) => s.id == slotId);
      if (currentSlot == null) return;

      final updatedSlot = currentSlot.copyWith(
        status: ParkingStatus.occupied,
        residentId: residentId,
        residentName: residentName,
        vehicleNumber: vehicleNumber,
      );

      await repository.updateParkingSlot(updatedSlot);
      await loadParkingSlots();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> unassignParkingSlot(String slotId) async {
    try {
      final currentSlot = state.value?.firstWhere((s) => s.id == slotId);
      if (currentSlot == null) return;

      // Create a copy but we can't set fields to null with copyWith if the parameter type is String?
      // We need to construct a new object manually or handle nulls better in copyWith
      // Assuming copyWith handles nulls correctly if we pass them explicitly (which it does in our implementation)
      final updatedSlot = ParkingSlotModel(
        id: currentSlot.id,
        slotNumber: currentSlot.slotNumber,
        floor: currentSlot.floor,
        type: currentSlot.type,
        status: ParkingStatus.available,
        residentId: null,
        residentName: null,
        vehicleNumber: null,
      );

      await repository.updateParkingSlot(updatedSlot);
      await loadParkingSlots();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final parkingNotifierProvider = StateNotifierProvider<ParkingNotifier, AsyncValue<List<ParkingSlotModel>>>((ref) {
  final repository = ref.watch(parkingRepositoryProvider);
  return ParkingNotifier(repository);
});

final parkingSlotByIdProvider = FutureProvider.family<ParkingSlotModel?, String>((ref, id) async {
  final repository = ref.watch(parkingRepositoryProvider);
  return repository.getParkingSlotById(id);
});
