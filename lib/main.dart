import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme.dart';
import 'core/notification_service.dart';
import 'data/models/subscription_model.dart';
import 'data/repositories/subscription_repository_impl.dart';
import 'presentation/providers/subscription_provider.dart';
import 'presentation/screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  Hive.registerAdapter(SubscriptionModelAdapter());
  
  final box = await Hive.openBox<SubscriptionModel>('subscriptions');
  final repository = SubscriptionRepositoryImpl(box);
  
  await NotificationService().init();

  runApp(
    ProviderScope(
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(repository),
      ],
      child: const SubsMateApp(),
    ),
  );
}

class SubsMateApp extends StatelessWidget {
  const SubsMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SubsMate',
      theme: AppTheme.darkTheme,
      home: const DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
