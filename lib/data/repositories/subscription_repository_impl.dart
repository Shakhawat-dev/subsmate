import 'package:hive/hive.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../models/subscription_model.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final Box<SubscriptionModel> subscriptionBox;

  SubscriptionRepositoryImpl(this.subscriptionBox);

  @override
  Future<List<Subscription>> getAllSubscriptions() async {
    return subscriptionBox.values.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> saveSubscription(Subscription subscription) async {
    final model = SubscriptionModel.fromEntity(subscription);
    await subscriptionBox.put(model.id, model);
  }

  @override
  Future<void> deleteSubscription(String id) async {
    await subscriptionBox.delete(id);
  }

  @override
  Future<Subscription?> getSubscriptionById(String id) async {
    final model = subscriptionBox.get(id);
    return model?.toEntity();
  }
}
