import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config.dart';
import '../models/models.dart';

class AuthRepository {
  AuthRepository(this._c);
  final SupabaseClient _c;

  Future<void> sendOtp(String phone) => _c.auth.signInWithOtp(phone: phone);

  Future<AuthResponse> verifyOtp(String phone, String token) =>
      _c.auth.verifyOTP(phone: phone, token: token, type: OtpType.sms);

  Future<AuthResponse> signInWithEmail(String email, String password) =>
      _c.auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> signUpWithEmail(
    String email,
    String password, {
    Map<String, dynamic>? data,
  }) =>
      _c.auth.signUp(email: email, password: password, data: data);

  Future<ResendResponse> resendSignupConfirmation(String email) =>
      _c.auth.resend(type: OtpType.signup, email: email);

  Future<AuthResponse> signInWithGoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn(
      clientId: kIsWeb ? AppConfig.googleWebClientId : null,
      serverClientId: AppConfig.googleWebClientId,
    );
    // Clear cached Google session + Play Services grant so the account picker always prompts
    try {
      await googleSignIn.signOut();
    } catch (_) {}
    try {
      await googleSignIn.disconnect();
    } catch (_) {}
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw Exception('Google sign-in was cancelled');
    }
    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;
    final accessToken = googleAuth.accessToken;

    if (idToken == null) {
      throw Exception('No Google ID Token found');
    }

    final res = await _c.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );

    if (res.user != null) {
      final p = await fetchProfile(res.user!.id);
      if (p == null) {
        await createParentProfile(
          uid: res.user!.id,
          fullName: googleUser.displayName ?? 'Parent',
        );
      }
    }

    return res;
  }

  Future<bool> signInWithApple() =>
      _c.auth.signInWithOAuth(OAuthProvider.apple);

  Future<void> signOut() async {
    try {
      await GoogleSignIn(
        clientId: kIsWeb ? AppConfig.googleWebClientId : null,
        serverClientId: AppConfig.googleWebClientId,
      ).signOut();
    } catch (_) {}
    await _c.auth.signOut();
  }

  Future<Profile?> fetchProfile(String uid) async {
    final row = await _c.from('profiles').select().eq('id', uid).maybeSingle();
    return row == null ? null : Profile.fromJson(row);
  }

  Future<void> createParentProfile({required String uid, required String fullName}) async {
    final cleanName = fullName.trim().isEmpty ? 'Parent' : fullName.trim();
    final safeName = cleanName.length < 2 ? '$cleanName.' : cleanName;
    await _c.from('profiles').upsert({
      'id': uid,
      'role': 'parent',
      'full_name': safeName,
      'phone': _c.auth.currentUser?.phone,
    });
  }

  Future<void> createDoctorProfile({
    required String uid,
    required String fullName,
    required String clinicName,
    required String clinicAddress,
    required String clinicPhone,
    required String openTime,
    required String closeTime,
    required int slotMinutes,
    ClinicDepartment department = ClinicDepartment.pediatrics,
  }) async {
    final cleanName = fullName.trim().isEmpty ? 'Doctor' : fullName.trim();
    final safeName = cleanName.length < 2 ? '$cleanName.' : cleanName;
    await _c.from('profiles').upsert({
      'id': uid,
      'role': 'doctor',
      'full_name': safeName,
      'phone': _c.auth.currentUser?.phone,
    });
    final cleanClinicName = clinicName.trim().isEmpty ? 'Care Clinic' : clinicName.trim();
    await _c.from('clinics').upsert({
      'doctor_id': uid,
      'name': cleanClinicName,
      'address': clinicAddress.trim().isEmpty ? null : clinicAddress.trim(),
      'phone': clinicPhone.trim().isEmpty ? null : clinicPhone.trim(),
      'open_time': openTime,
      'close_time': closeTime,
      'slot_minutes': slotMinutes,
      'department': department.key,
    }, onConflict: 'doctor_id');
  }
}
