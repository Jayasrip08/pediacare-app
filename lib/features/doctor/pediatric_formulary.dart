import '../../core/utils.dart';
import '../../models/models.dart';
import 'dose_calculator.dart';

/// Formulation category helpers for pediatric prescribing.
enum DrugCategory {
  all('All'),
  syrup('Syrups & Drops'),
  tablet('Tablets'),
  other('Sachets & Others');

  const DrugCategory(this.label);
  final String label;
}

bool isTabletForm(String form) {
  final f = form.toLowerCase();
  return f.contains('tab') || f.contains('cap');
}

bool isSachetOrOtherForm(String form) {
  final f = form.toLowerCase();
  return f.contains('sachet') || f.contains('powder') || f.contains('inhaler');
}

DrugCategory categoryOfForm(String form) {
  if (isTabletForm(form)) return DrugCategory.tablet;
  if (isSachetOrOtherForm(form)) return DrugCategory.other;
  return DrugCategory.syrup;
}

/// Built-in clinically structured pediatric formulary covering syrups,
/// oral drops, chewable/dispersible/standard tablets, and ORS sachets.
const List<DrugFormulary> defaultPediatricFormulary = [
  // --- Antipyretics & Analgesics ---
  DrugFormulary(
    id: 101,
    name: 'Paracetamol',
    form: 'Drops 100 mg/mL',
    strengthMg: 100,
    strengthMl: 1,
    mgPerKgPerDose: 15,
    dosesPerDay: 4,
    maxMgPerKgPerDay: 60,
    maxSingleDoseMg: 500,
    minAgeMonths: 0,
    defaultDurationDays: 3,
    instructions: 'Give every 6 hours if fever > 100.4 F (max 4 doses/day)',
    reviewed: true,
  ),
  DrugFormulary(
    id: 102,
    name: 'Paracetamol',
    form: 'Syrup 120 mg/5 mL',
    strengthMg: 120,
    strengthMl: 5,
    mgPerKgPerDose: 15,
    dosesPerDay: 4,
    maxMgPerKgPerDay: 60,
    maxSingleDoseMg: 500,
    minAgeMonths: 2,
    defaultDurationDays: 3,
    instructions: 'Shake well. Give every 6 hours if fever > 100.4 F',
    reviewed: true,
  ),
  DrugFormulary(
    id: 103,
    name: 'Paracetamol',
    form: 'Suspension 250 mg/5 mL',
    strengthMg: 250,
    strengthMl: 5,
    mgPerKgPerDose: 15,
    dosesPerDay: 4,
    maxMgPerKgPerDay: 60,
    maxSingleDoseMg: 500,
    minAgeMonths: 12,
    defaultDurationDays: 3,
    instructions: 'Shake well. Give every 6 hours as needed for fever',
    reviewed: true,
  ),
  DrugFormulary(
    id: 104,
    name: 'Paracetamol',
    form: 'Tablet 500 mg',
    strengthMg: 500,
    strengthMl: 1,
    mgPerKgPerDose: 15,
    dosesPerDay: 4,
    maxMgPerKgPerDay: 60,
    maxSingleDoseMg: 500,
    minAgeMonths: 60,
    defaultDurationDays: 3,
    instructions: 'Take after food with water every 6 hours PRN fever',
    reviewed: true,
  ),
  DrugFormulary(
    id: 105,
    name: 'Ibuprofen',
    form: 'Suspension 100 mg/5 mL',
    strengthMg: 100,
    strengthMl: 5,
    mgPerKgPerDose: 10,
    dosesPerDay: 3,
    maxMgPerKgPerDay: 30,
    maxSingleDoseMg: 400,
    minAgeMonths: 6,
    defaultDurationDays: 3,
    instructions: 'Give after food. Avoid if child is dehydrated',
    reviewed: true,
  ),
  DrugFormulary(
    id: 106,
    name: 'Ibuprofen',
    form: 'Tablet 200 mg',
    strengthMg: 200,
    strengthMl: 1,
    mgPerKgPerDose: 10,
    dosesPerDay: 3,
    maxMgPerKgPerDay: 30,
    maxSingleDoseMg: 400,
    minAgeMonths: 72,
    defaultDurationDays: 3,
    instructions: 'Take after meals with water',
    reviewed: true,
  ),

  // --- Antibiotics ---
  DrugFormulary(
    id: 201,
    name: 'Amoxicillin',
    form: 'Suspension 125 mg/5 mL',
    strengthMg: 125,
    strengthMl: 5,
    mgPerKgPerDose: 15,
    dosesPerDay: 3,
    maxMgPerKgPerDay: 90,
    maxSingleDoseMg: 500,
    minAgeMonths: 1,
    defaultDurationDays: 5,
    instructions: 'Complete full 5-day course. Store reconstituted bottle in fridge',
    reviewed: true,
  ),
  DrugFormulary(
    id: 202,
    name: 'Amoxicillin',
    form: 'Suspension 250 mg/5 mL',
    strengthMg: 250,
    strengthMl: 5,
    mgPerKgPerDose: 15,
    dosesPerDay: 3,
    maxMgPerKgPerDay: 90,
    maxSingleDoseMg: 500,
    minAgeMonths: 6,
    defaultDurationDays: 5,
    instructions: 'Complete full 5-day course every 8 hours',
    reviewed: true,
  ),
  DrugFormulary(
    id: 203,
    name: 'Amoxicillin-Clavulanate',
    form: 'Suspension 228.5 mg/5 mL',
    strengthMg: 200,
    strengthMl: 5,
    mgPerKgPerDose: 15,
    dosesPerDay: 2,
    maxMgPerKgPerDay: 45,
    maxSingleDoseMg: 875,
    minAgeMonths: 3,
    defaultDurationDays: 5,
    instructions: 'Give every 12 hours at the start of a meal',
    reviewed: true,
  ),
  DrugFormulary(
    id: 204,
    name: 'Amoxicillin-Clavulanate',
    form: 'Tablet 375 mg',
    strengthMg: 250,
    strengthMl: 1,
    mgPerKgPerDose: 15,
    dosesPerDay: 2,
    maxMgPerKgPerDay: 45,
    maxSingleDoseMg: 500,
    minAgeMonths: 72,
    defaultDurationDays: 5,
    instructions: 'Swallow whole after food every 12 hours',
    reviewed: true,
  ),
  DrugFormulary(
    id: 205,
    name: 'Azithromycin',
    form: 'Suspension 200 mg/5 mL',
    strengthMg: 200,
    strengthMl: 5,
    mgPerKgPerDose: 10,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 10,
    maxSingleDoseMg: 500,
    minAgeMonths: 6,
    defaultDurationDays: 3,
    instructions: 'Once daily at the same time each day for 3 days',
    reviewed: true,
  ),
  DrugFormulary(
    id: 206,
    name: 'Azithromycin',
    form: 'Tablet 250 mg',
    strengthMg: 250,
    strengthMl: 1,
    mgPerKgPerDose: 10,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 10,
    maxSingleDoseMg: 500,
    minAgeMonths: 72,
    defaultDurationDays: 3,
    instructions: 'Once daily for 3 days',
    reviewed: true,
  ),
  DrugFormulary(
    id: 207,
    name: 'Cefixime',
    form: 'Suspension 100 mg/5 mL',
    strengthMg: 100,
    strengthMl: 5,
    mgPerKgPerDose: 4,
    dosesPerDay: 2,
    maxMgPerKgPerDay: 10,
    maxSingleDoseMg: 200,
    minAgeMonths: 6,
    defaultDurationDays: 5,
    instructions: 'Give every 12 hours for 5 days',
    reviewed: true,
  ),
  DrugFormulary(
    id: 208,
    name: 'Cefixime',
    form: 'Tablet 200 mg',
    strengthMg: 200,
    strengthMl: 1,
    mgPerKgPerDose: 4,
    dosesPerDay: 2,
    maxMgPerKgPerDay: 10,
    maxSingleDoseMg: 200,
    minAgeMonths: 96,
    defaultDurationDays: 5,
    instructions: 'Take after food every 12 hours',
    reviewed: true,
  ),

  // --- Allergy, Respiratory & Cough ---
  DrugFormulary(
    id: 301,
    name: 'Cetirizine',
    form: 'Syrup 5 mg/5 mL',
    strengthMg: 5,
    strengthMl: 5,
    mgPerKgPerDose: 0.25,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 0.5,
    maxSingleDoseMg: 10,
    minAgeMonths: 6,
    defaultDurationDays: 5,
    instructions: 'Give once daily at bedtime',
    reviewed: true,
  ),
  DrugFormulary(
    id: 302,
    name: 'Cetirizine',
    form: 'Tablet 10 mg',
    strengthMg: 10,
    strengthMl: 1,
    mgPerKgPerDose: 0.25,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 0.5,
    maxSingleDoseMg: 10,
    minAgeMonths: 72,
    defaultDurationDays: 5,
    instructions: 'Take once daily at bedtime',
    reviewed: true,
  ),
  DrugFormulary(
    id: 303,
    name: 'Levocetirizine',
    form: 'Syrup 2.5 mg/5 mL',
    strengthMg: 2.5,
    strengthMl: 5,
    mgPerKgPerDose: 0.125,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 0.25,
    maxSingleDoseMg: 5,
    minAgeMonths: 6,
    defaultDurationDays: 5,
    instructions: 'Give once daily at night',
    reviewed: true,
  ),
  DrugFormulary(
    id: 304,
    name: 'Montelukast',
    form: 'Chewable Tablet 4 mg',
    strengthMg: 4,
    strengthMl: 1,
    mgPerKgPerDose: 0.3,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 0.5,
    maxSingleDoseMg: 4,
    minAgeMonths: 24,
    defaultDurationDays: 14,
    instructions: 'Chew 1 tablet once daily in the evening (2-5 yrs)',
    reviewed: true,
  ),
  DrugFormulary(
    id: 305,
    name: 'Montelukast',
    form: 'Chewable Tablet 5 mg',
    strengthMg: 5,
    strengthMl: 1,
    mgPerKgPerDose: 0.2,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 0.4,
    maxSingleDoseMg: 5,
    minAgeMonths: 72,
    defaultDurationDays: 14,
    instructions: 'Chew 1 tablet once daily in the evening (6-14 yrs)',
    reviewed: true,
  ),
  DrugFormulary(
    id: 306,
    name: 'Ambroxol',
    form: 'Syrup 15 mg/5 mL',
    strengthMg: 15,
    strengthMl: 5,
    mgPerKgPerDose: 0.5,
    dosesPerDay: 3,
    maxMgPerKgPerDay: 2.0,
    maxSingleDoseMg: 30,
    minAgeMonths: 24,
    defaultDurationDays: 5,
    instructions: 'Give after meals to help clear mucus',
    reviewed: true,
  ),
  DrugFormulary(
    id: 307,
    name: 'Salbutamol',
    form: 'Syrup 2 mg/5 mL',
    strengthMg: 2,
    strengthMl: 5,
    mgPerKgPerDose: 0.1,
    dosesPerDay: 3,
    maxMgPerKgPerDay: 0.4,
    maxSingleDoseMg: 4,
    minAgeMonths: 24,
    defaultDurationDays: 5,
    instructions: 'Give every 8 hours for wheeze / bronchospasm',
    reviewed: true,
  ),
  DrugFormulary(
    id: 308,
    name: 'Prednisolone',
    form: 'Syrup 5 mg/5 mL',
    strengthMg: 5,
    strengthMl: 5,
    mgPerKgPerDose: 1,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 2,
    maxSingleDoseMg: 40,
    minAgeMonths: 12,
    defaultDurationDays: 3,
    instructions: 'Give in the morning after breakfast for 3 days',
    reviewed: true,
  ),
  DrugFormulary(
    id: 309,
    name: 'Prednisolone',
    form: 'Tablet 5 mg',
    strengthMg: 5,
    strengthMl: 1,
    mgPerKgPerDose: 1,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 2,
    maxSingleDoseMg: 40,
    minAgeMonths: 48,
    defaultDurationDays: 3,
    instructions: 'Take after breakfast for 3 days',
    reviewed: true,
  ),

  // --- GI, Hydration & Deworming ---
  DrugFormulary(
    id: 401,
    name: 'Ondansetron',
    form: 'Syrup 2 mg/5 mL',
    strengthMg: 2,
    strengthMl: 5,
    mgPerKgPerDose: 0.15,
    dosesPerDay: 3,
    maxMgPerKgPerDay: 0.45,
    maxSingleDoseMg: 4,
    minAgeMonths: 6,
    defaultDurationDays: 2,
    instructions: 'Give 20 min before ORS / feeds if vomiting',
    reviewed: true,
  ),
  DrugFormulary(
    id: 402,
    name: 'Ondansetron',
    form: 'MDT Tablet 4 mg',
    strengthMg: 4,
    strengthMl: 1,
    mgPerKgPerDose: 0.15,
    dosesPerDay: 3,
    maxMgPerKgPerDay: 0.45,
    maxSingleDoseMg: 4,
    minAgeMonths: 48,
    defaultDurationDays: 2,
    instructions: 'Dissolve on tongue before meals if nauseous',
    reviewed: true,
  ),
  DrugFormulary(
    id: 403,
    name: 'Zinc Sulfate',
    form: 'Syrup 20 mg/5 mL',
    strengthMg: 20,
    strengthMl: 5,
    mgPerKgPerDose: 1.0,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 2.0,
    maxSingleDoseMg: 20,
    minAgeMonths: 2,
    defaultDurationDays: 14,
    instructions: 'Once daily for 14 days to aid gut recovery',
    reviewed: true,
  ),
  DrugFormulary(
    id: 404,
    name: 'Zinc Sulfate',
    form: 'Dispersible Tablet 20 mg',
    strengthMg: 20,
    strengthMl: 1,
    mgPerKgPerDose: 1.0,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 2.0,
    maxSingleDoseMg: 20,
    minAgeMonths: 6,
    defaultDurationDays: 14,
    instructions: 'Dissolve in 5 mL clean water / breastmilk once daily for 14 days',
    reviewed: true,
  ),
  DrugFormulary(
    id: 405,
    name: 'ORS (WHO Low-Osmolarity)',
    form: 'Sachet 20.5 g',
    strengthMg: 20500,
    strengthMl: 1,
    mgPerKgPerDose: 1000,
    dosesPerDay: 4,
    maxMgPerKgPerDay: 5000,
    maxSingleDoseMg: 20500,
    minAgeMonths: 0,
    defaultDurationDays: 3,
    instructions: 'Dissolve 1 sachet in 1 L boiled & cooled water. Sip after every loose stool',
    reviewed: true,
  ),
  DrugFormulary(
    id: 406,
    name: 'Albendazole',
    form: 'Suspension 200 mg/5 mL',
    strengthMg: 200,
    strengthMl: 5,
    mgPerKgPerDose: 15,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 40,
    maxSingleDoseMg: 400,
    minAgeMonths: 12,
    defaultDurationDays: 1,
    instructions: 'Single stat dose at bedtime after dinner',
    reviewed: true,
  ),
  DrugFormulary(
    id: 407,
    name: 'Albendazole',
    form: 'Chewable Tablet 400 mg',
    strengthMg: 400,
    strengthMl: 1,
    mgPerKgPerDose: 20,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 40,
    maxSingleDoseMg: 400,
    minAgeMonths: 24,
    defaultDurationDays: 1,
    instructions: 'Chew 1 tablet once at bedtime (stat)',
    reviewed: true,
  ),

  // --- Supplements ---
  DrugFormulary(
    id: 501,
    name: 'Vitamin D3 (Cholecalciferol)',
    form: 'Drops 400 IU/mL',
    strengthMg: 400,
    strengthMl: 1,
    mgPerKgPerDose: 40,
    dosesPerDay: 1,
    maxMgPerKgPerDay: 100,
    maxSingleDoseMg: 400,
    minAgeMonths: 0,
    defaultDurationDays: 30,
    instructions: 'Give 1 mL once daily with morning feed',
    reviewed: true,
  ),
];

/// Quick condition preset that prefills diagnosis, weight-adjusted medicines,
/// follow-up days, and parent advice.
class QuickRxTemplate {
  const QuickRxTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.diagnosis,
    required this.followUpDays,
    required this.advice,
    required this.buildItems,
  });

  final String id;
  final String title;
  final String subtitle;
  final String diagnosis;
  final int followUpDays;
  final String advice;
  final List<RxItem> Function(
    List<DrugFormulary> formulary,
    double weightKg,
    int ageMonths,
  ) buildItems;
}

DrugFormulary _findDrug(
  List<DrugFormulary> list,
  String namePrefix,
  String formContains,
) {
  final match = list
      .where((d) =>
          d.name.toLowerCase().startsWith(namePrefix.toLowerCase()) &&
          d.form.toLowerCase().contains(formContains.toLowerCase()))
      .firstOrNull;
  if (match != null) return match;
  return defaultPediatricFormulary.firstWhere(
    (d) =>
        d.name.toLowerCase().startsWith(namePrefix.toLowerCase()) &&
        d.form.toLowerCase().contains(formContains.toLowerCase()),
    orElse: () => defaultPediatricFormulary.first,
  );
}

RxItem _buildRxItem(
  DrugFormulary d, {
  required double weightKg,
  required int ageMonths,
  int? overrideDays,
}) {
  if (isSachetOrOtherForm(d.form)) {
    return RxItem(
      name: '${d.name} ${d.form}',
      doseText: '1 sachet in 1 L water',
      timesPerDay: d.dosesPerDay,
      durationDays: overrideDays ?? d.defaultDurationDays,
      instructions: d.instructions,
    );
  }
  if (isTabletForm(d.form)) {
    final s = DoseCalculator.suggest(d, weightKg: weightKg, ageMonths: ageMonths);
    final rawTabs = s.mgPerDose / d.strengthMg;
    final roundedTabs = ((rawTabs * 2).round().clamp(1, 4)) / 2.0;
    final tabLabel = roundedTabs == 1.0
        ? '1 tab'
        : roundedTabs == 0.5
            ? '1/2 tab'
            : '${numFmt(roundedTabs)} tabs';
    return RxItem(
      name: '${d.name} ${d.form}',
      doseMg: roundedTabs * d.strengthMg,
      doseText: '$tabLabel (${numFmt(roundedTabs * d.strengthMg)} mg)',
      timesPerDay: s.timesPerDay,
      durationDays: overrideDays ?? d.defaultDurationDays,
      instructions: d.instructions,
    );
  }
  final s = DoseCalculator.suggest(d, weightKg: weightKg, ageMonths: ageMonths);
  return RxItem(
    name: '${d.name} ${d.form}',
    doseMg: s.mgPerDose,
    doseMl: s.mlPerDose,
    timesPerDay: s.timesPerDay,
    durationDays: overrideDays ?? d.defaultDurationDays,
    instructions: d.instructions,
  );
}

DrugFormulary _selectParacetamolForChild(
  List<DrugFormulary> f,
  double weightKg,
  int ageMonths,
) {
  if (ageMonths < 12 && weightKg < 10) {
    return _findDrug(f, 'Paracetamol', 'Drops');
  }
  if (weightKg >= 30 && ageMonths >= 60) {
    return _findDrug(f, 'Paracetamol', 'Tablet');
  }
  if (weightKg >= 15) {
    return _findDrug(f, 'Paracetamol', '250');
  }
  return _findDrug(f, 'Paracetamol', '120');
}

final List<QuickRxTemplate> pediatricQuickTemplates = [
  QuickRxTemplate(
    id: 'fever',
    title: 'Fever / Pyrexia',
    subtitle: 'Paracetamol (weight-based)',
    diagnosis: 'Acute Febrile Illness / Viral Fever',
    followUpDays: 3,
    advice:
        'Keep child well hydrated with water/fluids. Tepid sponging if fever >101 F. Return if fever persists beyond 3 days or child appears lethargic.',
    buildItems: (f, w, age) => [
      _buildRxItem(_selectParacetamolForChild(f, w, age),
          weightKg: w, ageMonths: age),
    ],
  ),
  QuickRxTemplate(
    id: 'urti',
    title: 'Cold & Cough (URTI)',
    subtitle: 'Paracetamol + Cetirizine + Ambroxol',
    diagnosis: 'Acute Upper Respiratory Tract Infection (URTI)',
    followUpDays: 5,
    advice:
        'Use saline nasal drops before feeds and sleep. Offer warm fluids. Watch for fast breathing, chest indrawing, or persistent high fever.',
    buildItems: (f, w, age) => [
      _buildRxItem(_selectParacetamolForChild(f, w, age),
          weightKg: w, ageMonths: age),
      if (age >= 6)
        _buildRxItem(
          age >= 72 && w >= 25
              ? _findDrug(f, 'Cetirizine', 'Tablet')
              : _findDrug(f, 'Cetirizine', 'Syrup'),
          weightKg: w,
          ageMonths: age,
        ),
      if (age >= 24)
        _buildRxItem(_findDrug(f, 'Ambroxol', 'Syrup'),
            weightKg: w, ageMonths: age),
    ],
  ),
  QuickRxTemplate(
    id: 'age',
    title: 'Gastroenteritis / Loose Stools',
    subtitle: 'ORS + Zinc + Ondansetron',
    diagnosis: 'Acute Gastroenteritis (AGE)',
    followUpDays: 3,
    advice:
        'Give small frequent sips of ORS after every loose stool. Continue breastfeeding / soft home diet (banana, rice, curd). Return urgently if dry mouth or reduced urine.',
    buildItems: (f, w, age) => [
      _buildRxItem(_findDrug(f, 'ORS', 'Sachet'), weightKg: w, ageMonths: age),
      if (age >= 6)
        _buildRxItem(
          age >= 36
              ? _findDrug(f, 'Zinc Sulfate', 'Tablet')
              : _findDrug(f, 'Zinc Sulfate', 'Syrup'),
          weightKg: w,
          ageMonths: age,
        ),
      if (age >= 6)
        _buildRxItem(_findDrug(f, 'Ondansetron', 'Syrup'),
            weightKg: w, ageMonths: age),
    ],
  ),
  QuickRxTemplate(
    id: 'tonsillitis',
    title: 'Throat / Ear Infection',
    subtitle: 'Amox-Clav + Paracetamol',
    diagnosis: 'Acute Tonsillopharyngitis / Otitis Media',
    followUpDays: 5,
    advice:
        'Complete the full 5-day antibiotic course even if fever settles early. Offer warm fluids and soft diet.',
    buildItems: (f, w, age) => [
      _buildRxItem(
        age >= 72 && w >= 25
            ? _findDrug(f, 'Amoxicillin-Clavulanate', 'Tablet')
            : _findDrug(f, 'Amoxicillin-Clavulanate', 'Suspension'),
        weightKg: w,
        ageMonths: age,
      ),
      _buildRxItem(_selectParacetamolForChild(f, w, age),
          weightKg: w, ageMonths: age),
    ],
  ),
  QuickRxTemplate(
    id: 'wheeze',
    title: 'Wheeze / Bronchospasm',
    subtitle: 'Salbutamol + Prednisolone',
    diagnosis: 'Acute Bronchospasm / Reactive Airway',
    followUpDays: 3,
    advice:
        'Avoid dust, smoke, and cold triggers. Keep child upright during coughing fits. Seek urgent care if breathing becomes fast or laboured.',
    buildItems: (f, w, age) => [
      if (age >= 24)
        _buildRxItem(_findDrug(f, 'Salbutamol', 'Syrup'),
            weightKg: w, ageMonths: age),
      if (age >= 12)
        _buildRxItem(
          age >= 60 && w >= 20
              ? _findDrug(f, 'Prednisolone', 'Tablet')
              : _findDrug(f, 'Prednisolone', 'Syrup'),
          weightKg: w,
          ageMonths: age,
        ),
    ],
  ),
  QuickRxTemplate(
    id: 'deworming',
    title: 'Deworming & Vitamins',
    subtitle: 'Albendazole + Vitamin D3',
    diagnosis: 'Routine Pediatric Deworming & Nutritional Support',
    followUpDays: 14,
    advice:
        'Maintain hand hygiene and wash fruits/vegetables thoroughly. Repeat deworming every 6 months.',
    buildItems: (f, w, age) => [
      if (age >= 12)
        _buildRxItem(
          age >= 24
              ? _findDrug(f, 'Albendazole', 'Tablet')
              : _findDrug(f, 'Albendazole', 'Suspension'),
          weightKg: w,
          ageMonths: age,
        ),
      _buildRxItem(_findDrug(f, 'Vitamin D3', 'Drops'),
          weightKg: w, ageMonths: age),
    ],
  ),
];
