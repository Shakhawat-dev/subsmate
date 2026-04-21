import 'billing_cycle.dart';

class Subscription {
  final String id;
  final String name;
  final double amount;
  final String currency;
  final String category;
  final DateTime startDate;
  final BillingCycle billingCycle;
  final bool isInstallment;
  final int? totalPayments;
  final int paymentsMade;

  Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.category,
    required this.startDate,
    required this.billingCycle,
    required this.isInstallment,
    this.totalPayments,
    this.paymentsMade = 0,
  });

  Subscription copyWith({
    String? id,
    String? name,
    double? amount,
    String? currency,
    String? category,
    DateTime? startDate,
    BillingCycle? billingCycle,
    bool? isInstallment,
    int? totalPayments,
    int? paymentsMade,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      startDate: startDate ?? this.startDate,
      billingCycle: billingCycle ?? this.billingCycle,
      isInstallment: isInstallment ?? this.isInstallment,
      totalPayments: totalPayments ?? this.totalPayments,
      paymentsMade: paymentsMade ?? this.paymentsMade,
    );
  }

  /// Calculates the next expected renewal or payment date.
  /// It advances the startDate by the number of cycles (paymentsMade).
  DateTime get nextRenewalDate {
    if (billingCycle == BillingCycle.monthly) {
      int nextMonth = startDate.month + paymentsMade;
      int yearWrap = (nextMonth - 1) ~/ 12;
      int actualMonth = ((nextMonth - 1) % 12) + 1;
      int actualYear = startDate.year + yearWrap;

      // Handle leap years and month endings (e.g. Jan 31 -> Feb 28)
      int lastDayOfMonth = DateTime(actualYear, actualMonth + 1, 0).day;
      int calculatedDay = startDate.day > lastDayOfMonth ? lastDayOfMonth : startDate.day;

      return DateTime(actualYear, actualMonth, calculatedDay);
    } else {
      // Yearly
      return DateTime(
        startDate.year + paymentsMade,
        startDate.month,
        startDate.day,
      );
    }
  }

  /// Amount remaining for installments. 0 if not an installment.
  double get remainingDebt {
    if (isInstallment && totalPayments != null) {
      int remainingCycles = totalPayments! - paymentsMade;
      if (remainingCycles < 0) remainingCycles = 0;
      return remainingCycles * amount;
    }
    return 0.0;
  }

  /// Checks if the next expected renewal date is strictly before the current date constraints.
  bool get isOverdue {
    if (isInstallment && totalPayments != null && paymentsMade >= totalPayments!) {
      return false; // Fully paid
    }
    
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    return nextRenewalDate.isBefore(today);
  }

  /// Checks how many months overdue the payment is. Used for displaying 3+ months overdue indicators.
  int get monthsDue {
    if (!isOverdue) return 0;
    
    DateTime now = DateTime.now();
    DateTime next = nextRenewalDate;
    
    int yearDiff = now.year - next.year;
    int monthDiff = now.month - next.month;
    
    int totalMonths = (yearDiff * 12) + monthDiff;
    
    // If we haven't reached the exact day in the current month, subtract one month
    if (now.day < next.day) {
      totalMonths -= 1;
    }
    
    return totalMonths < 0 ? 0 : totalMonths + 1; // +1 because being 1 day past is counted as 1 cycle due.
  }
}
