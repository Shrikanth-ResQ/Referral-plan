// ─────────────────────────────────────────────
//  QR-ResQ · Referral Module · Withdrawal Screen
//  withdrawal_screen.dart
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/referral_provider.dart';
import '../models/referral_model.dart';

class WithdrawalScreen extends StatefulWidget {
  const WithdrawalScreen({super.key});

  @override
  State<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends State<WithdrawalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _upiController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isSubmitting = false;

  static const Color kAmber = Color(0xFFF5A800);
  static const Color kBg = Color(0xFF080C12);
  static const Color kCard = Color(0xFF0F1726);
  static const Color kGray = Color(0xFF9AB0C8);

  @override
  void dispose() {
    _upiController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submitWithdrawal() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final upiId = _upiController.text.trim();

    setState(() => _isSubmitting = true);

    final provider = context.read<ReferralProvider>();
    final error = await provider.requestWithdrawal(amount: amount, upiId: upiId);

    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (error != null) {
      _showError(error);
    } else {
      _showSuccessDialog(amount, upiId);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE63946),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccessDialog(double amount, String upiId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: kCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text(
              'Withdrawal Requested!',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '₹${amount.toStringAsFixed(2)} will be transferred to\n$upiId\nwithin 24–48 hours.',
              style: const TextStyle(color: kGray, fontSize: 13, height: 1.6),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // close dialog
                  Navigator.of(context).pop(); // go back
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kAmber,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReferralProvider>();
    final summary = provider.walletSummary;
    final available = (summary?.totalBalance ?? 0) - (summary?.pendingWithdrawal ?? 0);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Withdraw Earnings',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Balance overview card
                _BalanceSummaryCard(summary: summary, available: available),
                const SizedBox(height: 24),

                // UPI ID
                const _InputLabel(text: 'UPI ID / Phone Number'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _upiController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: _inputDecoration(
                    hintText: 'yourname@upi / +91 98765 43210',
                    prefixIcon: Icons.account_balance_rounded,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Please enter UPI ID or phone number';
                    if (!v.contains('@') && !RegExp(r'^\+?[0-9]{10,}$').hasMatch(v.trim())) {
                      return 'Enter valid UPI ID (e.g. name@upi) or phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Amount
                _InputLabel(text: 'Withdrawal Amount (Min ₹${WithdrawalRequest.minimumWithdrawal.toStringAsFixed(0)})'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  style: const TextStyle(
                    color: kAmber,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: _inputDecoration(
                    hintText: '100',
                    prefixIcon: Icons.currency_rupee_rounded,
                    prefixIconColor: kAmber,
                  ),
                  validator: (v) {
                    final val = double.tryParse(v?.trim() ?? '');
                    if (val == null) return 'Enter a valid amount';
                    if (val < WithdrawalRequest.minimumWithdrawal) {
                      return 'Minimum withdrawal is ₹${WithdrawalRequest.minimumWithdrawal.toStringAsFixed(0)}';
                    }
                    if (val > available) {
                      return 'Amount exceeds available balance (₹${available.toStringAsFixed(2)})';
                    }
                    return null;
                  },
                ),

                // Quick amount chips
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [100, 200, 500].map((amt) {
                    if (amt > available) return const SizedBox.shrink();
                    return GestureDetector(
                      onTap: () => _amountController.text = amt.toString(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: kAmber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: kAmber.withOpacity(0.3)),
                        ),
                        child: Text(
                          '₹$amt',
                          style: const TextStyle(
                            color: kAmber,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  }).toList()
                    ..add(
                      GestureDetector(
                        onTap: () =>
                            _amountController.text = available.toStringAsFixed(0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFF27AE60).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: const Color(0xFF27AE60).withOpacity(0.3)),
                          ),
                          child: const Text(
                            'Full Amount',
                            style: TextStyle(
                              color: Color(0xFF27AE60),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                ),

                const SizedBox(height: 28),

                // Notes
                _InfoNote(
                  icon: '⏱',
                  text: 'Withdrawals are typically processed within 24–48 hours on business days.',
                ),
                const SizedBox(height: 8),
                _InfoNote(
                  icon: '🔒',
                  text: 'Minimum withdrawal is ₹${WithdrawalRequest.minimumWithdrawal.toStringAsFixed(0)}. Once requested, amount is held until processed.',
                ),
                const SizedBox(height: 8),
                _InfoNote(
                  icon: '💳',
                  text: 'UPI transfers are free. Bank transfers may take 2–3 additional business days.',
                ),

                const SizedBox(height: 32),

                // Submit
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitWithdrawal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kAmber,
                      foregroundColor: Colors.black,
                      disabledBackgroundColor: Colors.white12,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.black,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'Request Withdrawal',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Color prefixIconColor = kGray,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF4A5568), fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: prefixIconColor, size: 20),
      filled: true,
      fillColor: kCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.07)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.07)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kAmber, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE63946)),
      ),
      errorStyle: const TextStyle(color: Color(0xFFE63946), fontSize: 12),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

class _BalanceSummaryCard extends StatelessWidget {
  final WalletSummary? summary;
  final double available;
  const _BalanceSummaryCard({required this.summary, required this.available});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2744), Color(0xFF0F1A2C)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF5A800).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Available to Withdraw',
              style: TextStyle(color: Color(0xFF9AB0C8), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(
            '₹${available.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniStat(
                label: 'Total Earned',
                value: '₹${(summary?.totalEarned ?? 0).toStringAsFixed(0)}',
                color: const Color(0xFF27AE60),
              ),
              Container(width: 1, height: 30, color: Colors.white12, margin: const EdgeInsets.symmetric(horizontal: 16)),
              _MiniStat(
                label: 'Withdrawn',
                value: '₹${(summary?.totalWithdrawn ?? 0).toStringAsFixed(0)}',
                color: const Color(0xFF9AB0C8),
              ),
              if ((summary?.pendingWithdrawal ?? 0) > 0) ...[
                Container(width: 1, height: 30, color: Colors.white12, margin: const EdgeInsets.symmetric(horizontal: 16)),
                _MiniStat(
                  label: 'Pending',
                  value: '₹${(summary?.pendingWithdrawal ?? 0).toStringAsFixed(0)}',
                  color: const Color(0xFFF5A800),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF6B7F99), fontSize: 10, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _InputLabel extends StatelessWidget {
  final String text;
  const _InputLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF9AB0C8),
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  final String icon;
  final String text;
  const _InfoNote({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(icon, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF6B7F99),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
