// ─────────────────────────────────────────────
//  QR-ResQ · Referral Module · Provider
//  referral_provider.dart
// ─────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import '../models/referral_model.dart';
import '../services/referral_service.dart';

enum ProviderStatus { idle, loading, success, error }

class ReferralProvider extends ChangeNotifier {
  final ReferralService _service;
  final String currentUserId;
  final UserType userType;

  ReferralProvider({
    required this.currentUserId,
    required this.userType,
    ReferralService? service,
  }) : _service = service ?? ReferralService();

  // ─── State ───────────────────────────────────
  ProviderStatus _status = ProviderStatus.idle;
  String? _errorMessage;

  ReferralCode? _activeCode;
  ReferralCode? _blockedCode; // old normal code after biz upgrade
  List<ReferralRecord> _referrals = [];
  List<ScratchCard> _scratchCards = [];
  List<WalletTransaction> _transactions = [];
  List<WithdrawalRequest> _withdrawals = [];
  WalletSummary? _walletSummary;

  // ─── Getters ─────────────────────────────────
  ProviderStatus get status => _status;
  String? get errorMessage => _errorMessage;
  ReferralCode? get activeCode => _activeCode;
  ReferralCode? get blockedCode => _blockedCode;
  List<ReferralRecord> get referrals => List.unmodifiable(_referrals);
  List<ScratchCard> get scratchCards => List.unmodifiable(_scratchCards);
  List<ScratchCard> get unscratchedCards =>
      _scratchCards.where((s) => !s.isScratched && !s.isExpired).toList();
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);
  List<WithdrawalRequest> get withdrawals => List.unmodifiable(_withdrawals);
  WalletSummary? get walletSummary => _walletSummary;

  bool get isLoading => _status == ProviderStatus.loading;

  // ─── Initialization ──────────────────────────

  Future<void> initialize() async {
    if (_walletSummary != null && _activeCode != null) return;
    _setLoading();
    try {
      await _loadFromRemote(); // Replace with actual API calls
      _recomputeSummary();
      _setSuccess();
    } catch (e) {
      _setError(e.toString());
    }
  }

  /// Simulate loading existing data. In production replace with
  /// your API/Firestore/SQLite calls.
  Future<void> _loadFromRemote() async {
    await Future.delayed(const Duration(milliseconds: 600)); // simulate network

    // If user has no code yet, generate one
    if (_activeCode == null) {
      if (userType == UserType.business) {
        _activeCode = _service.createBusinessReferralCode(currentUserId);
        // In production: fetch from backend
      } else {
        _activeCode = _service.createNormalReferralCode(currentUserId);
      }
    }

    // Load mock data for demo purposes
    _referrals = _mockReferrals();
    _scratchCards = _mockScratchCards();
    _transactions = _mockTransactions();
    _withdrawals = [];
  }

  // ─── Referral Code Actions ───────────────────

  /// Generates a fresh code (first time or on explicit request).
  Future<void> generateReferralCode() async {
    if (_activeCode != null) return; // already has one
    _setLoading();
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      _activeCode = _service.createNormalReferralCode(currentUserId);
      _setSuccess();
    } catch (e) {
      _setError(e.toString());
    }
  }

  /// Called from admin-side when business account is approved.
  Future<void> upgradeToBusinessCode() async {
    if (_activeCode == null) return;
    _setLoading();
    try {
      await Future.delayed(const Duration(milliseconds: 400));
      final result = _service.upgradeToBusinessCode(
        userId: currentUserId,
        existingNormalCode: _activeCode!,
      );
      _blockedCode = result.blockedOldCode;
      _activeCode = result.newBizCode;
      _recomputeSummary();
      _setSuccess();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // ─── Purchase / Referral Flow ────────────────

  /// Called during checkout when user enters a referral code.
  /// Returns the validated ReferralCode or null.
  ReferralCode? applyReferralCodeAtCheckout({
    required String code,
    required String purchasingUserId,
  }) {
    final allCodes = [
      if (_activeCode != null) _activeCode!,
      if (_blockedCode != null) _blockedCode!,
    ];
    return _service.validateReferralCode(
      code: code,
      allCodes: allCodes,
      purchasingUserId: purchasingUserId,
    );
  }

  /// Triggered by the payment webhook / order confirmation.
  /// Awards referral earning + scratch card to the referrer.
  Future<void> onPurchaseSuccessful({
    required String referrerUserId,
    required String referredUserId,
    required ReferralCode referralCode,
    required String orderId,
  }) async {
    _setLoading();
    try {
      // 1. Create and mark referral successful
      final pending = _service.createPendingReferral(
        referrerUserId: referrerUserId,
        referredUserId: referredUserId,
        referralCode: referralCode,
      );
      final completed = _service.markReferralSuccessful(
        record: pending,
        earningAmount: referralCode.earningAmount,
        orderId: orderId,
      );
      _referrals.insert(0, completed);

      // 2. Credit wallet
      final creditTx = _service.buildReferralCreditTransaction(
        userId: referrerUserId,
        amount: referralCode.earningAmount,
        referralCode: referralCode.code,
        orderId: orderId,
      );
      _transactions.insert(0, creditTx);

      // 3. Generate scratch card for the referrer (sharing bonus)
      final scratchCard = _service.generateScratchCard(userId: referrerUserId);
      _scratchCards.insert(0, scratchCard);

      _recomputeSummary();
      _setSuccess();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // ─── Scratch Card Actions ────────────────────

  Future<void> revealScratchCard(String cardId) async {
    final index = _scratchCards.indexWhere((s) => s.id == cardId);
    if (index < 0) return;
    final card = _scratchCards[index];
    if (card.isScratched || card.isExpired) return;

    _setLoading();
    try {
      await Future.delayed(const Duration(milliseconds: 250));
      final revealed = _service.revealScratchCard(card);
      _scratchCards[index] = revealed;

      // Credit the scratch card amount to wallet
      final tx = _service.buildScratchCardCreditTransaction(
        userId: currentUserId,
        amount: revealed.amount,
        scratchCardId: revealed.id,
      );
      _transactions.insert(0, tx);

      _recomputeSummary();
      _setSuccess();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // ─── Withdrawal Actions ──────────────────────

  Future<String?> requestWithdrawal({
    required double amount,
    required String upiId,
  }) async {
    final validationError = _service.validateWithdrawal(
      amount: amount,
      walletBalance: _walletSummary?.totalBalance ?? 0,
      pendingWithdrawal: _walletSummary?.pendingWithdrawal ?? 0,
    );
    if (validationError != null) return validationError;

    _setLoading();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final request = _service.createWithdrawalRequest(
        userId: currentUserId,
        amount: amount,
        upiId: upiId,
      );
      _withdrawals.insert(0, request);

      // Debit transaction
      final tx = _service.buildWithdrawalDebitTransaction(
        userId: currentUserId,
        amount: amount,
        withdrawalId: request.id,
      );
      _transactions.insert(0, tx);

      _recomputeSummary();
      _setSuccess();
      return null; // null = success
    } catch (e) {
      _setError(e.toString());
      return e.toString();
    }
  }

  // ─── Internal Helpers ────────────────────────

  void _recomputeSummary() {
    _walletSummary = _service.computeWalletSummary(
      transactions: _transactions,
      referrals: _referrals,
      withdrawals: _withdrawals,
      scratchCards: _scratchCards,
    );
  }

  void _setLoading() {
    _status = ProviderStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setSuccess() {
    _status = ProviderStatus.success;
    notifyListeners();
  }

  void _setError(String msg) {
    _status = ProviderStatus.error;
    _errorMessage = msg;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    if (_status == ProviderStatus.error) {
      _status = ProviderStatus.idle;
    }
    notifyListeners();
  }

  // ─── Mock Data (replace with real API) ───────

  List<ReferralRecord> _mockReferrals() => [
        ReferralRecord(
          id: 'ref_001',
          referrerUserId: currentUserId,
          referredUserId: 'user_abc',
          referralCodeId: 'code_001',
          referralCode: _activeCode?.code ?? 'QRRESQ00000',
          status: ReferralStatus.successful,
          earnedAmount: 100.0,
          orderId: 'ORD-7001',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          completedAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        ReferralRecord(
          id: 'ref_002',
          referrerUserId: currentUserId,
          referredUserId: 'user_def',
          referralCodeId: 'code_001',
          referralCode: _activeCode?.code ?? 'QRRESQ00000',
          status: ReferralStatus.successful,
          earnedAmount: 100.0,
          orderId: 'ORD-7002',
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
          completedAt: DateTime.now().subtract(const Duration(days: 7)),
        ),
        ReferralRecord(
          id: 'ref_003',
          referrerUserId: currentUserId,
          referredUserId: 'user_ghi',
          referralCodeId: 'code_001',
          referralCode: _activeCode?.code ?? 'QRRESQ00000',
          status: ReferralStatus.pending,
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        ),
      ];

  List<ScratchCard> _mockScratchCards() => [
        ScratchCard(
          id: 'sc_001',
          userId: currentUserId,
          amount: 3.50,
          isScratched: false,
          brandName: 'QR-ResQ Bonus',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          expiresAt: DateTime.now().add(const Duration(days: 28)),
        ),
        ScratchCard(
          id: 'sc_002',
          userId: currentUserId,
          amount: 8.00,
          isScratched: true,
          brandName: 'Safety Reward',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          scratchedAt: DateTime.now().subtract(const Duration(days: 2)),
          expiresAt: DateTime.now().add(const Duration(days: 27)),
        ),
      ];

  List<WalletTransaction> _mockTransactions() => [
        WalletTransaction(
          id: 'tx_001',
          userId: currentUserId,
          type: TransactionType.referralEarning,
          amount: 100.0,
          description: 'Referral bonus for code ${_activeCode?.code ?? "QRRESQ00000"}',
          referenceId: 'ORD-7001',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        WalletTransaction(
          id: 'tx_002',
          userId: currentUserId,
          type: TransactionType.referralEarning,
          amount: 100.0,
          description: 'Referral bonus for code ${_activeCode?.code ?? "QRRESQ00000"}',
          referenceId: 'ORD-7002',
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
        ),
        WalletTransaction(
          id: 'tx_003',
          userId: currentUserId,
          type: TransactionType.scratchCard,
          amount: 8.0,
          description: 'Scratch card reward',
          referenceId: 'sc_002',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ];
}
