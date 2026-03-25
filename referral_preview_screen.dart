import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/referral_provider.dart';
import 'referral_dashboard_screen.dart';
import 'referral_history_screen.dart';
import 'scratch_card_screen.dart';
import 'withdrawal_screen.dart';

const Color _kAmber = Color(0xFFF5A800);
const Color _kBg = Color(0xFF080C12);
const Color _kCard = Color(0xFF0F1726);
const Color _kTextMuted = Color(0xFF9AB0C8);

class ReferralPreviewScreen extends StatefulWidget {
  const ReferralPreviewScreen({super.key});

  @override
  State<ReferralPreviewScreen> createState() => _ReferralPreviewScreenState();
}

class _ReferralPreviewScreenState extends State<ReferralPreviewScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReferralProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReferralProvider>();
    final cards = provider.unscratchedCards;
    final summary = provider.walletSummary;

    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF243358), Color(0xFF101A2C)],
                ),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Referral Module Preview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Open each screen below to review the dashboard, reward flow, history, and withdrawal experience.',
                    style: TextStyle(color: _kTextMuted, fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryChip(
                          label: 'Balance',
                          value: 'Rs.${(summary?.totalBalance ?? 0).toStringAsFixed(0)}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryChip(
                          label: 'Scratch Cards',
                          value: '${cards.length}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _PreviewTile(
              icon: Icons.dashboard_rounded,
              title: 'Referral Dashboard',
              subtitle: 'Overview tab, wallet card, code sharing, KPIs, and scratch-card list.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReferralDashboardScreen()),
                );
              },
            ),
            _PreviewTile(
              icon: Icons.redeem_rounded,
              title: 'Scratch Card Reward',
              subtitle: cards.isNotEmpty
                  ? 'Interactive scratch-card reveal flow using the first available demo card.'
                  : 'No active scratch cards are available in the demo state yet.',
              enabled: cards.isNotEmpty,
              onTap: cards.isNotEmpty
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ScratchCardScreen(cardId: cards.first.id),
                        ),
                      );
                    }
                  : null,
            ),
            _PreviewTile(
              icon: Icons.history_rounded,
              title: 'Referral History',
              subtitle: 'Referrals and withdrawals grouped into a tabbed history screen.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReferralHistoryScreen()),
                );
              },
            ),
            _PreviewTile(
              icon: Icons.account_balance_wallet_rounded,
              title: 'Withdrawal Screen',
              subtitle: 'Request form, amount validation, and success confirmation flow.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WithdrawalScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: _kTextMuted, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool enabled;

  const _PreviewTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _kCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: enabled
                    ? Colors.white.withOpacity(0.08)
                    : Colors.white.withOpacity(0.03),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: enabled ? _kAmber.withOpacity(0.12) : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: enabled ? _kAmber : Colors.white38,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: enabled ? Colors.white : Colors.white54,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: enabled ? _kTextMuted : Colors.white38,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: enabled ? Colors.white54 : Colors.white24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
