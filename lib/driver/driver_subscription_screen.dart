import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/driver_subscription.dart';
import '../services/driver_subscription_service.dart';
import '../utils/app_localizations.dart';
import '../utils/theme_provider.dart';
class DriverSubscriptionScreen extends StatefulWidget {
  const DriverSubscriptionScreen({Key? key}) : super(key: key);
  @override
  State<DriverSubscriptionScreen> createState() => _DriverSubscriptionScreenState();
}
class _DriverSubscriptionScreenState extends State<DriverSubscriptionScreen> {
  final DriverSubscriptionService _subscriptionService = DriverSubscriptionService();
  DriverSubscription? _currentSubscription;
  SubscriptionPlan? _recommendedPlan;
  bool _isLoading = true;
  String? _currentUserId;
  bool _isYearlyBilling = false; 
  @override
  void initState() {
    super.initState();
    _loadSubscriptionData();
  }
  Future<void> _loadSubscriptionData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        _currentUserId = user.id;
        final subscription = await _subscriptionService.getCurrentSubscription(user.id);
        final recommended = await _subscriptionService.getRecommendedPlan(user.id);
        setState(() {
          _currentSubscription = subscription;
          _recommendedPlan = recommended;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading subscription data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }
  Future<void> _subscribeToPlan(SubscriptionTier tier) async {
    if (_currentUserId == null) return;
    try {
      final success = await _subscriptionService.createSubscription(
        driverId: _currentUserId!,
        tier: tier,
        monthsDuration: 1, 
      );
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).translate('subscription_created').replaceAll('{plan}', tier.name)),
            backgroundColor: Colors.green,
          ),
        );
        await _loadSubscriptionData(); 
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).translate('subscription_failed')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: RydyColors.textColor, size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: RydyColors.subText,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: RydyColors.textColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
  Future<void> _upgradeSubscription(SubscriptionTier newTier) async {
    if (_currentUserId == null) return;
    try {
      final success = await _subscriptionService.createSubscription(
        driverId: _currentUserId!,
        tier: newTier,
        monthsDuration: 1,
      );
      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).translate('subscription_upgraded').replaceAll('{plan}', newTier.name)),
              backgroundColor: RydyColors.textColor,
            ),
          );
        }
        await _loadSubscriptionData(); 
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).translate('upgrade_failed')),
              backgroundColor: RydyColors.textColor,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: RydyColors.textColor,
          ),
        );
      }
    }
  }
  Future<void> _renewSubscription() async {
    if (_currentUserId == null) return;
    try {
      final success = await _subscriptionService.createSubscription(
        driverId: _currentUserId!,
        tier: _currentSubscription!.tier,
        monthsDuration: 1, 
      );
              if (success) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).translate('subscription_renewed')),
                backgroundColor: RydyColors.textColor,
              ),
            );
          }
          await _loadSubscriptionData(); 
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).translate('renewal_failed')),
                backgroundColor: RydyColors.textColor,
              ),
            );
          }
        }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: RydyColors.textColor,
          ),
        );
      }
    }
  }
  Future<void> _cancelSubscription() async {
    if (_currentUserId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: RydyColors.cardBg,
        title: Text(
          'Cancel Subscription',
          style: TextStyle(color: RydyColors.textColor),
        ),
        content: Text(
          'Are you sure you want to cancel your subscription? You will return to the free plan.',
          style: TextStyle(color: RydyColors.subText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'No',
              style: TextStyle(color: RydyColors.textColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Yes, Cancel',
              style: TextStyle(color: RydyColors.textColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        final success = await _subscriptionService.cancelSubscription(_currentUserId!);
        if (success) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).translate('subscription_cancelled')),
                backgroundColor: RydyColors.textColor,
              ),
            );
          }
          await _loadSubscriptionData(); 
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error cancelling subscription: $e'),
              backgroundColor: RydyColors.textColor,
            ),
          );
        }
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RydyColors.darkBg,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).translate('driver_subscriptions'),
          style: TextStyle(
            color: RydyColors.textColor,
            fontWeight: FontWeight.bold,
            fontFamily: 'montserrat',
          ),
        ),
        backgroundColor: RydyColors.darkBg,
        foregroundColor: RydyColors.textColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: RydyColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: RydyColors.textColor,
                    strokeWidth: 3,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Loading subscription data...',
                    style: TextStyle(
                      color: RydyColors.subText,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderSection(),
                  const SizedBox(height: 32),
                  if (_currentSubscription == null) ...[
                    _buildPlansSection(),
                    if (_recommendedPlan != null) ...[
                      const SizedBox(height: 32),
                      _buildRecommendedPlanCard(),
                    ],
                  ] else ...[
                    _buildCurrentSubscriptionCard(),
                    const SizedBox(height: 24),
                    _buildSubscriptionBenefitsCard(),
                    const SizedBox(height: 24),
                    _buildQuickActionsCard(),
                    const SizedBox(height: 24),
                    _buildUpgradeOptionsCard(),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
    );
  }
  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            RydyColors.cardBg,
            RydyColors.cardBg.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: RydyColors.textColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.workspace_premium,
                  color: RydyColors.darkBg,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Driver Subscriptions',
                      style: TextStyle(
                        color: RydyColors.textColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _currentSubscription == null 
                          ? 'Choose your perfect plan'
                          : 'Manage your subscription',
                      style: TextStyle(
                        color: RydyColors.subText,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_currentSubscription != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: RydyColors.textColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Active Plan: ${_currentSubscription!.tier.name}',
                style: TextStyle(
                  color: RydyColors.darkBg,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
  Widget _buildCurrentSubscriptionCard() {
    final isSubscribed = _currentSubscription != null;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            RydyColors.cardBg,
            RydyColors.cardBg.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: RydyColors.textColor.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: RydyColors.textColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.verified,
                  color: RydyColors.darkBg,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSubscribed 
                          ? 'Active Subscription'
                          : 'Free Plan',
                      style: TextStyle(
                        color: RydyColors.textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isSubscribed 
                          ? '${_currentSubscription?.tier.name.toUpperCase()} Plan'
                          : 'Basic features included',
                      style: TextStyle(
                        color: RydyColors.subText,
                        fontSize: 16,
                      ),
                    ),
                    if (isSubscribed && _currentSubscription?.endDate != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: RydyColors.textColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Expires: ${_currentSubscription!.endDate!.toString().split(' ')[0]}',
                          style: TextStyle(
                            color: RydyColors.subText,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (isSubscribed) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: RydyColors.darkBg.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailItem(
                          'Commission Rate',
                          '0%',
                          Icons.percent,
                        ),
                      ),
                      Expanded(
                        child: _buildDetailItem(
                          'Monthly Cost',
                          '€${_currentSubscription!.monthlyPrice.toStringAsFixed(0)}',
                          Icons.euro,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailItem(
                          'Started',
                          _currentSubscription!.startDate?.toString().split(' ')[0] ?? 'N/A',
                          Icons.calendar_today,
                        ),
                      ),
                      Expanded(
                        child: _buildDetailItem(
                          'Days Left',
                          '${_currentSubscription!.daysRemaining}',
                          Icons.event,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_currentSubscription!.daysRemaining <= 7) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: RydyColors.textColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: RydyColors.textColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: RydyColors.textColor,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.warning, color: RydyColors.darkBg, size: 20),
                        onPressed: null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Subscription expires in ${_currentSubscription!.daysRemaining} days',
                        style: TextStyle(
                          color: RydyColors.textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: RydyColors.textColor,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.refresh, color: RydyColors.darkBg, size: 24),
                      onPressed: _renewSubscription,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: RydyColors.textColor,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.cancel, color: RydyColors.darkBg, size: 24),
                      onPressed: _cancelSubscription,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
  Widget _buildUpgradeOptionsCard() {
    if (_currentSubscription == null) return const SizedBox.shrink();
    final currentTier = _currentSubscription!.tier;
    final availableUpgrades = _subscriptionService.getAvailablePlans()
        .where((plan) => plan.tier.index > currentTier.index)
        .toList();
    if (availableUpgrades.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: RydyColors.cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: RydyColors.textColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: IconButton(
                  icon: Icon(Icons.trending_up, color: RydyColors.darkBg, size: 24),
                  onPressed: null,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Upgrade Options',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: RydyColors.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...availableUpgrades.map((plan) => Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: RydyColors.darkBg.withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RydyColors.textColor.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plan.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: RydyColors.textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            plan.description,
                            style: TextStyle(
                              fontSize: 14,
                              color: RydyColors.subText,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '€${plan.monthlyPrice.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: RydyColors.textColor,
                          ),
                        ),
                        Text(
                          '/month',
                          style: TextStyle(
                            color: RydyColors.subText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Key Benefits:',
                  style: TextStyle(
                    color: RydyColors.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...plan.benefits.take(3).map((benefit) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: RydyColors.textColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          benefit.icon,
                          style: TextStyle(
                            fontSize: 12,
                            color: RydyColors.textColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          benefit.title,
                          style: TextStyle(
                            fontSize: 12,
                            color: RydyColors.textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(
                      color: RydyColors.textColor,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.arrow_forward, color: RydyColors.darkBg, size: 24),
                      onPressed: () => _upgradeSubscription(plan.tier),
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
  Widget _buildSubscriptionBenefitsCard() {
    if (_currentSubscription == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: RydyColors.cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: RydyColors.textColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: IconButton(
                  icon: Icon(Icons.star, color: RydyColors.darkBg, size: 24),
                  onPressed: null,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Your Active Benefits',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: RydyColors.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RydyColors.textColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RydyColors.textColor.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: RydyColors.textColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.percent, color: RydyColors.darkBg, size: 20),
                    onPressed: null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Zero Commission',
                        style: TextStyle(
                          color: RydyColors.textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'You keep 100% of your earnings',
                        style: TextStyle(
                          color: RydyColors.subText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ..._currentSubscription!.benefits.map((benefit) => Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RydyColors.darkBg.withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RydyColors.textColor.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: RydyColors.textColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    benefit.icon,
                    style: TextStyle(
                      fontSize: 14,
                      color: RydyColors.textColor,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        benefit.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: RydyColors.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        benefit.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: RydyColors.subText,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                ],
              ),
            )),
          ],
        ),
      );
  }
    Widget _buildPlansSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                RydyColors.cardBg,
                RydyColors.cardBg.withValues(alpha: 0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: RydyColors.textColor.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: RydyColors.textColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.rocket_launch,
                      color: RydyColors.darkBg,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Choose Your Plan',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: RydyColors.textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Select the perfect plan for your driving needs',
                          style: TextStyle(
                            color: RydyColors.subText,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildBillingToggle(),
        const SizedBox(height: 24),
        _buildPlansGrid(),
      ],
    );
  }
  Widget _buildBillingToggle() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            RydyColors.cardBg,
            RydyColors.cardBg.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: RydyColors.textColor.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleOption(
            label: 'Monthly',
            isSelected: !_isYearlyBilling,
            onTap: () => setState(() => _isYearlyBilling = false),
          ),
          _buildToggleOption(
            label: 'Yearly',
            isSelected: _isYearlyBilling,
            onTap: () => setState(() => _isYearlyBilling = true),
            badge: 'Save 20%',
          ),
        ],
      ),
    );
  }
  Widget _buildToggleOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    String? badge,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? RydyColors.textColor : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          boxShadow: isSelected ? [
            BoxShadow(
              color: RydyColors.textColor.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? RydyColors.darkBg : RydyColors.textColor,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected ? RydyColors.darkBg : RydyColors.textColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    color: isSelected ? RydyColors.darkBg : RydyColors.textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  Widget _buildPlansGrid() {
    final plans = _subscriptionService.getAvailablePlans();
    return Column(
      children: plans.map((plan) {
        final isCurrentPlan = _currentSubscription?.tier == plan.tier;
        final isRecommended = _recommendedPlan?.tier == plan.tier;
        final price = _isYearlyBilling 
            ? (plan.monthlyPrice * 12 * 0.8).roundToDouble() 
            : plan.monthlyPrice;
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: RydyColors.cardBg,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.10),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                plan.name,
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: RydyColors.textColor,
                                ),
                              ),
                              if (isRecommended) ...[
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: RydyColors.textColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'RECOMMENDED',
                                    style: TextStyle(
                                      color: RydyColors.darkBg,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            plan.description,
                            style: TextStyle(
                              color: RydyColors.subText,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '€${price.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: RydyColors.textColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _isYearlyBilling ? '/year' : '/month',
                              style: TextStyle(
                                color: RydyColors.subText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        if (_isYearlyBilling) ...[
                          const SizedBox(height: 2),
                          Text(
                            '€${(price / 12).toStringAsFixed(0)}/month',
                            style: TextStyle(
                              color: RydyColors.textColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: RydyColors.textColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: RydyColors.textColor.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: RydyColors.textColor,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.percent, color: RydyColors.darkBg, size: 20),
                          onPressed: null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Zero Commission',
                              style: TextStyle(
                                color: RydyColors.textColor,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Keep 100% of your earnings',
                              style: TextStyle(
                                color: RydyColors.subText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Plan Benefits',
                  style: TextStyle(
                    color: RydyColors.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...plan.benefits.map((benefit) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: RydyColors.darkBg.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                                              Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: RydyColors.textColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            benefit.icon,
                            style: TextStyle(
                              fontSize: 14,
                              color: RydyColors.textColor,
                            ),
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              benefit.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: RydyColors.textColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              benefit.description,
                              style: TextStyle(
                                fontSize: 12,
                                color: RydyColors.subText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isCurrentPlan 
                          ? RydyColors.textColor.withValues(alpha: 0.2)
                          : RydyColors.textColor,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: isCurrentPlan ? null : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(
                        isCurrentPlan ? Icons.check : Icons.arrow_forward,
                        color: isCurrentPlan ? RydyColors.textColor : RydyColors.darkBg,
                        size: 24,
                      ),
                      onPressed: isCurrentPlan ? null : () => _subscribeToPlan(plan.tier),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
  Widget _buildQuickActionsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            RydyColors.cardBg,
            RydyColors.cardBg.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: RydyColors.textColor.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: RydyColors.textColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.flash_on,
                  color: RydyColors.darkBg,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Quick Actions',
                style: TextStyle(
                  color: RydyColors.textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.refresh,
                  label: 'Renew',
                  onTap: _renewSubscription,
                  color: RydyColors.textColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.cancel,
                  label: 'Cancel',
                  onTap: _cancelSubscription,
                  color: RydyColors.textColor.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildRecommendedPlanCard() {
    if (_recommendedPlan == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: RydyColors.cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: RydyColors.textColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: IconButton(
                  icon: Icon(Icons.lightbulb, color: RydyColors.darkBg, size: 24),
                  onPressed: null,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                AppLocalizations.of(context).translate('recommended_for_you'),
                style: TextStyle(
                  color: RydyColors.textColor,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _recommendedPlan!.description,
            style: TextStyle(
              color: RydyColors.subText,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_recommendedPlan!.name} - €${_recommendedPlan!.monthlyPrice.toStringAsFixed(0)}/month',
                  style: TextStyle(
                    color: RydyColors.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: RydyColors.textColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(Icons.arrow_forward, color: RydyColors.darkBg, size: 24),
                  onPressed: () => _subscribeToPlan(_recommendedPlan!.tier),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}