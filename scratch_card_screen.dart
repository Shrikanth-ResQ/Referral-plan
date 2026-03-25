// ─────────────────────────────────────────────
//  QR-ResQ · Referral Module · Scratch Card Screen
//  scratch_card_screen.dart
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/referral_provider.dart';
import '../widgets/scratch_card_widget.dart';
import '../models/referral_model.dart';

class ScratchCardScreen extends StatefulWidget {
  final String cardId;
  const ScratchCardScreen({super.key, required this.cardId});

  @override
  State<ScratchCardScreen> createState() => _ScratchCardScreenState();
}

class _ScratchCardScreenState extends State<ScratchCardScreen>
    with SingleTickerProviderStateMixin {
  bool _revealed = false;
  double? _revealedAmount;

  late AnimationController _celebrationController;
  late Animation<double> _celebrationAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _celebrationAnim = CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.elasticOut,
    );
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(_celebrationAnim);
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  void _onRevealed(ScratchCard card) async {
    final provider = context.read<ReferralProvider>();
    await provider.revealScratchCard(card.id);

    // Get updated amount from provider
    final updated = provider.scratchCards.firstWhere(
      (s) => s.id == card.id,
      orElse: () => card,
    );

    setState(() {
      _revealed = true;
      _revealedAmount = updated.amount;
    });

    _celebrationController.forward();
    _showRewardBottomSheet(updated.amount, updated.isHighValue);
  }

  void _showRewardBottomSheet(double amount, bool isHighValue) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      builder: (context) => _RewardBottomSheet(
        amount: amount,
        isHighValue: isHighValue,
        onClaim: () {
          Navigator.pop(context); // close sheet
          Navigator.pop(context); // go back to dashboard
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReferralProvider>();
    final cardIndex = provider.scratchCards.indexWhere((s) => s.id == widget.cardId);
    if (cardIndex < 0) {
      return const Scaffold(
        backgroundColor: Color(0xFF080C12),
        body: Center(child: Text('Card not found', style: TextStyle(color: Colors.white))),
      );
    }
    final card = provider.scratchCards[cardIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF080C12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Scratch Card',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),

            // Brand header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5A800).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: const Color(0xFFF5A800).withOpacity(0.3)),
                    ),
                    child: const Text(
                      '🎁  QR-ResQ Reward',
                      style: TextStyle(
                        color: Color(0xFFF5A800),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    card.isScratched ? 'You revealed:' : 'Scratch below to reveal your bonus!',
                    style: const TextStyle(
                      color: Color(0xFF9AB0C8),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // The scratch card
            Center(
              child: ScaleTransition(
                scale: _revealed ? _scaleAnim : const AlwaysStoppedAnimation(1.0),
                child: ScratchCardWidget(
                  card: card,
                  onRevealed: card.isScratched ? null : _onRevealed,
                  revealThreshold: 0.50,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Instructions
            if (!card.isScratched && !_revealed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    const Text(
                      'Use your finger to scratch the silver surface',
                      style: TextStyle(
                        color: Color(0xFF6B7F99),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    // Probability info
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white.withOpacity(0.06)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text('98% chance: ₹1–₹5  •  2% chance: ₹5–₹10 🔥',
                              style: TextStyle(color: Color(0xFF6B7F99), fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Already scratched display
            if (card.isScratched && !_revealed)
              Column(
                children: [
                  Text(
                    '₹${card.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFFF5A800),
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'Added to your wallet ✓',
                    style: TextStyle(color: Color(0xFF27AE60), fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back to Wallet',
                        style: TextStyle(color: Color(0xFFF5A800), fontSize: 15)),
                  ),
                ],
              ),

            const Spacer(),

            // Expiry
            if (!card.isScratched)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                  'Expires: ${card.expiresAt.day}/${card.expiresAt.month}/${card.expiresAt.year}',
                  style: const TextStyle(color: Color(0xFF4A5568), fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Reward bottom sheet ───────────────────────
class _RewardBottomSheet extends StatelessWidget {
  final double amount;
  final bool isHighValue;
  final VoidCallback onClaim;

  const _RewardBottomSheet({
    required this.amount,
    required this.isHighValue,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F1726),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Celebration emoji
          Text(
            isHighValue ? '🎉🔥🎉' : '🎁',
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 16),

          Text(
            isHighValue ? 'Lucky Winner!' : 'Bonus Earned!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: isHighValue ? const Color(0xFFFFC940) : const Color(0xFFF5A800),
              fontSize: 52,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),

          const Text(
            'has been added to your wallet',
            style: TextStyle(color: Color(0xFF9AB0C8), fontSize: 15),
          ),
          const SizedBox(height: 6),

          if (isHighValue)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE63946).withOpacity(0.12),
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Text(
                '🔥 You\'re in the lucky 2%!',
                style: TextStyle(color: Color(0xFFFF6B78), fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onClaim,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF5A800),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text(
                'Claim & Go to Wallet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
