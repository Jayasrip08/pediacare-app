import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/haptics.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../models/subscription_model.dart';
import '../../providers.dart';
import '../shared/subscription_screen.dart';
import 'parent_bottom_nav.dart';

class AddChildScreen extends ConsumerStatefulWidget {
  const AddChildScreen({
    super.key,
    this.embedded = false,
    this.forceAddForm = false,
  });

  final bool embedded;
  final bool forceAddForm;

  @override
  ConsumerState<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends ConsumerState<AddChildScreen> {
  final _formKey = GlobalKey<FormState>();

  // Basic Info
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  DateTime _selectedDob = DateTime.now().subtract(const Duration(days: 365 * 2)); // Default ~2 yrs
  String _gender = 'Male';

  // Physical Vitals
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _birthWeightController = TextEditingController();

  // Clinical Profile
  String _selectedBloodGroup = 'O+';
  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  final List<String> _commonAllergies = ['None', 'Penicillin', 'Peanuts', 'Dairy / Lactose', 'Eggs', 'Dust', 'Sulfa'];
  final Set<String> _selectedAllergies = {'None'};

  final List<String> _commonConditions = ['None', 'Asthma', 'Eczema', 'Febrile Seizures', 'G6PD', 'Congenital Heart'];
  final Set<String> _selectedConditions = {'None'};

  // Healthcare & Emergency
  final _pediatricianController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _dobController.text = DateFormat('d MMM yyyy').format(_selectedDob);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _birthWeightController.dispose();
    _pediatricianController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  String get _calculatedAgeText {
    final now = DateTime.now();
    int years = now.year - _selectedDob.year;
    int months = now.month - _selectedDob.month;
    if (now.day < _selectedDob.day) {
      months--;
    }
    if (months < 0) {
      years--;
      months += 12;
    }
    if (years == 0) {
      return '$months months old';
    }
    return '$years yrs, $months mos old';
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDob = picked;
        _dobController.text = DateFormat('d MMM yyyy').format(picked);
      });
    }
  }

  void _adjustWeight(double delta) {
    double current = double.tryParse(_weightController.text.trim()) ?? 12.0;
    current = (current + delta).clamp(1.0, 70.0);
    setState(() {
      _weightController.text = current.toStringAsFixed(1);
    });
  }

  void _toggleAllergy(String allergy) {
    setState(() {
      if (allergy == 'None') {
        _selectedAllergies.clear();
        _selectedAllergies.add('None');
      } else {
        _selectedAllergies.remove('None');
        if (_selectedAllergies.contains(allergy)) {
          _selectedAllergies.remove(allergy);
          if (_selectedAllergies.isEmpty) _selectedAllergies.add('None');
        } else {
          _selectedAllergies.add(allergy);
        }
      }
    });
  }

  void _toggleCondition(String condition) {
    setState(() {
      if (condition == 'None') {
        _selectedConditions.clear();
        _selectedConditions.add('None');
      } else {
        _selectedConditions.remove('None');
        if (_selectedConditions.contains(condition)) {
          _selectedConditions.remove(condition);
          if (_selectedConditions.isEmpty) _selectedConditions.add('None');
        } else {
          _selectedConditions.add(condition);
        }
      }
    });
  }

  Future<void> _handleSave() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showToast(context, "Please enter your child's name", error: true);
      return;
    }

    final weight = double.tryParse(_weightController.text.trim()) ?? 12.0;
    final height = double.tryParse(_heightController.text.trim());
    final birthWeight = double.tryParse(_birthWeightController.text.trim());

    final allergiesStr = _selectedAllergies.join(', ');
    final conditionsStr = _selectedConditions.join(', ');
    final emergencyPhone = _emergencyPhoneController.text.trim();

    final currentChildren = ref.read(childrenProvider).valueOrNull ??
        ref.read(localChildrenProvider);
    final subTier = ref.read(subscriptionProvider).tier;
    if ((currentChildren?.length ?? 0) >= subTier.maxChildren) {
      showUpgradeSheet(
        context,
        featureName: 'Multiple Child Profiles',
        requiredTier: subTier == SubscriptionTier.basic
            ? SubscriptionTier.plus
            : SubscriptionTier.pro,
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final childId = 'child-${DateTime.now().millisecondsSinceEpoch}';
      final newChild = Child(
        id: childId,
        parentId: 'parent-1',
        name: name,
        dob: _selectedDob,
        gender: _gender.toLowerCase(),
        bloodGroup: _selectedBloodGroup,
        allergies: allergiesStr,
        weightKg: weight,
        heightCm: height,
        birthWeightKg: birthWeight,
        chronicConditions: conditionsStr,
        emergencyContact: emergencyPhone.isEmpty ? null : '${_emergencyNameController.text.trim()} ($emergencyPhone)',
        pediatrician: _pediatricianController.text.trim().isEmpty ? null : _pediatricianController.text.trim(),
        parentName: _emergencyNameController.text.trim().isNotEmpty ? _emergencyNameController.text.trim() : 'Parent',
        parentPhone: emergencyPhone.isNotEmpty ? emergencyPhone : null,
      );

      final uid = ref.read(userIdProvider);
      if (uid != null) {
        try {
          final savedChild = await ref.read(healthRepositoryProvider).addChild(
                parentId: uid,
                name: name,
                dob: _selectedDob,
                gender: _gender.toLowerCase(),
                bloodGroup: _selectedBloodGroup,
                allergies: allergiesStr,
                weightKg: weight,
                heightCm: height,
                birthWeightKg: birthWeight,
                chronicConditions: conditionsStr,
                emergencyContact: emergencyPhone,
                pediatrician: _pediatricianController.text.trim(),
              );
          ref.read(localChildrenProvider.notifier).addChild(savedChild);
          ref.read(selectedChildIdProvider.notifier).state = savedChild.id;
        } catch (e) {
          debugPrint('Error saving child to Supabase: $e');
          ref.read(localChildrenProvider.notifier).addChild(newChild);
          ref.read(selectedChildIdProvider.notifier).state = childId;
          if (mounted) {
            showToast(context, 'Note: Saved in local memory. Database error: ${e.toString().split('\n').first}');
          }
        }
      } else {
        ref.read(localChildrenProvider.notifier).addChild(newChild);
        ref.read(selectedChildIdProvider.notifier).state = childId;
        if (mounted) {
          showToast(context, 'Guest mode: Please log in to permanently save to database');
        }
      }
      ref.invalidate(childrenProvider);
      ref.invalidate(selectedChildProvider);

      if (mounted) {
        Haptics.heavy();
        showConfettiOverlay(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF0F766E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Profile created for $name! Immunization & doses calibrated.',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        );
        context.go('/parent/home');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Child> children =
        ref.watch(childrenProvider).valueOrNull ?? ref.watch(localChildrenProvider);
    final selectedId = ref.watch(selectedChildIdProvider);

    if (!widget.forceAddForm && children.isNotEmpty) {
      final activeChild = children.where((c) => c.id == selectedId).firstOrNull ??
          children.first;
      return _ChildrenHubView(
        children: children,
        activeChild: activeChild,
        embedded: widget.embedded,
      );
    }

    final isDark = AppColors.isDark(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: widget.embedded && children.isEmpty
            ? null
            : IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 20, color: Theme.of(context).colorScheme.onSurface),
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/parent/home'),
              ),
        title: Text(
          'Add Child Profile',
          style: AppText.h2.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Hero Card with 3D Illustration & Guidance
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: isDark
                        ? null
                        : const LinearGradient(
                            colors: [Color(0xFFEFF5FF), Color(0xFFE0F2FE)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    color: isDark ? AppColors.darkCard : null,
                    border: isDark ? Border.all(color: AppColors.darkLine) : null,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/add_child.png',
                        width: 90,
                        height: 90,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Child Health Profile",
                              style: AppText.h2.copyWith(fontSize: 17, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Provide clinical details to personalize vaccine schedules, growth charts, and medication dosages.',
                              style: AppText.muted.copyWith(fontSize: 12, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ==========================================
                // SECTION 1: BASIC INFORMATION
                // ==========================================
                _buildSectionHeader('1. Basic Information', Icons.person_rounded, AppColors.primary),
                const SizedBox(height: 12),

                // Child's Full Name
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: "Child's Full Name *",
                    hintText: 'e.g. Diya Sharma',
                    prefixIcon: const Icon(Icons.badge_outlined, color: AppColors.primary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? "Enter child's full name" : null,
                ),
                const SizedBox(height: 14),

                // Date of Birth & Live Age Display
                GestureDetector(
                  onTap: _selectDate,
                  child: AbsorbPointer(
                    child: TextFormField(
                      controller: _dobController,
                      decoration: InputDecoration(
                        labelText: 'Date of Birth *',
                        prefixIcon: const Icon(Icons.cake_outlined, color: AppColors.primary),
                        suffixIcon: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          margin: const EdgeInsets.only(right: 8),
                          child: Text(
                            _calculatedAgeText,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Gender Selection
                Row(
                  children: [
                    Expanded(
                      child: _buildGenderChoice('Male', 'Boy 👦', Icons.male_rounded),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildGenderChoice('Female', 'Girl 👧', Icons.female_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 26),

                // ==========================================
                // SECTION 2: GROWTH & PHYSICAL VITALS
                // ==========================================
                _buildSectionHeader('2. Physical Vitals & Growth', Icons.monitor_weight_outlined, const Color(0xFF0F766E)),
                const SizedBox(height: 6),
                Text(
                  'Critical for pediatric dose calculations and WHO growth charts.',
                  style: AppText.muted.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 12),

                // Current Weight with Stepper
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Current Weight (kg) *', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                              SizedBox(height: 2),
                              Text('Calibrates syrup mL doses', style: TextStyle(color: AppColors.muted, fontSize: 11.5)),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton.filledTonal(
                                icon: const Icon(Icons.remove, size: 18),
                                onPressed: () => _adjustWeight(-0.5),
                              ),
                              SizedBox(
                                width: 70,
                                child: TextFormField(
                                  controller: _weightController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  textAlign: TextAlign.center,
                                  style: AppText.h3.copyWith(fontWeight: FontWeight.w800, color: AppColors.primary),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    border: InputBorder.none,
                                    suffixText: 'kg',
                                    suffixStyle: TextStyle(fontSize: 12, color: AppColors.muted),
                                  ),
                                ),
                              ),
                              IconButton.filledTonal(
                                icon: const Icon(Icons.add, size: 18),
                                onPressed: () => _adjustWeight(0.5),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Height & Birth Weight
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _heightController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Height (cm)',
                          hintText: 'e.g. 92.5',
                          prefixIcon: const Icon(Icons.height_rounded, color: AppColors.primary),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _birthWeightController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Birth Weight',
                          hintText: 'e.g. 3.2 kg',
                          prefixIcon: const Icon(Icons.child_care_rounded, color: AppColors.primary),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),

                // ==========================================
                // SECTION 3: CLINICAL & MEDICAL PROFILE
                // ==========================================
                _buildSectionHeader('3. Clinical & Medical Profile', Icons.medical_services_outlined, const Color(0xFFDC2626)),
                const SizedBox(height: 12),

                // Blood Group Chips
                const Text('Blood Group *', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _bloodGroups.map((bg) {
                    final isSelected = _selectedBloodGroup == bg;
                    return ChoiceChip(
                      selected: isSelected,
                      label: Text(bg),
                      selectedColor: const Color(0xFFFEE2E2),
                      backgroundColor: const Color(0xFFF8FAFC),
                      labelStyle: TextStyle(
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? const Color(0xFFDC2626) : Theme.of(context).colorScheme.onSurface,
                        fontSize: 13,
                      ),
                      onSelected: (_) => setState(() => _selectedBloodGroup = bg),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Known Allergies
                const Text('Known Drug / Food Allergies', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _commonAllergies.map((allergy) {
                    final isSelected = _selectedAllergies.contains(allergy);
                    return FilterChip(
                      selected: isSelected,
                      label: Text(allergy),
                      selectedColor: const Color(0xFFFEF3C7),
                      backgroundColor: const Color(0xFFF8FAFC),
                      labelStyle: TextStyle(
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? const Color(0xFFB45309) : Theme.of(context).colorScheme.onSurface,
                        fontSize: 12.5,
                      ),
                      onSelected: (_) => _toggleAllergy(allergy),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Chronic Conditions
                const Text('Chronic Pediatric Conditions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _commonConditions.map((cond) {
                    final isSelected = _selectedConditions.contains(cond);
                    return FilterChip(
                      selected: isSelected,
                      label: Text(cond),
                      selectedColor: AppColors.lavender,
                      backgroundColor: const Color(0xFFF8FAFC),
                      labelStyle: TextStyle(
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? AppColors.primary : Theme.of(context).colorScheme.onSurface,
                        fontSize: 12.5,
                      ),
                      onSelected: (_) => _toggleCondition(cond),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 26),

                // ==========================================
                // SECTION 4: PRIMARY PEDIATRICIAN & EMERGENCY
                // ==========================================
                _buildSectionHeader('4. Doctor & Emergency Contact', Icons.emergency_share_outlined, const Color(0xFF8B5CF6)),
                const SizedBox(height: 12),

                // Primary Pediatrician
                TextFormField(
                  controller: _pediatricianController,
                  decoration: InputDecoration(
                    labelText: 'Primary Pediatrician / Clinic',
                    hintText: 'e.g., Dr. Pediatrician • Children Clinic',
                    prefixIcon: const Icon(Icons.local_hospital_outlined, color: AppColors.primary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
                const SizedBox(height: 12),

                // Emergency Contact Name & Phone
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _emergencyNameController,
                        decoration: InputDecoration(
                          labelText: 'Emergency Contact',
                          hintText: 'e.g. Father (Bala)',
                          prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.primary),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _emergencyPhoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          hintText: '+91 98765 43210',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Save Profile Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: _saving ? null : _handleSave,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                          )
                        : const Text(
                            'Save Child Profile & Calibrate',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar:
          widget.embedded ? null : const ParentBottomNav(currentIndex: 2),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 8),
        Text(title, style: AppText.h3.copyWith(fontWeight: FontWeight.w800, fontSize: 16)),
      ],
    );
  }

  Widget _buildGenderChoice(String value, String label, IconData icon) {
    final isSelected = _gender == value;
    final isDark = AppColors.isDark(context);
    return InkWell(
      onTap: () => setState(() => _gender = value),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.primary.withValues(alpha: 0.2) : AppColors.primarySoft)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? AppColors.primary : Theme.of(context).dividerColor,
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : AppColors.muted, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? AppColors.primary : Theme.of(context).colorScheme.onSurface,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// CHILDREN HEALTH HUB VIEW (When children are already added)
// ============================================================================
class _ChildrenHubView extends ConsumerWidget {
  const _ChildrenHubView({
    required this.children,
    required this.activeChild,
    required this.embedded,
  });

  final List<Child> children;
  final Child activeChild;
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final rxAsync = ref.watch(prescriptionsProvider(activeChild.id));
    final prescriptions = rxAsync.valueOrNull ?? const <Prescription>[];
    final bmi = (activeChild.weightKg != null &&
            activeChild.heightCm != null &&
            activeChild.heightCm! > 0)
        ? activeChild.weightKg! /
            ((activeChild.heightCm! / 100) * (activeChild.heightCm! / 100))
        : null;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Children & Medications'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/parent/child/add'),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add Child', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // 1. Switch Between Children (when 1 or multiple)
          SizedBox(
            height: 62,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: children.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                if (idx == children.length) {
                  return InkWell(
                    onTap: () => context.push('/parent/child/add'),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person_add_alt_1_rounded,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text(
                            'New Child',
                            style: AppText.bodyBold.copyWith(
                              fontSize: 12.5,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final c = children[idx];
                final isSelected = c.id == activeChild.id;
                return InkWell(
                  onTap: () {
                    Haptics.selection();
                    ref.read(selectedChildIdProvider.notifier).state = c.id;
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? AppColors.darkCard : Colors.white),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : (isDark ? AppColors.darkLine : AppColors.line),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: isSelected
                              ? Colors.white.withValues(alpha: 0.22)
                              : AppColors.primarySoft,
                          child: Text(
                            c.name.isNotEmpty ? c.name[0].toUpperCase() : 'C',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isSelected ? Colors.white : AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.name,
                              style: AppText.bodyBold.copyWith(
                                fontSize: 13,
                                color: isSelected
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              c.age,
                              style: AppText.small.copyWith(
                                fontSize: 11,
                                color: isSelected ? Colors.white70 : AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // 2. Active Child Summary & Vitals Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        'assets/images/avatar_child.png',
                        width: 54,
                        height: 54,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  activeChild.name,
                                  style: AppText.h2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (activeChild.bloodGroup != null) ...[
                                const SizedBox(width: 8),
                                StatusPill(activeChild.bloodGroup!, tone: Tone.info),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${activeChild.age} • ${activeChild.gender[0].toUpperCase()}${activeChild.gender.substring(1)} • Born ${fmtDate(activeChild.dob)}',
                            style: AppText.small,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        label: 'Weight',
                        value: activeChild.weightKg != null
                            ? '${numFmt(activeChild.weightKg!)} kg'
                            : 'Not set',
                        icon: Icons.monitor_weight_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetricTile(
                        label: 'Height',
                        value: activeChild.heightCm != null
                            ? '${numFmt(activeChild.heightCm!)} cm'
                            : 'Not set',
                        icon: Icons.height_rounded,
                        color: AppColors.mint,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetricTile(
                        label: 'BMI',
                        value: bmi != null ? bmi.toStringAsFixed(1) : '—',
                        icon: Icons.speed_rounded,
                        color: AppColors.purple,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3. Current Medications & Prescriptions
          SectionHeader(
            'Current Medications (${prescriptions.fold<int>(0, (sum, rx) => sum + rx.items.length)})',
            action: 'Med Tracker',
            onAction: () => context.push('/parent/med-tracker'),
          ),
          if (prescriptions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  const IconBadge(
                    icon: Icons.medication_outlined,
                    color: AppColors.muted,
                    size: 40,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('No active prescriptions', style: AppText.bodyBold),
                        const SizedBox(height: 2),
                        Text(
                          'Prescriptions sent by ${activeChild.name}\'s pediatrician will appear here automatically.',
                          style: AppText.small,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            for (final rx in prescriptions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () => context.push('/prescription/${rx.id}'),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const IconBadge(
                              icon: Icons.medication_liquid_rounded,
                              color: AppColors.primary,
                              size: 38,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rx.diagnosis?.isNotEmpty == true
                                        ? rx.diagnosis!
                                        : 'Pediatric Prescription',
                                    style: AppText.h3,
                                  ),
                                  Text(
                                    '${rx.doctorName ?? 'Pediatrician'} • ${fmtDate(rx.createdAt)}',
                                    style: AppText.small,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.picture_as_pdf_outlined,
                                size: 18, color: AppColors.primary),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final item in rx.items)
                          Padding(
                            padding: const EdgeInsets.only(left: 48, bottom: 4),
                            child: Text(
                              '• ${item.name} — ${item.doseLabel} (${item.scheduleLabel})',
                              style: AppText.small.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                        const SizedBox(height: 6),
                        const Divider(),
                      ],
                    ),
                  ),
                ),
              ),
          const SizedBox(height: 10),

          // 4. Clinical & Emergency Details (clean open rows, no enclosing card)
          const SectionHeader('Medical & Emergency Details'),
          InfoRow('Allergies', activeChild.allergies ?? 'None recorded'),
          InfoRow('Conditions', activeChild.chronicConditions ?? 'None'),
          if (activeChild.birthWeightKg != null)
            InfoRow('Birth Weight', '${numFmt(activeChild.birthWeightKg!)} kg'),
          InfoRow('Pediatrician', activeChild.pediatrician ?? 'Not assigned'),
          InfoRow('Emergency', activeChild.emergencyContact ?? 'Not set'),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 14),

          // 5. Quick Care Links for this Child
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Vaccines',
                  icon: Icons.vaccines_outlined,
                  kind: AppButtonKind.outline,
                  height: 46,
                  onPressed: () => context.push('/parent/vaccines'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'Growth Chart',
                  icon: Icons.show_chart_rounded,
                  kind: AppButtonKind.outline,
                  height: 46,
                  onPressed: () => context.push('/parent/growth'),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: embedded ? null : const ParentBottomNav(currentIndex: 2),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(label, style: AppText.small.copyWith(fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppText.bodyBold.copyWith(fontSize: 13.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
