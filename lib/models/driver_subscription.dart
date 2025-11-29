import 'package:flutter/foundation.dart';
enum SubscriptionTier {
  basic,
  pro,
  fleet,
}
enum SubscriptionStatus {
  active,
  expired,
  cancelled,
  pending,
}
class DriverSubscription {
  final String id;
  final String driverId;
  final SubscriptionTier tier;
  final SubscriptionStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final double monthlyPrice;
  final double commissionRate; 
  final List<SubscriptionBenefit> benefits;
  final bool isAutoRenew;
  DriverSubscription({
    required this.id,
    required this.driverId,
    required this.tier,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.monthlyPrice,
    this.commissionRate = 0.0, 
    required this.benefits,
    this.isAutoRenew = true,
  });
  factory DriverSubscription.fromJson(Map<String, dynamic> json) {
    final subscriptionType = json['subscription_type'] as String? ?? 'free';
    if (subscriptionType == 'free') {
      throw Exception('No subscription found');
    }
    SubscriptionTier tier;
    switch (subscriptionType) {
      case 'basic':
        tier = SubscriptionTier.basic;
        break;
      case 'pro':
        tier = SubscriptionTier.pro;
        break;
      case 'fleet':
        tier = SubscriptionTier.fleet;
        break;
      default:
        throw Exception('Unknown subscription type: $subscriptionType');
    }
    final plan = SubscriptionPlan.getPlanByTier(tier);
    if (plan == null) {
      throw Exception('Plan not found for tier: $tier');
    }
    final startDate = json['subscription_start_date'] != null 
        ? DateTime.parse(json['subscription_start_date'])
        : DateTime.now();
    final endDate = json['subscription_end_date'] != null 
        ? DateTime.parse(json['subscription_end_date'])
        : DateTime.now().add(Duration(days: 30));
    return DriverSubscription(
      id: json['uid'] ?? '', 
      driverId: json['uid'] ?? '',
      tier: tier,
      status: endDate.isAfter(DateTime.now()) ? SubscriptionStatus.active : SubscriptionStatus.expired,
      startDate: startDate,
      endDate: endDate,
      monthlyPrice: plan.monthlyPrice,
      commissionRate: plan.commissionRate,
      benefits: plan.benefits,
      isAutoRenew: true,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_id': driverId,
      'tier': tier.toString().split('.').last,
      'status': status.toString().split('.').last,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'monthly_price': monthlyPrice,
      'commission_rate': commissionRate,
      'benefits': benefits.map((b) => b.toJson()).toList(),
      'is_auto_renew': isAutoRenew,
    };
  }
  bool get isActive => status == SubscriptionStatus.active;
  bool get isExpired => DateTime.now().isAfter(endDate);
  int get daysRemaining => endDate.difference(DateTime.now()).inDays;
  double get dailySavings => (monthlyPrice / 30) * (commissionRate / 100);
}
class SubscriptionBenefit {
  final String id;
  final String title;
  final String description;
  final String icon;
  final bool isActive;
  SubscriptionBenefit({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.isActive = true,
  });
  factory SubscriptionBenefit.fromJson(Map<String, dynamic> json) {
    return SubscriptionBenefit(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      icon: json['icon'],
      isActive: json['is_active'] ?? true,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'is_active': isActive,
    };
  }
}
class SubscriptionPlan {
  final SubscriptionTier tier;
  final String name;
  final String description;
  final double monthlyPrice;
  final double commissionRate; 
  final List<SubscriptionBenefit> benefits;
  final String? popularBadge;
  final bool isRecommended;
  SubscriptionPlan({
    required this.tier,
    required this.name,
    required this.description,
    required this.monthlyPrice,
    this.commissionRate = 0.0, 
    required this.benefits,
    this.popularBadge,
    this.isRecommended = false,
  });
  static List<SubscriptionPlan> get availablePlans => [
        SubscriptionPlan(
          tier: SubscriptionTier.basic,
          name: 'Basic',
          description: 'Perfect for part-time drivers. Zero commission, basic benefits.',
          monthlyPrice: 49.99,
          commissionRate: 0.0,
          benefits: [
            SubscriptionBenefit(
              id: 'zero_commission',
              title: 'Zero Commission',
              description: 'Keep 100% of your earnings',
              icon: '💰',
            ),
            SubscriptionBenefit(
              id: 'basic_support',
              title: 'Basic Support',
              description: 'Email support within 24 hours',
              icon: '📧',
            ),
            SubscriptionBenefit(
              id: 'standard_dispatch',
              title: 'Standard Dispatch',
              description: 'Regular ride allocation',
              icon: '🚗',
            ),
          ],
        ),
        SubscriptionPlan(
          tier: SubscriptionTier.pro,
          name: 'Pro',
          description: 'For serious drivers. Zero commission + premium features.',
          monthlyPrice: 99.99,
          commissionRate: 0.0,
          benefits: [
            SubscriptionBenefit(
              id: 'zero_commission',
              title: 'Zero Commission',
              description: 'Keep 100% of your earnings',
              icon: '💰',
            ),
            SubscriptionBenefit(
              id: 'priority_dispatch',
              title: 'Priority Dispatch',
              description: 'Get rides before other drivers',
              icon: '⭐',
            ),
            SubscriptionBenefit(
              id: 'high_demand_zones',
              title: 'High-Demand Zone Access',
              description: 'Exclusive access to busy areas',
              icon: '🔥',
            ),
            SubscriptionBenefit(
              id: 'premium_support',
              title: 'Premium Support',
              description: '24/7 phone and chat support',
              icon: '📞',
            ),
            SubscriptionBenefit(
              id: 'earnings_analytics',
              title: 'Advanced Analytics',
              description: 'Detailed earnings reports',
              icon: '📊',
            ),
          ],
          popularBadge: 'Most Popular',
          isRecommended: true,
        ),
        SubscriptionPlan(
          tier: SubscriptionTier.fleet,
          name: 'Fleet',
          description: 'For fleet owners and full-time drivers. Maximum benefits.',
          monthlyPrice: 199.99,
          commissionRate: 0.0,
          benefits: [
            SubscriptionBenefit(
              id: 'zero_commission',
              title: 'Zero Commission',
              description: 'Keep 100% of your earnings',
              icon: '💰',
            ),
            SubscriptionBenefit(
              id: 'priority_dispatch',
              title: 'Priority Dispatch',
              description: 'Get rides before other drivers',
              icon: '⭐',
            ),
            SubscriptionBenefit(
              id: 'high_demand_zones',
              title: 'High-Demand Zone Access',
              description: 'Exclusive access to busy areas',
              icon: '🔥',
            ),
            SubscriptionBenefit(
              id: 'earnings_guarantee',
              title: 'Weekly Earnings Guarantee',
              description: 'Minimum weekly earnings guarantee',
              icon: '🛡️',
            ),
            SubscriptionBenefit(
              id: 'fleet_management',
              title: 'Fleet Management Tools',
              description: 'Manage multiple vehicles and drivers',
              icon: '🚛',
            ),
            SubscriptionBenefit(
              id: 'dedicated_support',
              title: 'Dedicated Account Manager',
              description: 'Personal account manager',
              icon: '👤',
            ),
            SubscriptionBenefit(
              id: 'custom_integrations',
              title: 'Custom Integrations',
              description: 'API access and custom features',
              icon: '🔌',
            ),
          ],
        ),
      ];
  double calculateMonthlySavings(double monthlyEarnings) {
    const uberCommissionRate = 0.25; 
    final uberCommission = monthlyEarnings * uberCommissionRate;
    final subscriptionCost = monthlyPrice;
    return uberCommission - subscriptionCost;
  }
  double get breakevenEarnings {
    const uberCommissionRate = 0.25; 
    return monthlyPrice / uberCommissionRate;
  }
  static SubscriptionPlan? getPlanByTier(SubscriptionTier tier) {
    try {
      return availablePlans.firstWhere((plan) => plan.tier == tier);
    } catch (e) {
      return null;
    }
  }
}
class SubscriptionCalculator {
  static double calculateNetEarnings({
    required double grossEarnings,
    required SubscriptionPlan? plan,
  }) {
    if (plan == null) {
      const standardCommission = 0.20;
      return grossEarnings * (1 - standardCommission);
    }
    return grossEarnings - plan.monthlyPrice;
  }
  static double calculateSavingsVsUber({
    required double monthlyEarnings,
    required SubscriptionPlan plan,
  }) {
    const uberCommission = 0.25; 
    final uberNetEarnings = monthlyEarnings * (1 - uberCommission);
    final subscriptionNetEarnings = monthlyEarnings - plan.monthlyPrice;
    return subscriptionNetEarnings - uberNetEarnings;
  }
  static Map<String, double> calculateComparison({
    required double monthlyEarnings,
    required SubscriptionPlan plan,
  }) {
    const uberCommission = 0.25;
    const standardCommission = 0.20;
    return {
      'uber_net': monthlyEarnings * (1 - uberCommission),
      'standard_net': monthlyEarnings * (1 - standardCommission),
      'subscription_net': monthlyEarnings - plan.monthlyPrice,
      'vs_uber_savings': calculateSavingsVsUber(
        monthlyEarnings: monthlyEarnings,
        plan: plan,
      ),
      'vs_standard_savings': (monthlyEarnings * standardCommission) - plan.monthlyPrice,
    };
  }
} 