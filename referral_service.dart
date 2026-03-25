// ─────────────────────────────────────────────
//  QR-ResQ · Referral Module · Service Layer
//  referral_service.dart
// ─────────────────────────────────────────────

import 'dart:math';
import 'package:uuid/uuid.dart';
import '../models/referral_model.dart';

class ReferralService {
  final _uuid = const Uuid();
  final _random = Random();

  // ─── Code Generation ────────────────────────

  /// Generates a normal user referral code: QRRESQ + 5 digits
  /// e.g. QRRESQ54321
  String generateNormalCode(String userId) {
    final suffix = _generateNumericSuffix(5);
    return 'QRRESQ$suffix';
  }

  /// Generates a business user referral code: QRBIZ + 5 digits
  /// e.g. QRBIZ54321
  String generateBusinessCode(String userId) {
    final suffix = _generateNumericSuffix(5);
    return 'QRBIZ$suffix';
  }

  String _generateNumericSuffix(int length) {
    final buffer = StringBuffer();
    for (int i = 0; i < length; i++) {
      buffer.write(_random.nextInt(10));
    }
    return buffer.toString();
  }

  // ─── Create Referral Code Objects ───────────

  ReferralCode createNormalReferralCode(String userId) {
    return ReferralCode(
      id: _uuid.v4(),
      code: generateNormalCode(userId),
      userId: userId,
      userType: UserType.normal,
      isActive: true,
      createdAt: DateTime.now(),
    );
  }

  ReferralCode createBusinessReferralCode(String userId) {
    return ReferralCode(
      id: _uuid.v4(),
      code: generateBusinessCode(userId),
      userId: userId,
      userType: UserType.business,
      isActive: true,
      createdAt: DateTime.now(),
    );
  }

  /// Called when a business account is approved.
  /// Also returns the old normal code that must be BLOCKED.
  ({ReferralCode newBizCode, ReferralCode blockedOldCode}) upgradeToBusinessCode({
    required String userId,
    required ReferralCode existingNormalCode,
  }) {
    final blockedOld = existingNormalCode.copyWith(
      isActive: false,
      blockedAt: DateTime.now(),
      blockedReason: 'Upgraded to Business Account — code superseded by QRBIZ code.',
    );

    final newBiz = ReferralCode(
      id: _uuid.v4(),
      code: generateBusinessCode(userId),
      userId: userId,
      userType: UserType.business,
      isActive: true,
      createdAt: DateTime.now(),
    );

    return (newBizCode: newBiz, blockedOldCode: blockedOld);
  }

  // ─── Validate Referral Code at Checkout ─────

  /// Returns the active ReferralCode if valid, null otherwise.
  ReferralCode? validateReferralCode({
    required String code,
    required List<ReferralCode> allCodes,
    required String purchasingUserId,
  }) {
    try {
      final match = allCodes.firstWhere(
        (rc) => rc.code.toUpperCase() == code.toUpperCase(),
      );

      // Must be active (not blocked)
      if (!match.isActive) return null;

      // Cannot refer yourself
      if (match.userId == purchasingUserId) return null;

      return match;
    } catch (_) {
      return null;
    }
  }

  // ─── Create Referral Record on Purchase ─────

  ReferralRecord createPendingReferral({
    required String referrerUserId,
    required String referredUserId,
    required ReferralCode referralCode,
  }) {
    return ReferralRecord(
      id: _uuid.v4(),
      referrerUserId: referrerUserId,
      referredUserId: referredUserId,
      referralCodeId: referralCode.id,
      referralCode: referralCode.code,
      status: ReferralStatus.pending,
      createdAt: DateTime.now(),
    );
  }

  /// Call this after payment is confirmed to mark the referral successful
  /// and credit the wallet.
  ReferralRecord markReferralSuccessful({
    required ReferralRecord record,
    required double earningAmount,
    required String orderId,
  }) {
    return ReferralRecord(
      id: record.id,
      referrerUserId: record.referrerUserId,
      referredUserId: record.referredUserId,
      referralCodeId: record.referralCodeId,
      referralCode: record.referralCode,
      status: ReferralStatus.successful,
      earnedAmount: earningAmount,
      orderId: orderId,
      createdAt: record.createdAt,
      completedAt: DateTime.now(),
    );
  }

  // ─── Wallet Transaction Builder ──────────────

  WalletTransaction buildReferralCreditTransaction({
    required String userId,
    required double amount,
    required String referralCode,
    required String orderId,
  }) {
    return WalletTransaction(
      id: _uuid.v4(),
      userId: userId,
      type: TransactionType.referralEarning,
      amount: amount,
      description: 'Referral bonus for code $referralCode',
      referenceId: orderId,
      createdAt: DateTime.now(),
    );
  }

  WalletTransaction buildScratchCardCreditTransaction({
    required String userId,
    required double amount,
    required String scratchCardId,
  }) {
    return WalletTransaction(
      id: _uuid.v4(),
      userId: userId,
      type: TransactionType.scratchCard,
      amount: amount,
      description: 'Scratch card reward',
      referenceId: scratchCardId,
      createdAt: DateTime.now(),
    );
  }

  WalletTransaction buildWithdrawalDebitTransaction({
    required String userId,
    required double amount,
    required String withdrawalId,
  }) {
    return WalletTransaction(
      id: _uuid.v4(),
      userId: userId,
      type: TransactionType.withdrawal,
      amount: -amount, // negative = debit
      description: 'Withdrawal to UPI',
      referenceId: withdrawalId,
      createdAt: DateTime.now(),
    );
  }

  // ─── Scratch Card Generation ──────────────────
  //
  // Probability distribution:
  //   98% → Rs.1.00 – Rs.5.00  (low tier)
  //    2% → Rs.5.01 – Rs.10.00 (high tier)

  ScratchCard generateScratchCard({required String userId, String? brandName}) {
    final amount = _generateScratchAmount();
    return ScratchCard(
      id: _uuid.v4(),
      userId: userId,
      amount: amount,
      isScratched: false,
      brandName: brandName ?? _pickRandomBrand(),
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    );
  }

  double _generateScratchAmount() {
    // Roll 0–99 for tier selection
    final tierRoll = _random.nextInt(100); // 0–99

    if (tierRoll < 98) {
      // Low tier: Rs.1.00 – Rs.5.00
      // Use nextDouble for paise-level precision, then round to 2 dp
      final rawAmount = 1.0 + (_random.nextDouble() * 4.0);
      return double.parse(rawAmount.toStringAsFixed(2));
    } else {
      // High tier (2%): Rs.5.01 – Rs.10.00
      final rawAmount = 5.01 + (_random.nextDouble() * 4.99);
      return double.parse(rawAmount.toStringAsFixed(2));
    }
  }

  String _pickRandomBrand() {
    const brands = [
      'QR-ResQ Bonus',
      'QR-ResQ Cashback',
      'Safety Reward',
      'QR-ResQ Partner',
      'Road Safety Bonus',
    ];
    return brands[_random.nextInt(brands.length)];
  }

  ScratchCard revealScratchCard(ScratchCard card) {
    if (card.isScratched || card.isExpired) return card;
    return card.copyWith(isScratched: true, scratchedAt: DateTime.now());
  }

  // ─── Withdrawal Validation ───────────────────

  String? validateWithdrawal({
    required double amount,
    required double walletBalance,
    required double pendingWithdrawal,
  }) {
    if (amount < WithdrawalRequest.minimumWithdrawal) {
      return 'Minimum withdrawal amount is ₹${WithdrawalRequest.minimumWithdrawal.toStringAsFixed(0)}';
    }
    final available = walletBalance - pendingWithdrawal;
    if (amount > available) {
      return 'Insufficient balance. Available: ₹${available.toStringAsFixed(2)}';
    }
    return null; // valid
  }

  WithdrawalRequest createWithdrawalRequest({
    required String userId,
    required double amount,
    required String upiId,
  }) {
    return WithdrawalRequest(
      id: _uuid.v4(),
      userId: userId,
      amount: amount,
      status: WithdrawalStatus.requested,
      upiId: upiId,
      requestedAt: DateTime.now(),
    );
  }

  // ─── Wallet Summary Computation ──────────────

  WalletSummary computeWalletSummary({
    required List<WalletTransaction> transactions,
    required List<ReferralRecord> referrals,
    required List<WithdrawalRequest> withdrawals,
    required List<ScratchCard> scratchCards,
  }) {
    double totalEarned = 0;
    double totalWithdrawn = 0;
    double pendingWithdrawal = 0;

    for (final tx in transactions) {
      if (tx.isCredit) {
        totalEarned += tx.amount;
      } else {
        totalWithdrawn += tx.amount.abs();
      }
    }

    for (final w in withdrawals) {
      if (w.status == WithdrawalStatus.requested ||
          w.status == WithdrawalStatus.processing) {
        pendingWithdrawal += w.amount;
      }
    }

    final totalBalance = totalEarned - totalWithdrawn - pendingWithdrawal;

    final successful = referrals.where((r) => r.status == ReferralStatus.successful).length;
    final pending = referrals.where((r) => r.status == ReferralStatus.pending).length;

    final unscratched = scratchCards.where((s) => !s.isScratched && !s.isExpired).length;

    return WalletSummary(
      totalBalance: totalBalance.clamp(0, double.infinity),
      totalEarned: totalEarned,
      totalWithdrawn: totalWithdrawn,
      pendingWithdrawal: pendingWithdrawal,
      totalReferrals: referrals.length,
      successfulReferrals: successful,
      pendingReferrals: pending,
      scratchCardsAvailable: unscratched,
    );
  }
}
