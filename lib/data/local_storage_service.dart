import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../models/subscription_model.dart';

/// Persists PediaCare session state, profiles, clinics, appointments,
/// prescriptions, and medical records locally via [SharedPreferences].
class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  SharedPreferences? _prefs;

  static const _kChildren = 'pediacare_children';
  static const _kSelectedChild = 'pediacare_selected_child';
  static const _kUserRole = 'pediacare_user_role';
  static const _kDoctors = 'pediacare_doctors';
  static const _kActiveDoctor = 'pediacare_active_doctor';
  static const _kClinics = 'pediacare_clinics';
  static const _kDoctorPatients = 'pediacare_doctor_patients';
  static const _kAppointments = 'pediacare_appointments';
  static const _kPrescriptions = 'pediacare_prescriptions';
  static const _kRecords = 'pediacare_records';
  static const _kThemeMode = 'pediacare_theme_mode';
  static const _kSubscription = 'pediacare_subscription';

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // -------------------------------------------------------------------------
  // Children
  // -------------------------------------------------------------------------
  List<Child> loadChildren() {
    final raw = _prefs?.getString(_kChildren);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Child.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveChildren(List<Child> children) async {
    final encoded = jsonEncode(children.map((c) => c.toJson()).toList());
    await _prefs?.setString(_kChildren, encoded);
  }

  String? loadSelectedChildId() => _prefs?.getString(_kSelectedChild);

  Future<void> saveSelectedChildId(String? id) async {
    if (id == null) {
      await _prefs?.remove(_kSelectedChild);
    } else {
      await _prefs?.setString(_kSelectedChild, id);
    }
  }

  // -------------------------------------------------------------------------
  // Role & Doctor Session
  // -------------------------------------------------------------------------
  UserRole? loadUserRole() {
    final raw = _prefs?.getString(_kUserRole);
    if (raw == 'doctor') return UserRole.doctor;
    if (raw == 'parent') return UserRole.parent;
    return null;
  }

  Future<void> saveUserRole(UserRole? role) async {
    if (role == null) {
      await _prefs?.remove(_kUserRole);
    } else {
      await _prefs?.setString(
        _kUserRole,
        role == UserRole.doctor ? 'doctor' : 'parent',
      );
    }
  }

  static const _testClinic = Clinic(
    id: 'clinic_horizon_test',
    doctorId: '11111111-1111-4111-8111-000000000101',
    name: 'PediaCare Horizon Test Clinic',
    joinCode: 'HORIZON1',
    address: '42 Anna Salai, Teynampet, Chennai',
    phone: '+91 44 2815 4400',
    openTime: '09:00',
    closeTime: '18:00',
    slotMinutes: 15,
    department: ClinicDepartment.pediatrics,
    availableDepartments: [ClinicDepartment.pediatrics],
  );

  static const _defaultTestDoctors = <DoctorAccount>[
    DoctorAccount(
      id: '11111111-1111-4111-8111-000000000101',
      name: 'Dr. Aarav Menon',
      email: 'dr.aarav@pediacare.app',
      pin: 'Pedia@Doctor1',
      specialty: 'Pediatrics',
      regNo: 'TNMC-2024-101',
      phone: '+91 98401 11001',
      clinicId: 'clinic_horizon_test',
    ),
    DoctorAccount(
      id: '11111111-1111-4111-8111-000000000102',
      name: 'Dr. Priya Nair',
      email: 'dr.priya@pediacare.app',
      pin: 'Pedia@Doctor2',
      specialty: 'Neonatology',
      regNo: 'TNMC-2024-102',
      phone: '+91 98401 11002',
      clinicId: 'clinic_horizon_test',
    ),
    DoctorAccount(
      id: '11111111-1111-4111-8111-000000000103',
      name: 'Dr. Vikram Rao',
      email: 'dr.vikram@pediacare.app',
      pin: 'Pedia@Doctor3',
      specialty: 'Pediatric Pulmonology',
      regNo: 'TNMC-2024-103',
      phone: '+91 98401 11003',
      clinicId: 'clinic_horizon_test',
    ),
  ];

  List<DoctorAccount> loadDoctors() {
    final raw = _prefs?.getString(_kDoctors);
    if (raw == null || raw.isEmpty) return _defaultTestDoctors;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list
          .map((e) => DoctorAccount.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final existingIds = {for (final d in parsed) d.id};
      final existingEmails = {for (final d in parsed) d.email.toLowerCase()};
      return [
        ...parsed,
        for (final d in _defaultTestDoctors)
          if (!existingIds.contains(d.id) &&
              !existingEmails.contains(d.email.toLowerCase()))
            d,
      ];
    } catch (_) {
      return _defaultTestDoctors;
    }
  }

  Future<void> saveDoctors(List<DoctorAccount> doctors) async {
    final encoded = jsonEncode(doctors.map((d) => d.toJson()).toList());
    await _prefs?.setString(_kDoctors, encoded);
  }

  String loadActiveDoctorId() => _prefs?.getString(_kActiveDoctor) ?? '';

  Future<void> saveActiveDoctorId(String id) async {
    if (id.isEmpty) {
      await _prefs?.remove(_kActiveDoctor);
    } else {
      await _prefs?.setString(_kActiveDoctor, id);
    }
  }

  // -------------------------------------------------------------------------
  // Clinics
  // -------------------------------------------------------------------------
  Map<String, Clinic> loadClinics() {
    final defaults = <String, Clinic>{
      for (final d in _defaultTestDoctors) d.id: _testClinic,
    };
    final raw = _prefs?.getString(_kClinics);
    if (raw == null || raw.isEmpty) return defaults;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final parsed = map.map(
        (k, v) => MapEntry(k, Clinic.fromJson(Map<String, dynamic>.from(v as Map))),
      );
      return {...defaults, ...parsed};
    } catch (_) {
      return defaults;
    }
  }

  Future<void> saveClinics(Map<String, Clinic> clinics) async {
    final encoded = jsonEncode(clinics.map((k, v) => MapEntry(k, v.toJson())));
    await _prefs?.setString(_kClinics, encoded);
  }

  // -------------------------------------------------------------------------
  // Doctor Patients
  // -------------------------------------------------------------------------
  Map<String, List<DoctorPatient>> loadDoctorPatients() {
    final raw = _prefs?.getString(_kDoctorPatients);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map((k, v) {
        final items = (v as List<dynamic>)
            .map((e) => DoctorPatient.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        return MapEntry(k, items);
      });
    } catch (_) {
      return const {};
    }
  }

  Future<void> saveDoctorPatients(Map<String, List<DoctorPatient>> map) async {
    final encoded = jsonEncode(
      map.map((k, v) => MapEntry(k, v.map((p) => p.toJson()).toList())),
    );
    await _prefs?.setString(_kDoctorPatients, encoded);
  }

  // -------------------------------------------------------------------------
  // Appointments
  // -------------------------------------------------------------------------
  List<Appointment> loadAppointments() {
    final raw = _prefs?.getString(_kAppointments);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Appointment.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveAppointments(List<Appointment> appts) async {
    final encoded = jsonEncode(appts.map((a) => a.toJson()).toList());
    await _prefs?.setString(_kAppointments, encoded);
  }

  // -------------------------------------------------------------------------
  // Prescriptions
  // -------------------------------------------------------------------------
  List<Prescription> loadPrescriptions() {
    final raw = _prefs?.getString(_kPrescriptions);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Prescription.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> savePrescriptions(List<Prescription> items) async {
    final encoded = jsonEncode(items.map((p) => p.toJson()).toList());
    await _prefs?.setString(_kPrescriptions, encoded);
  }

  // -------------------------------------------------------------------------
  // Medical Records
  // -------------------------------------------------------------------------
  List<MedicalRecord> loadRecords() {
    final raw = _prefs?.getString(_kRecords);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => MedicalRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveRecords(List<MedicalRecord> records) async {
    final encoded = jsonEncode(records.map((r) => r.toJson()).toList());
    await _prefs?.setString(_kRecords, encoded);
  }

  // -------------------------------------------------------------------------
  // Theme Mode (Light / Dark)
  // -------------------------------------------------------------------------
  ThemeMode loadThemeMode() {
    final raw = _prefs?.getString(_kThemeMode);
    if (raw == 'dark') return ThemeMode.dark;
    return ThemeMode.light;
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs?.setString(
      _kThemeMode,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  // -------------------------------------------------------------------------
  // SaaS Subscription
  // -------------------------------------------------------------------------
  SubscriptionState loadSubscription() {
    final raw = _prefs?.getString(_kSubscription);
    if (raw != null && raw.isNotEmpty) {
      try {
        return SubscriptionState.fromJson(
          Map<String, dynamic>.from(jsonDecode(raw) as Map),
        );
      } catch (_) {}
    }
    final initial = SubscriptionState(
      tier: SubscriptionTier.basic,
      trialStartedAt: DateTime.now(),
      nextBillingDate: DateTime.now().add(const Duration(days: 30)),
    );
    saveSubscription(initial);
    return initial;
  }

  Future<void> saveSubscription(SubscriptionState state) async {
    await _prefs?.setString(_kSubscription, jsonEncode(state.toJson()));
  }
}
