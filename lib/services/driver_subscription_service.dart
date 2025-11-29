import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/driver_subscription.dart';
class DriverSubscriptionService {
  final SupabaseClient _supabase = Supabase.instance.client;
  Future<DriverSubscription?> getCurrentSubscription(String driverId) async {
    try {
      final response = await _supabase
          .from('driver')
          .select('uid, subscription_type, subscription_start_date, subscription_end_date')
          .eq('uid', driverId)
          .single();
      final subscriptionType = response['subscription_type'] as String? ?? 'free';
      if (subscriptionType == 'free') {
        return null; 
      }
      return DriverSubscription.fromJson(response);
    } catch (e) {
      print('Error getting current subscription: $e');
      return null;
    }
  }
  Future<bool> hasActiveSubscription(String driverId) async {
    final subscription = await getCurrentSubscription(driverId);
    return subscription?.isActive ?? false;
  }
  Future<SubscriptionTier?> getActiveSubscriptionTier(String driverId) async {
    final subscription = await getCurrentSubscription(driverId);
    if (subscription?.isActive == true) {
      return subscription!.tier;
    }
    return null;
  }
  Future<int> getDaysRemaining(String driverId) async {
    final subscription = await getCurrentSubscription(driverId);
    return subscription?.daysRemaining ?? 0;
  }
  Future<bool> isExpiringSoon(String driverId) async {
    final subscription = await getCurrentSubscription(driverId);
    return (subscription?.daysRemaining ?? 0) <= 7;
  }
  Future<bool> createSubscription({
    required String driverId,
    required SubscriptionTier tier,
    required int monthsDuration,
  }) async {
    try {
      final now = DateTime.now();
      final endDate = DateTime(now.year, now.month + monthsDuration, now.day);
      await _supabase
          .from('driver')
          .update({
            'subscription_type': tier.name,
            'subscription_start_date': now.toIso8601String().split('T')[0],
            'subscription_end_date': endDate.toIso8601String().split('T')[0],
          })
          .eq('uid', driverId);
      return true;
    } catch (e) {
      print('Error creating subscription: $e');
      return false;
    }
  }
  Future<bool> cancelSubscription(String driverId) async {
    try {
      await _supabase
          .from('driver')
          .update({
            'subscription_type': 'free',
            'subscription_start_date': null,
            'subscription_end_date': null,
          })
          .eq('uid', driverId);
      return true;
    } catch (e) {
      print('Error canceling subscription: $e');
      return false;
    }
  }
  Future<SubscriptionPlan?> getRecommendedPlan(String driverId) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0);
      final earningsResponse = await _supabase
          .from('driver_earnings')
          .select('total_earnings')
          .eq('driver_uid', driverId)
          .gte('date', startOfMonth.toIso8601String().split('T')[0])
          .lte('date', endOfMonth.toIso8601String().split('T')[0]);
      double monthlyEarnings = 0.0;
      if (earningsResponse.isNotEmpty) {
        for (final earning in earningsResponse) {
          monthlyEarnings += (earning['total_earnings'] as num).toDouble();
        }
      }
      if (monthlyEarnings >= 1000) {
        return SubscriptionPlan.availablePlans.firstWhere((p) => p.tier == SubscriptionTier.fleet);
      } else if (monthlyEarnings >= 500) {
        return SubscriptionPlan.availablePlans.firstWhere((p) => p.tier == SubscriptionTier.pro);
      } else if (monthlyEarnings >= 200) {
        return SubscriptionPlan.availablePlans.firstWhere((p) => p.tier == SubscriptionTier.basic);
      } else {
        return null; 
      }
    } catch (e) {
      print('Error getting recommended plan: $e');
      return null;
    }
  }
  Future<double> calculatePotentialSavings({
    required String driverId,
    required SubscriptionTier tier,
  }) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0);
      final earningsResponse = await _supabase
          .from('driver_earnings')
          .select('total_earnings')
          .eq('driver_uid', driverId)
          .gte('date', startOfMonth.toIso8601String().split('T')[0])
          .lte('date', endOfMonth.toIso8601String().split('T')[0]);
      double monthlyEarnings = 0.0;
      if (earningsResponse.isNotEmpty) {
        for (final earning in earningsResponse) {
          monthlyEarnings += (earning['total_earnings'] as num).toDouble();
        }
      }
      const currentCommission = 0.25; 
      final plan = SubscriptionPlan.getPlanByTier(tier);
      if (plan != null) {
        final currentFees = monthlyEarnings * currentCommission;
        final subscriptionFees = monthlyEarnings * plan.commissionRate;
        final subscriptionCost = plan.monthlyPrice;
        return currentFees - subscriptionFees - subscriptionCost;
      }
      return 0.0;
    } catch (e) {
      print('Error calculating potential savings: $e');
      return 0.0;
    }
  }
  List<SubscriptionPlan> getAvailablePlans() {
    return SubscriptionPlan.availablePlans;
  }
  SubscriptionPlan? getPlanByTier(SubscriptionTier tier) {
    return SubscriptionPlan.getPlanByTier(tier);
  }
} 