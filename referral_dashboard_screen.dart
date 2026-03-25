// ─────────────────────────────────────────────
//  QR-ResQ · Referral Module · Dashboard Screen
//  referral_dashboard_screen.dart
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/referral_model.dart';
import '../providers/referral_provider.dart';
import 'scratch_card_screen.dart';
import 'withdrawal_screen.dart';
import 'referral_history_screen.dart';

class ReferralDashboardScreen extends StatefulWidget {
  const ReferralDashboardScreen({super.key});

  @override
  State<ReferralDashboardScreen> createState() => _ReferralDashboardScreenState();
}

class _ReferralDashboardScreenState extends State<ReferralDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ── Brand colors ──────────────────────────────
  static const Color kAmber = Color(0xFFF5A800);
  static const Color kAmberLight = Color(0xFFFFC940);
  static const Color kNavy = Color(0xFF1A2744);
  static const Color kBg = Color(0xFF080C12);
  static const Color kCard = Color(0xFF0F1726);
  static const Color kBorder = Color(0x14FFFFFF);
  static const Color kRed = Color(0xFFE63946);
  static const Color kGreen = Color(0xFF27AE60);
  static const Color kGray = Color(0xFF9AB0C8);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReferralProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReferralProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: kBg,
          body: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: provider.isLoading && provider.walletSummary == null
                ? const Center(child: CircularProgressIndicator(color: kAmber))
                : NestedScrollView(
                    headerSliverBuilder: (context, _) => [
                      _buildAppBar(provider),
                    ],
                    body: Column(
                      children: [
                        _buildTabBar(),
                        Expanded(
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _OverviewTab(provider: provider),
                              _ScratchCardsTab(provider: provider),
                              _HistoryTab(provider: provider),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }

  SliverAppBar _buildAppBar(ReferralProvider provider) {
    final summary = provider.walletSummary;
    final code = provider.activeCode;

    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: kNavy,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      title: const Text(
        'Refer & Earn',
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.history_rounded, color: kAmber),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ReferralHistoryScreen()),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF243358), Color(0xFF1A2744), Color(0xFF0F1A2C)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 12),
              child: Column(
                children: [
                  // Wallet Balance
                  _WalletBalanceCard(summary: summary),
                  const SizedBox(height: 16),
                  // Referral Code Card
                  if (code != null) _ReferralCodeCard(code: code),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: kCard,
      child: TabBar(
        controller: _tabController,
        indicatorColor: kAmber,
        indicatorWeight: 2,
        labelColor: kAmber,
        unselectedLabelColor: kGray,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Scratch Cards'),
          Tab(text: 'History'),
        ],
      ),
    );
  }
}

// ── Wallet Balance Card ───────────────────────
class _WalletBalanceCard extends StatelessWidget {
  final WalletSummary? summary;
  const _WalletBalanceCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF5A800).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Wallet Balance',
                    style: TextStyle(color: Color(0xFF9AB0C8), fontSize: 12, letterSpacing: 0.5)),
                const SizedBox(height: 4),
                Text(
                  '₹${(summary?.totalBalance ?? 0).toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (summary != null && summary!.pendingWithdrawal > 0)
                  Text(
                    '₹${summary!.pendingWithdrawal.toStringAsFixed(2)} pending withdrawal',
                    style: const TextStyle(color: Color(0xFFF5A800), fontSize: 11),
                  ),
              ],
            ),
          ),
          // Withdraw button
          ElevatedButton(
            onPressed: summary?.canWithdraw == true
                ? () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WithdrawalScreen()),
                    )
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF5A800),
              foregroundColor: Colors.black,
              disabledBackgroundColor: Colors.white12,
              disabledForegroundColor: Colors.white38,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: Column(
              children: [
                const Icon(Icons.account_balance_wallet_rounded, size: 18),
                const SizedBox(height: 2),
                const Text('Withdraw', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                if (summary?.canWithdraw == false)
                  const Text('Min ₹100', style: TextStyle(fontSize: 9)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Referral Code Card ────────────────────────
class _ReferralCodeCard extends StatelessWidget {
  final ReferralCode code;
  const _ReferralCodeCard({required this.code});

  void _copyCode(BuildContext context) {
    Clipboard.setData(ClipboardData(text: code.code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Referral code copied!'),
        backgroundColor: const Color(0xFF1A2744),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareCode(BuildContext context) {
    // In production use share_plus package:
    // Share.share('Use my QR-ResQ code ${code.code} to get ₹25 off!\n${code.referralLink}');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing: ${code.referralLink}'),
        backgroundColor: const Color(0xFF1A2744),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBusiness = code.userType == UserType.business;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isBusiness
              ? const Color(0xFF8B5CF6).withOpacity(0.4)
              : const Color(0xFFF5A800).withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      isBusiness ? '💼 Business Code' : '🎯 Your Referral Code',
                      style: const TextStyle(
                        color: Color(0xFF9AB0C8),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isBusiness
                            ? const Color(0xFF8B5CF6).withOpacity(0.15)
                            : const Color(0xFFF5A800).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '₹${isBusiness ? "500" : "100"}/referral',
                        style: TextStyle(
                          color: isBusiness ? const Color(0xFF8B5CF6) : const Color(0xFFF5A800),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  code.code,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          // Copy
          GestureDetector(
            onTap: () => _copyCode(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF5A800).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.copy_rounded, color: Color(0xFFF5A800), size: 18),
            ),
          ),
          const SizedBox(width: 8),
          // Share
          GestureDetector(
            onTap: () => _shareCode(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF27AE60).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.share_rounded, color: Color(0xFF27AE60), size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TAB 1: OVERVIEW
// ─────────────────────────────────────────────
class _OverviewTab extends StatelessWidget {
  final ReferralProvider provider;
  const _OverviewTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    final summary = provider.walletSummary;
    final isBusiness = provider.activeCode?.userType == UserType.business;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Stats row
        Row(
          children: [
            _StatChip(
              label: 'Total Earned',
              value: '₹${(summary?.totalEarned ?? 0).toStringAsFixed(0)}',
              icon: Icons.savings_rounded,
              color: const Color(0xFFF5A800),
            ),
            const SizedBox(width: 10),
            _StatChip(
              label: 'Successful',
              value: '${summary?.successfulReferrals ?? 0}',
              icon: Icons.people_rounded,
              color: const Color(0xFF27AE60),
            ),
            const SizedBox(width: 10),
            _StatChip(
              label: 'Pending',
              value: '${summary?.pendingReferrals ?? 0}',
              icon: Icons.hourglass_top_rounded,
              color: const Color(0xFF3B82F6),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // How it works card
        _HowItWorksCard(isBusiness: isBusiness),
        const SizedBox(height: 16),

        // Blocked old code notice (business users)
        if (provider.blockedCode != null) ...[
          _BlockedCodeBanner(code: provider.blockedCode!),
          const SizedBox(height: 16),
        ],

        // Upgrade to business CTA (normal users only, for demo)
        if (!isBusiness) ...[
          _BusinessUpgradeBanner(provider: provider),
          const SizedBox(height: 16),
        ],

        // Scratch cards available badge
        if ((summary?.scratchCardsAvailable ?? 0) > 0)
          _ScratchCardAvailableBanner(
            count: summary!.scratchCardsAvailable,
            onTap: () {
              // navigate to scratch cards tab
            },
          ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF0F1726),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )),
            Text(label,
                style: const TextStyle(
                  color: Color(0xFF9AB0C8),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _HowItWorksCard extends StatelessWidget {
  final bool isBusiness;
  const _HowItWorksCard({required this.isBusiness});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1726),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isBusiness ? '💼 Business Referral Plan' : '🎯 Normal Referral Plan',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          _HowStep(
            step: '1',
            title: 'Share your code or link',
            desc: 'Anyone who uses your ${isBusiness ? "QRBIZ" : "QRRESQ"} code gets a discount on their order.',
          ),
          _HowStep(
            step: '2',
            title: 'They complete a purchase',
            desc: 'Referral amount is credited ONLY after payment is confirmed.',
          ),
          _HowStep(
            step: '3',
            title: 'Earn ₹${isBusiness ? "500" : "100"} per referral',
            desc: isBusiness
                ? 'Business accounts earn ₹500 per successful referral — 5× more!'
                : 'You also get a scratch card worth ₹1–₹10 for each share.',
          ),
          _HowStep(
            step: '4',
            title: 'Withdraw when balance ≥ ₹100',
            desc: 'Transfer to your UPI or bank account. Usually within 24–48 hours.',
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _HowStep extends StatelessWidget {
  final String step;
  final String title;
  final String desc;
  final bool isLast;

  const _HowStep({
    required this.step,
    required this.title,
    required this.desc,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: Color(0xFFF5A800),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(step,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      )),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    color: const Color(0xFFF5A800).withOpacity(0.2),
                    margin: const EdgeInsets.symmetric(vertical: 3),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      )),
                  const SizedBox(height: 2),
                  Text(desc,
                      style: const TextStyle(
                        color: Color(0xFF9AB0C8),
                        fontSize: 12,
                        height: 1.5,
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockedCodeBanner extends StatelessWidget {
  final ReferralCode code;
  const _BlockedCodeBanner({required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE63946).withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE63946).withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.block_rounded, color: Color(0xFFE63946), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Old code has been deactivated',
                  style: TextStyle(
                    color: Color(0xFFE63946),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '~~${code.code}~~ is no longer valid. Use your new QRBIZ code.',
                  style: const TextStyle(color: Color(0xFF9AB0C8), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessUpgradeBanner extends StatelessWidget {
  final ReferralProvider provider;
  const _BusinessUpgradeBanner({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1040), Color(0xFF150D30)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Text('💼', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Become a Business Partner',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Earn ₹500 per referral instead of ₹100. Apply for Business account.',
                  style: TextStyle(color: Color(0xFF9AB0C8), fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Apply',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScratchCardAvailableBanner extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _ScratchCardAvailableBanner({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF5A800).withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF5A800).withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF5A800).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(child: Text('🎁', style: TextStyle(fontSize: 20))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count Scratch Card${count > 1 ? "s" : ""} Waiting!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'Tap to scratch and reveal your bonus',
                    style: TextStyle(color: Color(0xFF9AB0C8), fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFFF5A800)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TAB 2: SCRATCH CARDS
// ─────────────────────────────────────────────
class _ScratchCardsTab extends StatelessWidget {
  final ReferralProvider provider;
  const _ScratchCardsTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    final cards = provider.scratchCards;

    if (cards.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('🎁', style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Text('No scratch cards yet',
                style: TextStyle(color: Color(0xFF9AB0C8), fontSize: 16)),
            SizedBox(height: 4),
            Text('Refer friends to earn scratch cards',
                style: TextStyle(color: Color(0xFF6B7F99), fontSize: 13)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: cards.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final card = cards[index];
        return GestureDetector(
          onTap: !card.isScratched && !card.isExpired
              ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ScratchCardScreen(cardId: card.id),
                    ),
                  )
              : null,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0F1726),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: card.isScratched
                    ? Colors.white.withOpacity(0.05)
                    : const Color(0xFFF5A800).withOpacity(0.25),
              ),
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: card.isScratched
                        ? Colors.white.withOpacity(0.05)
                        : const Color(0xFFF5A800).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      card.isScratched ? '✅' : '🎁',
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.brandName ?? 'QR-ResQ Bonus',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        card.isScratched
                            ? 'Revealed: ₹${card.amount.toStringAsFixed(2)} added to wallet'
                            : card.isExpired
                                ? 'Expired'
                                : 'Tap to scratch · Expires in ${card.expiresAt.difference(DateTime.now()).inDays}d',
                        style: TextStyle(
                          color: card.isScratched
                              ? const Color(0xFF27AE60)
                              : card.isExpired
                                  ? Colors.white38
                                  : const Color(0xFF9AB0C8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Amount
                if (card.isScratched)
                  Text(
                    '₹${card.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFFF5A800),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                else if (!card.isExpired)
                  const Icon(Icons.chevron_right_rounded, color: Color(0xFFF5A800)),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  TAB 3: HISTORY (wallet transactions)
// ─────────────────────────────────────────────
class _HistoryTab extends StatelessWidget {
  final ReferralProvider provider;
  const _HistoryTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    final txs = provider.transactions;

    if (txs.isEmpty) {
      return const Center(
        child: Text('No transactions yet',
            style: TextStyle(color: Color(0xFF9AB0C8))),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: txs.length,
      separatorBuilder: (_, __) => Divider(
        color: Colors.white.withOpacity(0.05),
        height: 1,
      ),
      itemBuilder: (context, index) {
        final tx = txs[index];
        final icon = tx.type == TransactionType.referralEarning
            ? '👥'
            : tx.type == TransactionType.scratchCard
                ? '🎁'
                : '🏧';
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tx.isCredit
                      ? const Color(0xFF27AE60).withOpacity(0.1)
                      : const Color(0xFFE63946).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(icon, style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _formatDate(tx.createdAt),
                      style: const TextStyle(
                        color: Color(0xFF9AB0C8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${tx.isCredit ? "+" : ""}₹${tx.amount.abs().toStringAsFixed(2)}',
                style: TextStyle(
                  color: tx.isCredit
                      ? const Color(0xFF27AE60)
                      : const Color(0xFFE63946),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    if (diff.inDays == 1) return 'Yesterday';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
