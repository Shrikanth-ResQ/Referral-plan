// ─────────────────────────────────────────────
//  QR-ResQ · Referral Module · Scratch Card Widget
//  scratch_card_widget.dart
// ─────────────────────────────────────────────

import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/referral_model.dart';

/// Callback fired when >= [revealThreshold]% of the card is scratched.
typedef OnRevealed = void Function(ScratchCard card);

class ScratchCardWidget extends StatefulWidget {
  final ScratchCard card;
  final OnRevealed? onRevealed;
  final double revealThreshold; // 0.0 – 1.0, default 0.55

  const ScratchCardWidget({
    super.key,
    required this.card,
    this.onRevealed,
    this.revealThreshold = 0.55,
  });

  @override
  State<ScratchCardWidget> createState() => _ScratchCardWidgetState();
}

class _ScratchCardWidgetState extends State<ScratchCardWidget>
    with TickerProviderStateMixin {
  // ─── Paint path ──────────────────────────────
  final List<Offset> _scratchedPoints = [];
  bool _isRevealed = false;
  double _scratchProgress = 0.0;

  late AnimationController _revealController;
  late Animation<double> _revealAnim;

  static const double _brushRadius = 22.0;
  static const Size _cardSize = Size(300, 160);

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _revealAnim = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeOut,
    );
    if (widget.card.isScratched) {
      _isRevealed = true;
      _revealController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isRevealed || widget.card.isScratched) return;
    setState(() {
      _scratchedPoints.add(details.localPosition);
      _updateProgress();
    });
  }

  void _updateProgress() {
    // Approximate scratched area using covered grid cells
    const gridSize = 10.0;
    final Set<String> coveredCells = {};
    for (final point in _scratchedPoints) {
      for (double dx = -_brushRadius; dx <= _brushRadius; dx += gridSize) {
        for (double dy = -_brushRadius; dy <= _brushRadius; dy += gridSize) {
          final cx = ((point.dx + dx) / gridSize).floor();
          final cy = ((point.dy + dy) / gridSize).floor();
          coveredCells.add('$cx,$cy');
        }
      }
    }
    final totalCells =
        (_cardSize.width / gridSize) * (_cardSize.height / gridSize);
    _scratchProgress = (coveredCells.length / totalCells).clamp(0.0, 1.0);

    if (_scratchProgress >= widget.revealThreshold && !_isRevealed) {
      _isRevealed = true;
      _revealController.forward();
      widget.onRevealed?.call(widget.card);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.card.isScratched || widget.card.isExpired) {
      return _RevealedCard(card: widget.card);
    }

    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      child: SizedBox(
        width: _cardSize.width,
        height: _cardSize.height,
        child: Stack(
          children: [
            // Bottom layer: the prize reveal
            _RewardContent(card: widget.card),

            // Top layer: scratch overlay
            AnimatedBuilder(
              animation: _revealAnim,
              builder: (context, _) {
                if (_revealAnim.value >= 1.0) return const SizedBox.shrink();
                return Opacity(
                  opacity: (1.0 - _revealAnim.value).clamp(0.0, 1.0),
                  child: CustomPaint(
                    painter: _ScratchPainter(
                      points: _scratchedPoints,
                      brushRadius: _brushRadius,
                    ),
                    size: _cardSize,
                  ),
                );
              },
            ),

            // Scratch hint
            if (_scratchProgress == 0.0 && !_isRevealed)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.back_hand_outlined,
                            color: Colors.white70, size: 28),
                        const SizedBox(height: 6),
                        Text(
                          'Scratch to reveal!',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Custom painter: silver scratch overlay ────
class _ScratchPainter extends CustomPainter {
  final List<Offset> points;
  final double brushRadius;

  _ScratchPainter({required this.points, required this.brushRadius});

  @override
  void paint(Canvas canvas, Size size) {
    // Silver gradient background (the scratch layer)
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(size.width, size.height),
        [
          const Color(0xFFBDBDBD),
          const Color(0xFF9E9E9E),
          const Color(0xFFE0E0E0),
          const Color(0xFF9E9E9E),
        ],
        [0.0, 0.3, 0.6, 1.0],
      );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(16),
      ),
      bgPaint,
    );

    // Draw scratch label text
    const textStyle = TextStyle(
      color: Color(0xFF757575),
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 1,
    );
    final textPainter = TextPainter(
      text: const TextSpan(text: 'QR-ResQ  ●  SCRATCH CARD', style: textStyle),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((size.width - textPainter.width) / 2, size.height * 0.1),
    );

    // Erase scratched areas with blend mode
    if (points.isNotEmpty) {
      final erasePaint = Paint()
        ..blendMode = BlendMode.clear
        ..style = PaintingStyle.fill;
      canvas.saveLayer(Offset.zero & size, Paint());
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16)),
        bgPaint,
      );
      for (final point in points) {
        canvas.drawCircle(point, brushRadius, erasePaint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ScratchPainter old) => old.points.length != points.length;
}

// ── Reward content shown beneath scratch layer ─
class _RewardContent extends StatelessWidget {
  final ScratchCard card;
  const _RewardContent({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2744), Color(0xFF0F1A2C)],
        ),
        border: Border.all(color: const Color(0xFFF5A800).withOpacity(0.4)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            card.brandName ?? 'QR-ResQ Bonus',
            style: const TextStyle(
              color: Color(0xFF9AB0C8),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text('🎁', style: TextStyle(fontSize: 32)),
          const SizedBox(height: 8),
          Text(
            '₹${card.amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: card.isHighValue
                  ? const Color(0xFFFFC940)
                  : const Color(0xFFF5A800),
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            card.isHighValue ? '🔥 Lucky Bonus!' : 'Cashback Bonus',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Already-revealed card display ─────────────
class _RevealedCard extends StatelessWidget {
  final ScratchCard card;
  const _RevealedCard({required this.card});

  @override
  Widget build(BuildContext context) {
    final isExpired = card.isExpired;
    return Container(
      width: 300,
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isExpired
              ? [const Color(0xFF1A1A1A), const Color(0xFF111111)]
              : [const Color(0xFF1A2744), const Color(0xFF0F1A2C)],
        ),
        border: Border.all(
          color: isExpired
              ? Colors.white12
              : const Color(0xFFF5A800).withOpacity(0.3),
        ),
      ),
      child: isExpired
          ? const Center(
              child: Text('Expired', style: TextStyle(color: Colors.white38)),
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  card.brandName ?? 'QR-ResQ Bonus',
                  style: const TextStyle(color: Color(0xFF9AB0C8), fontSize: 11, letterSpacing: 1),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${card.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFFF5A800),
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text('Added to wallet ✓',
                    style: TextStyle(color: Color(0xFF27AE60), fontSize: 12)),
              ],
            ),
    );
  }
}
