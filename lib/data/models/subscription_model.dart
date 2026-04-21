import 'package:hive/hive.dart';
import '../../domain/entities/billing_cycle.dart';
import '../../domain/entities/subscription.dart';

part 'subscription_model.g.dart';

@HiveType(typeId: 0)
class SubscriptionModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String currency;

  @HiveField(4)
  String category;

  @HiveField(5)
  DateTime startDate;

  @HiveField(6)
  int billingCycleIndex;

  @HiveField(7)
  bool isInstallment;

  @HiveField(8)
  int? totalPayments;

  @HiveField(9)
  int paymentsMade;

  SubscriptionModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.category,
    required this.startDate,
    required this.billingCycleIndex,
    required this.isInstallment,
    this.totalPayments,
    this.paymentsMade = 0,
  });

  factory SubscriptionModel.fromEntity(Subscription entity) {
    return SubscriptionModel(
      id: entity.id,
      name: entity.name,
      amount: entity.amount,
      currency: entity.currency,
      category: entity.category,
      startDate: entity.startDate,
      billingCycleIndex: entity.billingCycle.index,
      isInstallment: entity.isInstallment,
      totalPayments: entity.totalPayments,
      paymentsMade: entity.paymentsMade,
    );
  }

  Subscription toEntity() {
    return Subscription(
      id: id,
      name: name,
      amount: amount,
      currency: currency,
      category: category,
      startDate: startDate,
      billingCycle: BillingCycle.values[billingCycleIndex],
      isInstallment: isInstallment,
      totalPayments: totalPayments,
      paymentsMade: paymentsMade,
    );
  }
}
