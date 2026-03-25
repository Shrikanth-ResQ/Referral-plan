// ─────────────────────────────────────────────
//  QR-ResQ · Referral Module · History Screen
//  referral_history_screen.dart
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/referral_model.dart';
import '../providers/referral_provider.dart';

class ReferralHistoryScreen extends StatefulWidget {
  const ReferralHistoryScreen({super.key});

  @override
  State<ReferralHistoryScreen> createState() => _ReferralHistoryScreenState();
}

class _ReferralHistoryScreenState extends State<ReferralHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReferralProvider>(
      builder: (context, provider, _) => Scaffold(
        backgroundColor: const Color(0xFF080C12),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F1726),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Referral History',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: const Color(0xFFF5A800),
            indicatorWeight: 2,
            labelColor: const Color(0xFFF5A800),
            unselectedLabelColor: const Color(0xFF9AB0C8),
            labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            tabs: const [Tab(text: 'Referrals'), Tab(text: 'Withdrawals')],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _ReferralsTab(referrals: provider.referrals),
            _WithdrawalsTab(withdrawals: provider.withdrawals),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ReferralStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    switch (status) {
      case ReferralStatus.successful:
        bg = const Color(0xFF27AE60).withOpacity(0.12);
        fg = const Color(0xFF27AE60);
        label = 'Successful';
        break;
      case ReferralStatus.pending:
        bg = const Color(0xFFF5A800).withOpacity(0.12);
        fg = const Color(0xFFF5A800);
        label = 'Pending';
        break;
      case ReferralStatus.blocked:
        bg = const Color(0xFFE63946).withOpacity(0.1);
        fg = const Color(0xFFE63946);
        label = 'Blocked';
        break;
      case ReferralStatus.expired:
        bg = Colors.white.withOpacity(0.06);
        fg = const Color(0xFF9AB0C8);
        label = 'Expired';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

class _ReferralsTab extends StatelessWidget {
  final List<ReferralRecord> referrals;
  const _ReferralsTab({required this.referrals});

  @override
  Widget build(BuildContext context) {
    if (referrals.isEmpty) {
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('No referrals yet', style: TextStyle(color: Color(0xFF9AB0C8), fontSize: 16)),
          SizedBox(height: 4),
          Text('Share your code to start earning', style: TextStyle(color: Color(0xFF6B7F99), fontSize: 13)),
        ]),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: referrals.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final r = referrals[i];
        final isSuccess = r.status == ReferralStatus.successful;
        final isPending = r.status == ReferralStatus.pending;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F1726),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSuccess
                  ? const Color(0xFF27AE60).withOpacity(0.2)
                  : isPending
                      ? const Color(0xFFF5A800).withOpacity(0.15)
                      : Colors.white.withOpacity(0.06),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: isSuccess
                      ? const Color(0xFF27AE60).withOpacity(0.1)
                      : const Color(0xFFF5A800).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    isSuccess ? Icons.check_circle_rounded : Icons.hourglass_top_rounded,
                    color: isSuccess ? const Color(0xFF27AE60) : const Color(0xFFF5A800),
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(r.referralCode,
                            style: const TextStyle(
                                color: Color(0xFFF5A800), fontSize: 11,
                                fontWeight: FontWeight.w800, fontFamily: 'monospace')),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Row(children: [
                      _StatusBadge(status: r.status),
                      const SizedBox(width: 8),
                      Text(_fmtDate(r.createdAt),
                          style: const TextStyle(color: Color(0xFF6B7F99), fontSize: 11)),
                    ]),
                  ],
                ),
              ),
              if (isSuccess && r.earnedAmount != null)
                Text('+Rs.${r.earnedAmount!.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: Color(0xFF27AE60), fontSize: 18, fontWeight: FontWeight.w800)),
              if (isPending)
                const Text('Pending\npurchase',
                    style: TextStyle(color: Color(0xFFF5A800), fontSize: 11),
                    textAlign: TextAlign.right),
            ],
          ),
        );
      },
    );
  }

  String _fmtDate(DateTime dt) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
  }
}

class _WithdrawalsTab extends StatelessWidget {
  final List<WithdrawalRequest> withdrawals;
  const _WithdrawalsTab({required this.withdrawals});

  @override
  Widget build(BuildContext context) {
    if (withdrawals.isEmpty) {
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('No withdrawals yet', style: TextStyle(color: Color(0xFF9AB0C8), fontSize: 16)),
          SizedBox(height: 4),
          Text('Withdraw when balance reaches Rs.100', style: TextStyle(color: Color(0xFF6B7F99), fontSize: 13)),
        ]),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: withdrawals.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final w = withdrawals[i];
        final sc = _sc(w.status);
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F1726),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Rs.${w.amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(w.upiId,
                      style: const TextStyle(color: Color(0xFF9AB0C8), fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(_fmtDate(w.requestedAt),
                      style: const TextStyle(color: Color(0xFF6B7F99), fontSize: 11)),
                ]),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    color: sc.bg, borderRadius: BorderRadius.circular(8)),
                child: Text(sc.label,
                    style: TextStyle(
                        color: sc.fg, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        );
      },
    );
  }

  ({Color bg, Color fg, String label}) _sc(WithdrawalStatus s) {
    switch (s) {
      case WithdrawalStatus.requested:
        return (bg: const Color(0xFFF5A800).withOpacity(0.12), fg: const Color(0xFFF5A800), label: 'Requested');
      case WithdrawalStatus.processing:
        return (bg: const Color(0xFF3B82F6).withOpacity(0.12), fg: const Color(0xFF3B82F6), label: 'Processing');
      case WithdrawalStatus.completed:
        return (bg: const Color(0xFF27AE60).withOpacity(0.12), fg: const Color(0xFF27AE60), label: 'Completed');
      case WithdrawalStatus.failed:
        return (bg: const Color(0xFFE63946).withOpacity(0.12), fg: const Color(0xFFE63946), label: 'Failed');
    }
  }

  String _fmtDate(DateTime dt) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
  }
}
