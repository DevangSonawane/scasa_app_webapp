import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/security_guard_model.dart';
import '../data/models/emergency_alert_model.dart';
import '../data/repositories/security_repository.dart';

final securityRepositoryProvider = Provider<SecurityRepository>((ref) {
  return SecurityRepository();
});

final activeAlertsProvider = FutureProvider<List<EmergencyAlertModel>>((ref) {
  final repository = ref.watch(securityRepositoryProvider);
  return repository.getActiveAlerts();
});

class SecurityGuardsNotifier extends StateNotifier<AsyncValue<List<SecurityGuardModel>>> {
  SecurityGuardsNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadGuards();
  }

  final SecurityRepository repository;

  Future<void> loadGuards() async {
    state = const AsyncValue.loading();
    try {
      final guards = await repository.getGuards();
      state = AsyncValue.data(guards);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addGuard(SecurityGuardModel guard) async {
    try {
      await repository.createGuard(guard);
      await loadGuards();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final securityGuardsProvider = StateNotifierProvider<SecurityGuardsNotifier, AsyncValue<List<SecurityGuardModel>>>((ref) {
  final repository = ref.watch(securityRepositoryProvider);
  return SecurityGuardsNotifier(repository);
});

class EmergencyAlertsNotifier extends StateNotifier<AsyncValue<List<EmergencyAlertModel>>> {
  EmergencyAlertsNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadAlerts();
  }

  final SecurityRepository repository;

  Future<void> loadAlerts() async {
    state = const AsyncValue.loading();
    try {
      final alerts = await repository.getActiveAlerts();
      state = AsyncValue.data(alerts);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createAlert(EmergencyAlertModel alert) async {
    try {
      await repository.createAlert(alert);
      await loadAlerts();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> resolveAlert(String alertId, String resolvedBy) async {
    try {
      await repository.resolveAlert(alertId, resolvedBy);
      await loadAlerts();
    } catch (e) {
      rethrow;
    }
  }
}

final emergencyAlertsNotifierProvider = StateNotifierProvider<EmergencyAlertsNotifier, AsyncValue<List<EmergencyAlertModel>>>((ref) {
  final repository = ref.watch(securityRepositoryProvider);
  return EmergencyAlertsNotifier(repository);
});
