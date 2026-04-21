import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/billing_cycle.dart';
import '../../domain/entities/subscription.dart';
import '../providers/subscription_provider.dart';

class AddSubscriptionScreen extends ConsumerStatefulWidget {
  const AddSubscriptionScreen({super.key});

  @override
  ConsumerState<AddSubscriptionScreen> createState() => _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends ConsumerState<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String _name = '';
  double _amount = 0.0;
  String _currency = '\$';
  String _category = 'Entertainment';
  DateTime _startDate = DateTime.now();
  BillingCycle _billingCycle = BillingCycle.monthly;
  bool _isInstallment = false;
  int? _totalPayments;

  final DateFormat _dateFormatter = DateFormat('MMM d, yyyy');

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      final newSub = Subscription(
        id: const Uuid().v4(),
        name: _name,
        amount: _amount,
        currency: _currency,
        category: _category,
        startDate: _startDate,
        billingCycle: _billingCycle,
        isInstallment: _isInstallment,
        totalPayments: _isInstallment ? _totalPayments : null,
        paymentsMade: 0,
      );

      ref.read(subscriptionNotifierProvider.notifier).addSubscription(newSub);
      Navigator.pop(context);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Subscription')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Name (e.g. Netflix)'),
              validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              onSaved: (val) => _name = val!,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    value: _currency,
                    decoration: const InputDecoration(labelText: 'Currency'),
                    items: ['\$', '€', '£', '₹'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) => setState(() => _currency = val!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'Amount'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Required';
                      if (double.tryParse(val) == null) return 'Invalid Number';
                      return null;
                    },
                    onSaved: (val) => _amount = double.parse(val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: ['Entertainment', 'Utilities', 'Software', 'Finance', 'Other']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) => setState(() => _category = val!),
              onSaved: (val) => _category = val!,
            ),
            const SizedBox(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Start / Renewal Date'),
              subtitle: Text(_dateFormatter.format(_startDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            SegmentedButton<BillingCycle>(
              segments: const [
                ButtonSegment(value: BillingCycle.monthly, label: Text('Monthly')),
                ButtonSegment(value: BillingCycle.yearly, label: Text('Yearly')),
              ],
              selected: {_billingCycle},
              onSelectionChanged: (set) => setState(() => _billingCycle = set.first),
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Is this an Installment / EMI?'),
              subtitle: const Text('Enable to set a total number of payments.'),
              value: _isInstallment,
              onChanged: (val) => setState(() => _isInstallment = val),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            if (_isInstallment) ...[
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Total Payments (e.g. 12)'),
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (!_isInstallment) return null;
                  if (val == null || val.isEmpty) return 'Required for installments';
                  if (int.tryParse(val) == null) return 'Must be integer';
                  return null;
                },
                onSaved: (val) => _totalPayments = int.tryParse(val!),
              ),
            ],
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onHover: null,
              onPressed: _submit,
              child: const Text('Save Subscription', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}
