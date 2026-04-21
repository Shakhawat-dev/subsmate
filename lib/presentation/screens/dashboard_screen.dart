import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/subscription_provider.dart';
import '../../domain/entities/subscription.dart';
import 'add_subscription_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final subsState = ref.watch(subscriptionNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SubsMate', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      ),
      body: Column(
        children: [
          _buildStatsCards(context, stats),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Your Subscriptions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          Expanded(
            child: subsState.when(
              data: (subs) {
                if (subs.isEmpty) {
                  return const Center(
                    child: Text('No subscriptions added yet.\nTap + to get started!', 
                      textAlign: TextAlign.center, 
                      style: TextStyle(color: Colors.grey)
                    )
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: subs.length,
                  itemBuilder: (context, index) {
                    final sub = subs[index];
                    return _buildSubscriptionItem(context, ref, sub);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, st) => Center(child: Text('Error: $err', style: TextStyle(color: Theme.of(context).colorScheme.error))),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddSubscriptionScreen()));
        },
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, DashboardStats stats) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              title: 'M. Burn Rate',
              amount: stats.burnRate,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _StatCard(
              title: 'Due Balance',
              amount: stats.overdueBalance + stats.totalRemainingDebt,
              color: stats.overdueCount > 0 ? Theme.of(context).colorScheme.error : const Color(0xFF03DAC6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionItem(BuildContext context, WidgetRef ref, Subscription sub) {
    final currencyFormatter = NumberFormat.currency(symbol: sub.currency);
    final dateFormatter = DateFormat('MMM d, yyyy');
    
    final bool isOverdue = sub.isOverdue;
    final int monthsDue = sub.monthsDue;
    final bool isSevereOverdue = monthsDue >= 3;

    Color cardColor = Theme.of(context).cardTheme.color!;
    if (isSevereOverdue) {
      cardColor = Theme.of(context).colorScheme.error.withOpacity(0.15);
    } else if (isOverdue) {
      cardColor = Colors.orange.withOpacity(0.1);
    }

    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
          child: Icon(_getIconForCategory(sub.category), color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(sub.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Row(
              children: [
                if (isSevereOverdue) const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 14),
                if (isSevereOverdue) const SizedBox(width: 4),
                Text(
                  isOverdue 
                    ? 'Overdue! Next: ${dateFormatter.format(sub.nextRenewalDate)}' 
                    : 'Next: ${dateFormatter.format(sub.nextRenewalDate)}',
                  style: TextStyle(
                    color: isSevereOverdue 
                      ? Theme.of(context).colorScheme.error 
                      : isOverdue ? Colors.orange : Colors.grey,
                    fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            if (sub.isInstallment && sub.totalPayments != null) ...[
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: sub.paymentsMade / sub.totalPayments!,
                backgroundColor: Colors.white12,
                color: Theme.of(context).colorScheme.secondary,
              ),
              const SizedBox(height: 4),
              Text('Paid: ${sub.paymentsMade}/${sub.totalPayments}', style: const TextStyle(fontSize: 12)),
            ]
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(currencyFormatter.format(sub.amount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(sub.billingCycle.name.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.grey, letterSpacing: 1)),
          ],
        ),
        onTap: () {
          _showActionOptions(context, ref, sub);
        },
      ),
    );
  }

  void _showActionOptions(BuildContext context, WidgetRef ref, Subscription sub) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                height: 4,
                width: 40,
                decoration: BoxDecoration(color: Colors.grey.shade700, borderRadius: BorderRadius.circular(2)),
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), shape: BoxShape.circle),
                  child: const Icon(Icons.check_circle, color: Colors.green),
                ),
                title: const Text('Mark as Settled / Paid', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Logs a payment and advances the due date'),
                onTap: () {
                  ref.read(subscriptionNotifierProvider.notifier).markPaymentMade(sub);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.red.withOpacity(0.2), shape: BoxShape.circle),
                  child: const Icon(Icons.delete, color: Colors.red),
                ),
                title: const Text('Delete Subscription', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  ref.read(subscriptionNotifierProvider.notifier).deleteSubscription(sub.id);
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      }
    );
  }

  IconData _getIconForCategory(String cat) {
    switch(cat.toLowerCase()) {
      case 'entertainment': return Icons.movie_creation_rounded;
      case 'utilities': return Icons.bolt_rounded;
      case 'software': return Icons.computer_rounded;
      case 'finance': return Icons.account_balance_rounded;
      default: return Icons.subscriptions_rounded;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;

  const _StatCard({required this.title, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded, color: color, size: 18),
              const SizedBox(width: 8),
              Flexible(child: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13), overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            currencyFormat.format(amount),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
