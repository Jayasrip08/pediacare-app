import 'package:flutter/material.dart';

enum SubscriptionTier {
  basic,
  plus,
  pro;

  String get key => name;

  String get displayName => switch (this) {
        SubscriptionTier.basic => 'Basic',
        SubscriptionTier.plus => 'Plus',
        SubscriptionTier.pro => 'Pro',
      };

  String get badgeLabel => switch (this) {
        SubscriptionTier.basic => 'BASIC',
        SubscriptionTier.plus => 'PLUS',
        SubscriptionTier.pro => 'PRO',
      };

  String get tagline => switch (this) {
        SubscriptionTier.basic => 'Essential Care • 1st Month Free',
        SubscriptionTier.plus => 'Growing Family & Solo Clinic',
        SubscriptionTier.pro => 'Unlimited Family & Full Clinic Suite',
      };

  int get monthlyPriceInr => switch (this) {
        SubscriptionTier.basic => 200,
        SubscriptionTier.plus => 500,
        SubscriptionTier.pro => 999,
      };

  int get maxChildren => switch (this) {
        SubscriptionTier.basic => 1,
        SubscriptionTier.plus => 3,
        SubscriptionTier.pro => 999,
      };

  int get maxRecords => switch (this) {
        SubscriptionTier.basic => 5,
        SubscriptionTier.plus => 50,
        SubscriptionTier.pro => 9999,
      };

  int get maxMonthlyPatients => switch (this) {
        SubscriptionTier.basic => 15,
        SubscriptionTier.plus => 100,
        SubscriptionTier.pro => 9999,
      };

  bool get hasSmartReminders => this != SubscriptionTier.basic;
  bool get hasCustomRxBranding => this != SubscriptionTier.basic;
  bool get hasOpdAnalytics => this == SubscriptionTier.pro;
  bool get hasMultiDepartment => this == SubscriptionTier.pro;

  Color get accentColor => switch (this) {
        SubscriptionTier.basic => const Color(0xFF4F46E5),
        SubscriptionTier.plus => const Color(0xFF0D9488),
        SubscriptionTier.pro => const Color(0xFFD97706),
      };

  List<Color> get gradientColors => switch (this) {
        SubscriptionTier.basic => const [Color(0xFF4F46E5), Color(0xFF2563EB)],
        SubscriptionTier.plus => const [Color(0xFF0D9488), Color(0xFF10B981)],
        SubscriptionTier.pro => const [Color(0xFFF59E0B), Color(0xFF4F46E5)],
      };

  List<String> get features => switch (this) {
        SubscriptionTier.basic => const [
            'First 30 days completely FREE, then ₹200/mo',
            '1 child profile & up to 5 medical record uploads',
            'Vaccine schedule & WHO growth charts',
            'Doctor: up to 15 patients/month + Dose Calculator',
          ],
        SubscriptionTier.plus => const [
            'Up to 3 child profiles & 50 record uploads',
            'Medication tracker, milestones & smart reminders',
            'Doctor: up to 100 patients/month + Lab Referrals',
            'Custom clinic Rx header & digital signature',
            'Exclusive Teal PediaCare Plus app logo & icon',
          ],
        SubscriptionTier.pro => const [
            'Unlimited child profiles & medical record uploads',
            'Symptom checker & priority doctor chat',
            'Doctor: unlimited OPD queue & OPD Analytics',
            'All 6 specialty departments (Dental, Derma, ANC, Eye, Psych)',
            'Exclusive Gold-Indigo PediaCare Pro app logo & icon',
          ],
      };

  static SubscriptionTier fromKey(String? raw) {
    return SubscriptionTier.values.firstWhere(
      (t) => t.name == raw,
      orElse: () => SubscriptionTier.basic,
    );
  }
}

class SubscriptionState {
  const SubscriptionState({
    required this.tier,
    required this.trialStartedAt,
    this.billingStartedAt,
    this.nextBillingDate,
  });

  final SubscriptionTier tier;
  final DateTime trialStartedAt;
  final DateTime? billingStartedAt;
  final DateTime? nextBillingDate;

  static const int basicTrialDays = 30;

  int get daysSinceTrialStart =>
      DateTime.now().difference(trialStartedAt).inDays.clamp(0, 9999);

  int get trialDaysRemaining =>
      (basicTrialDays - daysSinceTrialStart).clamp(0, basicTrialDays);

  bool get isBasicFreeTrialActive =>
      tier == SubscriptionTier.basic && trialDaysRemaining > 0;

  bool get isBasicPaidActive =>
      tier == SubscriptionTier.basic && trialDaysRemaining == 0;

  String get statusSummary {
    if (isBasicFreeTrialActive) {
      return 'Free Month Active • $trialDaysRemaining days left (then ₹200/mo)';
    }
    return '₹${tier.monthlyPriceInr}/month • Active';
  }

  SubscriptionState copyWith({
    SubscriptionTier? tier,
    DateTime? trialStartedAt,
    DateTime? billingStartedAt,
    DateTime? nextBillingDate,
  }) {
    return SubscriptionState(
      tier: tier ?? this.tier,
      trialStartedAt: trialStartedAt ?? this.trialStartedAt,
      billingStartedAt: billingStartedAt ?? this.billingStartedAt,
      nextBillingDate: nextBillingDate ?? this.nextBillingDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'tier': tier.key,
        'trialStartedAt': trialStartedAt.toIso8601String(),
        'billingStartedAt': billingStartedAt?.toIso8601String(),
        'nextBillingDate': nextBillingDate?.toIso8601String(),
      };

  factory SubscriptionState.fromJson(Map<String, dynamic> json) {
    return SubscriptionState(
      tier: SubscriptionTier.fromKey(json['tier'] as String?),
      trialStartedAt: DateTime.tryParse(json['trialStartedAt'] as String? ?? '') ??
          DateTime.now(),
      billingStartedAt:
          DateTime.tryParse(json['billingStartedAt'] as String? ?? ''),
      nextBillingDate:
          DateTime.tryParse(json['nextBillingDate'] as String? ?? ''),
    );
  }
}
