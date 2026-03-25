// ─────────────────────────────────────────────
//  QR-ResQ · App Entry Point
//  Shows how to wire the Referral module with Provider
//  main.dart
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/referral/providers/referral_provider.dart';
import 'features/referral/screens/referral_preview_screen.dart';

void main() {
  runApp(const QRResQApp());
}

class QRResQApp extends StatelessWidget {
  const QRResQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QR-ResQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF5A800),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF080C12),
        useMaterial3: true,
      ),
      // ── How to inject the ReferralProvider ──────
      //
      // In your real app, replace `currentUserId` and `userType`
      // with values from your auth session / user profile service.
      //
      // You can wrap just the referral route in a ChangeNotifierProvider
      // OR add it at the top-level MultiProvider if other modules need it.
      //
      home: ChangeNotifierProvider(
        create: (_) => ReferralProvider(
          currentUserId: 'user_demo_001',
          userType: UserType.normal, // switch to UserType.business for biz plan
        ),
        child: const ReferralPreviewScreen(),
      ),

      // ── If using named routes, add this instead: ─
      //
      // routes: {
      //   '/referral': (context) => ChangeNotifierProvider(
      //     create: (_) => ReferralProvider(
      //       currentUserId: AuthService.instance.userId,
      //       userType: AuthService.instance.userType,
      //     ),
      //     child: const ReferralDashboardScreen(),
      //   ),
      // },
    );
  }
}

// ─────────────────────────────────────────────
//  INTEGRATION CHECKLIST
// ─────────────────────────────────────────────
//
//  1. PAYMENT WEBHOOK
//     After a successful Razorpay/Paytm/UPI payment:
//
//     final provider = context.read<ReferralProvider>();
//     await provider.onPurchaseSuccessful(
//       referrerUserId: order.referrerId,
//       referredUserId: currentUser.id,
//       referralCode: validatedCode,
//       orderId: order.id,
//     );
//
//  2. CHECKOUT VALIDATION
//     When user enters a referral code at checkout:
//
//     final provider = context.read<ReferralProvider>();
//     final valid = provider.applyReferralCodeAtCheckout(
//       code: enteredCode,
//       purchasingUserId: currentUser.id,
//     );
//     if (valid != null) {
//       // Show Rs.25 discount applied
//     } else {
//       // Show invalid/blocked code error
//     }
//
//  3. BUSINESS UPGRADE (admin action)
//     When admin approves a business account:
//
//     await provider.upgradeToBusinessCode();
//     // This blocks QRRESQXXXXX and creates QRBIZXXXXX
//
//  4. NAVIGATE TO REFERRAL SCREEN
//     From anywhere in the app:
//
//     Navigator.push(context, MaterialPageRoute(
//       builder: (_) => const ReferralDashboardScreen(),
//     ));
//
//  5. BACKEND API REPLACEMENTS
//     In referral_provider.dart, replace these mock methods with
//     real API calls (using dio or http):
//       - _loadFromRemote()
//       - onPurchaseSuccessful()
//       - revealScratchCard()
//       - requestWithdrawal()
//
// ─────────────────────────────────────────────
