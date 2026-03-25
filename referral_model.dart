// ─────────────────────────────────────────────
//  QR-ResQ · Referral Module · Models
//  referral_model.dart
// ─────────────────────────────────────────────

enum UserType { normal, business }

enum ReferralStatus { pending, successful, expired, blocked }

enum TransactionType { referralEarning, scratchCard, withdrawal }

enum WithdrawalStatus { requested, processing, completed, failed }

// ── Referral Code Model ──────────────────────
class ReferralCode {
  final String id;
  final String code;
  final String userId;
  final UserType userType;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? blockedAt;
  final String? blockedReason;

  const ReferralCode({
    required this.id,
    required this.code,
    required this.userId,
    required this.userType,
    required this.isActive,
    required this.createdAt,
    this.blockedAt,
    this.blockedReason,
  });

  // Earning per successful referral based on user type
  double get earningAmount => userType == UserType.business ? 500.0 : 100.0;

  // Referral link
  String get referralLink => 'https://qrresq.in/ref/$code';

  // Display-friendly prefix label
  String get typeLabel => userType == UserType.business ? 'Business' : 'Standard';

  ReferralCode copyWith({bool? isActive, DateTime? blockedAt, String? blockedReason}) {
    return ReferralCode(
      id: id,
      code: code,
      userId: userId,
      userType: userType,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      blockedAt: blockedAt ?? this.blockedAt,
      blockedReason: blockedReason ?? this.blockedReason,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'userId': userId,
        'userType': userType.name,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'blockedAt': blockedAt?.toIso8601String(),
        'blockedReason': blockedReason,
      };

  factory ReferralCode.fromJson(Map<String, dynamic> json) => ReferralCode(
        id: json['id'],
        code: json['code'],
        userId: json['userId'],
        userType: UserType.values.byName(json['userType']),
        isActive: json['isActive'],
        createdAt: DateTime.parse(json['createdAt']),
        blockedAt: json['blockedAt'] != null ? DateTime.parse(json['blockedAt']) : null,
        blockedReason: json['blockedReason'],
      );
}

// ── Referral Record ──────────────────────────
class ReferralRecord {
  final String id;
  final String referrerUserId;   // who shared the code
  final String referredUserId;   // who used the code
  final String referralCodeId;
  final String referralCode;
  final ReferralStatus status;
  final double? earnedAmount;
  final String? orderId;
  final DateTime createdAt;
  final DateTime? completedAt;

  const ReferralRecord({
    required this.id,
    required this.referrerUserId,
    required this.referredUserId,
    required this.referralCodeId,
    required this.referralCode,
    required this.status,
    this.earnedAmount,
    this.orderId,
    required this.createdAt,
    this.completedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'referrerUserId': referrerUserId,
        'referredUserId': referredUserId,
        'referralCodeId': referralCodeId,
        'referralCode': referralCode,
        'status': status.name,
        'earnedAmount': earnedAmount,
        'orderId': orderId,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory ReferralRecord.fromJson(Map<String, dynamic> json) => ReferralRecord(
        id: json['id'],
        referrerUserId: json['referrerUserId'],
        referredUserId: json['referredUserId'],
        referralCodeId: json['referralCodeId'],
        referralCode: json['referralCode'],
        status: ReferralStatus.values.byName(json['status']),
        earnedAmount: json['earnedAmount']?.toDouble(),
        orderId: json['orderId'],
        createdAt: DateTime.parse(json['createdAt']),
        completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
      );
}

// ── Scratch Card Model ───────────────────────
class ScratchCard {
  final String id;
  final String userId;
  final double amount;       // Rs.1–10 (weighted)
  final bool isScratched;
  final String? brandName;   // e.g. "QR-ResQ Bonus", "Partner Offer"
  final String? brandLogoUrl;
  final DateTime createdAt;
  final DateTime? scratchedAt;
  final DateTime expiresAt;

  const ScratchCard({
    required this.id,
    required this.userId,
    required this.amount,
    required this.isScratched,
    this.brandName,
    this.brandLogoUrl,
    required this.createdAt,
    this.scratchedAt,
    required this.expiresAt,
  });

  bool get isExpired => !isScratched && DateTime.now().isAfter(expiresAt);

  // Tier: low (Rs.1-5) or high (Rs.5-10)
  bool get isHighValue => amount > 5.0;

  ScratchCard copyWith({bool? isScratched, DateTime? scratchedAt}) {
    return ScratchCard(
      id: id,
      userId: userId,
      amount: amount,
      isScratched: isScratched ?? this.isScratched,
      brandName: brandName,
      brandLogoUrl: brandLogoUrl,
      createdAt: createdAt,
      scratchedAt: scratchedAt ?? this.scratchedAt,
      expiresAt: expiresAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'amount': amount,
        'isScratched': isScratched,
        'brandName': brandName,
        'brandLogoUrl': brandLogoUrl,
        'createdAt': createdAt.toIso8601String(),
        'scratchedAt': scratchedAt?.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
      };

  factory ScratchCard.fromJson(Map<String, dynamic> json) => ScratchCard(
        id: json['id'],
        userId: json['userId'],
        amount: json['amount'].toDouble(),
        isScratched: json['isScratched'],
        brandName: json['brandName'],
        brandLogoUrl: json['brandLogoUrl'],
        createdAt: DateTime.parse(json['createdAt']),
        scratchedAt: json['scratchedAt'] != null ? DateTime.parse(json['scratchedAt']) : null,
        expiresAt: DateTime.parse(json['expiresAt']),
      );
}

// ── Wallet Transaction ───────────────────────
class WalletTransaction {
  final String id;
  final String userId;
  final TransactionType type;
  final double amount;
  final String description;
  final String? referenceId;   // orderId, scratchCardId, withdrawalId
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.description,
    this.referenceId,
    required this.createdAt,
  });

  // Positive = credit, Negative = debit
  bool get isCredit => amount > 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'type': type.name,
        'amount': amount,
        'description': description,
        'referenceId': referenceId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory WalletTransaction.fromJson(Map<String, dynamic> json) => WalletTransaction(
        id: json['id'],
        userId: json['userId'],
        type: TransactionType.values.byName(json['type']),
        amount: json['amount'].toDouble(),
        description: json['description'],
        referenceId: json['referenceId'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}

// ── Withdrawal Request ───────────────────────
class WithdrawalRequest {
  final String id;
  final String userId;
  final double amount;
  final WithdrawalStatus status;
  final String upiId;           // UPI or bank details
  final DateTime requestedAt;
  final DateTime? processedAt;
  final String? failureReason;
  final String? transactionRef;

  static const double minimumWithdrawal = 100.0;

  const WithdrawalRequest({
    required this.id,
    required this.userId,
    required this.amount,
    required this.status,
    required this.upiId,
    required this.requestedAt,
    this.processedAt,
    this.failureReason,
    this.transactionRef,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'amount': amount,
        'status': status.name,
        'upiId': upiId,
        'requestedAt': requestedAt.toIso8601String(),
        'processedAt': processedAt?.toIso8601String(),
        'failureReason': failureReason,
        'transactionRef': transactionRef,
      };

  factory WithdrawalRequest.fromJson(Map<String, dynamic> json) => WithdrawalRequest(
        id: json['id'],
        userId: json['userId'],
        amount: json['amount'].toDouble(),
        status: WithdrawalStatus.values.byName(json['status']),
        upiId: json['upiId'],
        requestedAt: DateTime.parse(json['requestedAt']),
        processedAt: json['processedAt'] != null ? DateTime.parse(json['processedAt']) : null,
        failureReason: json['failureReason'],
        transactionRef: json['transactionRef'],
      );
}

// ── Wallet Summary ───────────────────────────
class WalletSummary {
  final double totalBalance;
  final double totalEarned;
  final double totalWithdrawn;
  final double pendingWithdrawal;
  final int totalReferrals;
  final int successfulReferrals;
  final int pendingReferrals;
  final int scratchCardsAvailable;

  const WalletSummary({
    required this.totalBalance,
    required this.totalEarned,
    required this.totalWithdrawn,
    required this.pendingWithdrawal,
    required this.totalReferrals,
    required this.successfulReferrals,
    required this.pendingReferrals,
    required this.scratchCardsAvailable,
  });

  bool get canWithdraw => totalBalance >= WithdrawalRequest.minimumWithdrawal;

  double get withdrawableAmount => totalBalance - pendingWithdrawal;
}
