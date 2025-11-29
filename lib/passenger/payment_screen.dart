import 'dart:ui';
import 'package:flutter/material.dart';
import 'add_card_screen.dart';
import '../passenger/passenger_home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/theme_provider.dart';
import '../passenger/choose_payment_method_screen.dart';
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({Key? key}) : super(key: key);
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}
class _PaymentScreenState extends State<PaymentScreen> with WidgetsBindingObserver {
  String _selectedMethod = 'cash';
  String? _selectedCardId;
  bool _isProcessing = false;
  List<Map<String, dynamic>> _savedCards = [];
  bool _isLoadingCards = true;
  Map<String, dynamic>? _wallet;
  bool _isLoadingWallet = true;
  TextEditingController _withdrawAmountController = TextEditingController();
  List<Map<String, dynamic>> _withdrawals = [];
  bool _isLoadingWithdrawals = true;
  double weekEarnings = 0.0;
  double monthEarnings = 0.0;
  bool _isLoadingEarnings = true;
  bool _isDriver = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkUserTypeAndLoadData();
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _loadSavedCards();
    }
  }
  Future<void> _checkUserTypeAndLoadData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    bool isDriver = false;
    try {
      await Supabase.instance.client
          .from('driver')
          .select('id')
          .eq('uid', user.id)
          .single();
      isDriver = true;
    } catch (e) {
      isDriver = false;
    }
    setState(() {
      _isDriver = isDriver;
    });
    if (isDriver) {
      _loadSavedCards();
      _loadWalletData();
      _loadWithdrawals();
      _loadEarnings();
    } else {
      _loadSavedCards();
      setState(() {
        _isLoadingWallet = false;
        _isLoadingWithdrawals = false;
        _isLoadingEarnings = false;
      });
    }
  }
  Future<void> _loadSavedCards() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      bool isDriver = false;
      try {
        await Supabase.instance.client
            .from('driver')
            .select('id')
            .eq('uid', user.id)
            .single();
        isDriver = true;
      } catch (e) {
        isDriver = false;
      }
      final response = await Supabase.instance.client
          .from('payment_cards')
          .select('*')
          .eq(isDriver ? 'driver_uid' : 'passenger_uid', user.id)
          .order('is_default', ascending: false);
      setState(() {
        _savedCards = List<Map<String, dynamic>>.from(response);
        _isLoadingCards = false;
      });
      if (_savedCards.isNotEmpty) {
        final defaultCard = _savedCards.firstWhere(
          (card) => card['is_default'] == true,
          orElse: () => _savedCards.first,
        );
        setState(() {
          _selectedCardId = defaultCard['id'];
          _selectedMethod = 'card';
        });
      }
    } catch (e) {
      print('Error loading saved cards: $e');
      setState(() {
        _isLoadingCards = false;
      });
    }
  }
  Future<void> _loadWalletData() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        bool isDriver = false;
        try {
          await Supabase.instance.client
              .from('driver')
              .select('id')
              .eq('uid', user.id)
              .single();
          isDriver = true;
        } catch (e) {
          isDriver = false;
        }
        final walletResponse = await Supabase.instance.client
            .from('driver_wallets')
            .select('*')
            .eq(isDriver ? 'driver_uid' : 'passenger_uid', user.id)
            .single();
        setState(() {
          _wallet = walletResponse;
          _isLoadingWallet = false;
          _withdrawAmountController.text = walletResponse['balance'] != null ? walletResponse['balance'].toString() : '';
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingWallet = false;
      });
    }
  }
  Future<void> _loadWithdrawals() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final response = await Supabase.instance.client
            .from('driver_withdrawals')
            .select('*')
            .eq('driver_uid', user.id)
            .order('created_at', ascending: false)
            .limit(10);
        setState(() {
          _withdrawals = List<Map<String, dynamic>>.from(response);
          _isLoadingWithdrawals = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingWithdrawals = false;
      });
    }
  }
  Future<void> _loadEarnings() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final now = DateTime.now();
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        final startOfMonth = DateTime(now.year, now.month, 1);
        final weekResponse = await Supabase.instance.client
            .from('driver_earnings')
            .select('week_earnings')
            .eq('driver_uid', user.id)
            .gte('date', startOfWeek.toIso8601String().split('T')[0])
            .lte('date', now.toIso8601String().split('T')[0])
            .order('date', ascending: false)
            .limit(1);
        final monthResponse = await Supabase.instance.client
            .from('driver_earnings')
            .select('month_earnings')
            .eq('driver_uid', user.id)
            .gte('date', startOfMonth.toIso8601String().split('T')[0])
            .lte('date', now.toIso8601String().split('T')[0])
            .order('date', ascending: false)
            .limit(1);
        setState(() {
          weekEarnings = weekResponse.isNotEmpty ? (weekResponse.first['week_earnings'] as num?)?.toDouble() ?? 0.0 : 0.0;
          monthEarnings = monthResponse.isNotEmpty ? (monthResponse.first['month_earnings'] as num?)?.toDouble() ?? 0.0 : 0.0;
          _isLoadingEarnings = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingEarnings = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    final darkBg = RydyColors.darkBg;
    final cardBg = RydyColors.cardBg;
    final textColor = RydyColors.textColor;
    final subText = RydyColors.subText;
    final double walletBalance = _wallet != null && _wallet!['balance'] != null ? (_wallet!['balance'] as num).toDouble() : 0.0;
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('Driver Wallet', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 24,)),
          ],
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: darkBg,
            child: IconButton(
              icon: Icon(Icons.arrow_back, color: textColor),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: textColor),
            onPressed: () {
              _loadSavedCards();
              if (_isDriver) {
                _loadWalletData();
                _loadWithdrawals();
                _loadEarnings();
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadSavedCards();
          if (_isDriver) {
            _loadWalletData();
            _loadWithdrawals();
            _loadEarnings();
          }
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
          if (_isDriver)
          Container(
            margin: const EdgeInsets.only(bottom: 18, top: 8),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(color: cardBg.withOpacity(0.10), blurRadius: 32, offset: const Offset(0, 12)),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('Total Earnings', style: TextStyle(color: subText, fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 12),
                _isLoadingWallet
                  ? CircularProgressIndicator(color: textColor)
                  : Text(' ${walletBalance.toStringAsFixed(2)}', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: textColor, letterSpacing: -2)),
              ],
            ),
          ),
          if (_isDriver)
          Row(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    children: [
                      Text('This Week', style: TextStyle(color: subText, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1.1)),
                      const SizedBox(height: 6),
                      _isLoadingEarnings
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: textColor, strokeWidth: 2),
                          )
                        : Text(' ${weekEarnings.toStringAsFixed(2)}', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 20)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(left: 8),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    children: [
                      Text('This Month', style: TextStyle(color: subText, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1.1)),
                      const SizedBox(height: 6),
                      _isLoadingEarnings
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: textColor, strokeWidth: 2),
                          )
                        : Text(' ${monthEarnings.toStringAsFixed(2)}', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 20)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          if (_isDriver)
          Container(
            margin: const EdgeInsets.only(bottom: 28),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 12, offset: const Offset(0, 4)),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('Withdraw', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 20)),
                const SizedBox(height: 18),
                _isLoadingCards || _isLoadingWallet
                  ? Center(child: CircularProgressIndicator(color: subText))
                  : _savedCards.isEmpty
                    ? Column(
                        children: [
                          Icon(Icons.credit_card_off, color: subText, size: 48),
                          const SizedBox(height: 10),
                          Text('No card added yet', style: TextStyle(color: subText, fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const AddCardScreen()),
                              );
                              if (result == true) {
                                _loadSavedCards();
                              }
                            },
                            icon: Icon(Icons.add, color: textColor),
                            label: Text('Add Card', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 17)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: darkBg,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 18),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: darkBg,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                            child: Row(
                              children: [
                                Icon(Icons.credit_card, color: textColor, size: 32),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    _savedCards.first['card_number'] != null
                                      ? '**** **** **** ${_savedCards.first['card_number'].toString().substring(_savedCards.first['card_number'].toString().length - 4)}'
                                      : 'Card',
                                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextField(
                            controller: _withdrawAmountController,
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: 'Amount to withdraw',
                              labelStyle: TextStyle(color: subText),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                              prefixIcon: Icon(Icons.attach_money, color: subText),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isProcessing ? null : () async {
                                final amount = double.tryParse(_withdrawAmountController.text) ?? 0.0;
                                if (amount <= 0 || amount > walletBalance) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Invalid withdrawal amount.'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }
                                setState(() => _isProcessing = true);
                                final user = Supabase.instance.client.auth.currentUser;
                                if (user != null && _wallet != null) {
                                  final newBalance = walletBalance - amount;
                                  await Supabase.instance.client
                                    .from('driver_wallets')
                                    .update({'balance': newBalance})
                                    .eq('id', _wallet!['id']);
                                  await Supabase.instance.client
                                    .from('driver_withdrawals')
                                    .insert({
                                      'driver_uid': user.id,
                                      'wallet_id': _wallet!['id'],
                                      'card_id': _savedCards.first['id'],
                                      'amount': amount,
                                      'status': 'completed',
                                    });
                                  await Supabase.instance.client
                                    .from('driver_wallet_transactions')
                                    .insert({
                                      'wallet_id': _wallet!['id'],
                                      'driver_uid': user.id,
                                      'amount': -amount, 
                                      'transaction_type': 'withdrawal',
                                      'description': 'Withdrawal to card',
                                      'reference_id': _savedCards.first['id'],
                                      'reference_type': 'card',
                                      'balance_before': walletBalance,
                                      'balance_after': newBalance,
                                      'status': 'completed',
                                    });
                                  setState(() {
                                    _wallet!['balance'] = newBalance;
                                    _withdrawAmountController.text = newBalance.toStringAsFixed(2);
                                    _isProcessing = false;
                                  });
                                  await _loadWithdrawals();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Withdrawal successful!'),
                                    backgroundColor: Colors.green,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                } else {
                                  setState(() => _isProcessing = false);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: darkBg,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 18),
                              ),
                              child: _isProcessing
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(color: textColor, strokeWidth: 2),
                                  )
                                : Text('Withdraw to this card', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 17)),
                            ),
                          ),
                        ],
                      ),
              ],
            ),
          ),
          Text('Withdrawal History', style: TextStyle(color: subText, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1.1)),
          const SizedBox(height: 10),
          _isLoadingWithdrawals
            ? Center(child: CircularProgressIndicator(color: subText))
            : _withdrawals.isEmpty
              ? Text('No withdrawals yet.', style: TextStyle(color: subText, fontWeight: FontWeight.w500, fontSize: 15))
              : Column(
                  children: _withdrawals.map((w) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              leading: Icon(Icons.arrow_downward, color: textColor),
              title: Text('Withdrawal', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                      subtitle: Text(_formatDateTime(w['created_at']), style: TextStyle(color: subText)),
              trailing: Text(' \$${(w['amount'] as num).toStringAsFixed(2)}', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
            ),
                  )).toList(),
                ),
          const SizedBox(height: 24),
        ],
        ),
      ),
    );
  }
  String _formatDateTime(dynamic dateTime) {
    try {
      final dt = DateTime.parse(dateTime.toString());
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateTime.toString();
    }
  }
} 