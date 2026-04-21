import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/billing_cycle.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../../core/notification_service.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  throw UnimplementedError();
});

class SubscriptionNotifier extends StateNotifier<AsyncValue<List<Subscription>>> {
  final SubscriptionRepository _repository;
  final NotificationService _notificationService = NotificationService();

  SubscriptionNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadSubscriptions();
  }

  Future<void> loadSubscriptions() async {
    state = const AsyncValue.loading();
    try {
      final subs = await _repository.getAllSubscriptions();
      // Sort by soonest renewal
      subs.sort((a, b) => a.nextRenewalDate.compareTo(b.nextRenewalDate));
      state = AsyncValue.data(subs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addSubscription(Subscription subscription) async {
    try {
      await _repository.saveSubscription(subscription);
      await _notificationService.scheduleRenewalReminder(subscription);
      await loadSubscriptions();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateSubscription(Subscription subscription) async {
    try {
      await _repository.saveSubscription(subscription);
      await _notificationService.scheduleRenewalReminder(subscription);
      await loadSubscriptions();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteSubscription(String id) async {
    try {
      await _repository.deleteSubscription(id);
      await _notificationService.cancelReminder(id);
      await loadSubscriptions();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markPaymentMade(Subscription subscription) async {
    final updated = subscription.copyWith(
      paymentsMade: subscription.paymentsMade + 1,
    );
    await updateSubscription(updated);
  }
}

final subscriptionNotifierProvider = StateNotifierProvider<SubscriptionNotifier, AsyncValue<List<Subscription>>>((ref) {
  final repo = ref.watch(subscriptionRepositoryProvider);
  return SubscriptionNotifier(repo);
});

class DashboardStats {
  final double burnRate;
  final double overdueBalance;
  final int overdueCount;
  final double totalRemainingDebt;

  DashboardStats({
    required this.burnRate,
    required this.overdueBalance,
    required this.overdueCount,
    required this.totalRemainingDebt,
  });
}

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final subsState = ref.watch(subscriptionNotifierProvider);
  
  return subsState.maybeWhen(
    data: (subs) {
      double monthlyBurnRate = 0;
      double overdueBalance = 0;
      int overdueCount = 0;

      for (var sub in subs) {
        bool isFullyPaid = sub.isInstallment && sub.totalPayments != null && sub.paymentsMade >= sub.totalPayments!;
        
        if (!isFullyPaid) {
          if (sub.billingCycle == BillingCycle.monthly) {
            monthlyBurnRate += sub.amount;
          } else if (sub.billingCycle == BillingCycle.yearly) {
            monthlyBurnRate += (sub.amount / 12);
          }
        }

        if (sub.isOverdue) {
          overdueBalance += sub.amount;
          overdueCount++;
        }
      }

      double totalRemainingDebt = subs.fold(0.0, (sum, sub) => sum + sub.remainingDebt);

      return DashboardStats(
        burnRate: monthlyBurnRate,
        overdueBalance: overdueBalance,
        overdueCount: overdueCount,
        totalRemainingDebt: totalRemainingDebt,
      );
    },
    orElse: () => DashboardStats(
      burnRate: 0.0,
      overdueBalance: 0.0,
      overdueCount: 0,
      totalRemainingDebt: 0.0,
    ),
  );
});
