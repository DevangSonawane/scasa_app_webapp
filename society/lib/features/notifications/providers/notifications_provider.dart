import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/notification_model.dart';
import '../data/repositories/notification_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository();
});

final notificationsProvider = FutureProvider<List<NotificationModel>>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return repository.getNotifications();
});

final unreadNotificationsCountProvider = FutureProvider<int>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return repository.getUnreadCount();
});

class NotificationsNotifier extends StateNotifier<AsyncValue<List<NotificationModel>>> {
  NotificationsNotifier(this.repository, this.ref) : super(const AsyncValue.loading()) {
    loadNotifications();
  }

  final NotificationRepository repository;
  final Ref ref;

  Future<void> loadNotifications() async {
    state = const AsyncValue.loading();
    try {
      final notifications = await repository.getNotifications();
      state = AsyncValue.data(notifications);
    } catch (e, stack) {
      // Check if it's a table not found error - return empty list instead of error
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('does not exist') || 
          errorStr.contains('not found') ||
          errorStr.contains('schema cache') ||
          errorStr.contains('could not find the table') ||
          errorStr.contains('public.notifications') ||
          errorStr.contains('public.notification') ||
          errorStr.contains('database error')) {
        // Return empty list instead of error state
        state = const AsyncValue.data(<NotificationModel>[]);
      } else {
        state = AsyncValue.error(e, stack);
      }
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await repository.markAsRead(id);
      await loadNotifications();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final user = ref.read(authProvider);
      await repository.markAllAsRead(user: user);
      await loadNotifications();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      await repository.deleteNotification(id);
      await loadNotifications();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final notificationsNotifierProvider = StateNotifierProvider<NotificationsNotifier, AsyncValue<List<NotificationModel>>>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return NotificationsNotifier(repository, ref);
});

