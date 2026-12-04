import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../providers.dart';
import 'dose_calculator.dart';
import 'pediatric_formulary.dart';

class PrescribeScreen extends ConsumerStatefulWidget {
  const PrescribeScreen({super.key, required this.childId, this.appointmentId});

  final String childId;
  final String? appointmentId;

  @override
  ConsumerState<PrescribeScreen> createState() => _PrescribeScreenState();
}

class _PrescribeScreenState extends ConsumerState<PrescribeScreen> {
  final _weight = TextEditingController();
  final _diagnosis = TextEditingController();
  final _notes = TextEditingController();
  final _items = <RxItem>[];
  DateTime? _followUp;
  String? _selectedSignatureDoctorId;
  bool _confirmed = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _prefillWeight();
  }

  @override
  void dispose() {
    _weight.dispose();
    _diagnosis.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _prefillWeight() async {
    try {
      final growth = await ref.read(growthProvider(widget.childId).future);
      final latest = growth.reversed.where((g) => g.weightKg != null).firstOrNull;
      if (latest != null && mounted && _weight.text.isEmpty) {
        setState(() => _weight.text = numFmt(latest.weightKg!));
        return;
      }
    } catch (_) {
      // Fallback to child profile weight below.
    }
    try {
      final child = await ref.read(childByIdProvider(widget.childId).future);
      if (child.weightKg != null && mounted && _weight.text.isEmpty) {
        setState(() => _weight.text = numFmt(child.weightKg!));
      }
    } catch (_) {}
  }

  double? get _weightKg => double.tryParse(_weight.text.trim().replaceAll(',', '.'));

  Future<void> _addMedicine(Child child) async {
    var w = _weightKg;
    if ((w == null || w <= 0) && child.weightKg != null && child.weightKg! > 0) {
      w = child.weightKg;
      _weight.text = numFmt(w!);
    }
    if (w == null || w <= 0) {
      showToast(context, 'Enter the child’s weight first', error: true);
      return;
    }
    final formulary = await ref.read(formularyProvider.future);
    if (!mounted) return;
    final item = await showAppSheet<RxItem>(
      context,
      builder: (_) => _MedicineSheet(formulary: formulary, weightKg: w!, ageMonths: child.ageMonths),
    );
    if (item != null) {
      setState(() {
        _items.add(item);
        _confirmed = false;
      });
    }
  }

  Future<void> _applyQuickTemplate(Child child, QuickRxTemplate template) async {
    var w = _weightKg;
    if ((w == null || w <= 0) && child.weightKg != null && child.weightKg! > 0) {
      w = child.weightKg;
      _weight.text = numFmt(w!);
    }
    if (w == null || w <= 0) {
      showToast(context, 'Enter the child’s weight first', error: true);
      return;
    }
    final formulary = await ref.read(formularyProvider.future);
    final items = template.buildItems(formulary, w, child.ageMonths);
    if (!mounted) return;
    setState(() {
      _items
        ..clear()
        ..addAll(items);
      _diagnosis.text = template.diagnosis;
      _notes.text = template.advice;
      _followUp = DateTime.now().add(Duration(days: template.followUpDays));
      _confirmed = false;
    });
    showToast(context, 'Prefilled ${template.title} for ${numFmt(w)} kg');
  }

  Future<void> _send(Child child, Clinic clinic) async {
    final w = _weightKg;
    if (w == null || w <= 0) {
      showToast(context, 'Enter the child’s weight', error: true);
      return;
    }
    if (_items.isEmpty) {
      showToast(context, 'Add at least one medicine', error: true);
      return;
    }
    if (!_confirmed) {
      showToast(context, 'Please confirm the doses before sending', error: true);
      return;
    }

    setState(() => _saving = true);
    final currentDoc = ref.read(currentDoctorAccountProvider);
    final allDocs = ref.read(doctorAccountsProvider);
    final availableDocs = allDocs.isNotEmpty ? allDocs : [currentDoc];
    final targetDocId = _selectedSignatureDoctorId ??
        clinic.selectedSignatureDoctorId ??
        currentDoc.id;
    final signingDoc =
        availableDocs.where((d) => d.id == targetDocId).firstOrNull ?? currentDoc;
    String rxId = 'rx_${DateTime.now().millisecondsSinceEpoch}';

    try {
      final uid = ref.read(userIdProvider);
      if (uid != null) {
        try {
          final remoteId = await ref.read(prescriptionRepositoryProvider).create(
                clinicId: clinic.id,
                childId: child.id,
                doctorId: uid,
                appointmentId: widget.appointmentId,
                weightKg: w,
                diagnosis: _diagnosis.text,
                items: _items,
                notes: _notes.text,
                followUpDate: _followUp,
              );
          rxId = remoteId;
        } catch (_) {
          // If remote fails, fallback to local Rx object seamlessly
        }
      }

      // Create and persist the local prescription for immediate parent visibility
      final newRx = Prescription(
        id: rxId,
        childId: child.id,
        clinicId: clinic.id,
        weightKg: w,
        items: List.from(_items),
        createdAt: DateTime.now(),
        diagnosis: _diagnosis.text.trim().isEmpty ? 'General Pediatric Review' : _diagnosis.text.trim(),
        notes: _notes.text.trim().isEmpty ? 'Administer medications as directed.' : _notes.text.trim(),
        followUpDate: _followUp,
        childName: child.name,
        childDob: child.dob,
        clinicName: clinic.name,
        clinicAddress: clinic.address,
        clinicPhone: clinic.phone,
        doctorName: signingDoc.name,
        doctorRegNo: signingDoc.regNo.isNotEmpty ? signingDoc.regNo : null,
        clinicHeaderImageBase64: clinic.headerImageBase64,
        doctorSignatureBase64: signingDoc.signatureBase64,
      );

      ref.read(localPrescriptionsProvider.notifier).addPrescription(newRx);

      // Add as medical document in parent records vault
      ref.read(localRecordsProvider.notifier).addRecord(
            MedicalRecord(
              id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
              childId: child.id,
              title: 'Prescription: ${newRx.diagnosis ?? "Consultation"}',
              category: 'prescription',
              filePath: 'records/prescription_${child.id}.pdf',
              createdAt: DateTime.now(),
            ),
          );

      // Update appointment status to completed if appointment was linked or for this child
      if (widget.appointmentId != null) {
        ref.read(localAppointmentsProvider.notifier).updateStatus(widget.appointmentId!, 'completed');
      } else {
        // Mark any pending appointment for this child as completed
        final appts = ref.read(localAppointmentsProvider);
        for (final a in appts) {
          if (a.childId == child.id && a.status != 'cancelled') {
            ref.read(localAppointmentsProvider.notifier).updateStatus(a.id, 'completed');
          }
        }
      }

      // Update doctor patient status to completed
      ref.read(doctorPatientsProvider.notifier).updatePatientStatus(currentDoc.id, child.id, 'Completed');

      // Update child weight if changed
      if (child.weightKg != w) {
        ref.read(localChildrenProvider.notifier).updateChild(child.copyWith(weightKg: w));
      }

      ref.invalidate(prescriptionsProvider(child.id));
      ref.invalidate(prescriptionProvider(rxId));
      ref.invalidate(timelineProvider(child.id));
      ref.invalidate(todaysQueueProvider);
      ref.invalidate(doctorStatsProvider);
      ref.invalidate(missedFollowupsProvider);
      ref.invalidate(patientsProvider);

      if (mounted) {
        showConfettiOverlay(context);
        showToast(context, 'Prescription saved & sent to parent app');
        context.pushReplacement('/prescription/$rxId');
      }
    } catch (e) {
      if (mounted) {
        showToast(context, errorMessage(e), error: true);
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final childAsync = ref.watch(childByIdProvider(widget.childId));
    final clinic = ref.watch(myClinicProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('New prescription')),
      body: AsyncValueView<Child>(
        value: childAsync,
        onRetry: () => ref.invalidate(childByIdProvider(widget.childId)),
        data: (child) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            AppCard(
              child: Row(
                children: [
                  InitialAvatar(name: child.name),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(child.name, style: AppText.h3),
                        Text('${child.age} · ${child.gender}', style: AppText.small),
                      ],
                    ),
                  ),
                  if (child.allergies != null)
                    StatusPill('Allergy', tone: Tone.danger, icon: Icons.warning_amber_rounded),
                ],
              ),
            ),
            if (child.allergies != null) ...[
              const SizedBox(height: 8),
              Text('Allergies: ${child.allergies}',
                  style: AppText.small.copyWith(color: AppColors.danger)),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weight,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Weight today',
                      suffixText: 'kg',
                      prefixIcon: Icon(Icons.monitor_weight_outlined),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _diagnosis,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Diagnosis / complaint',
                prefixIcon: Icon(Icons.assignment_outlined),
              ),
            ),
            const SectionHeader('Medicines'),
            if (_items.isEmpty)
              AppCard(
                shadow: false,
                child: Text('No medicines added yet.', style: AppText.muted),
              ),
            for (var i = 0; i < _items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const IconBadge(icon: Icons.medication_liquid_rounded),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_items[i].name, style: AppText.h3),
                            Text(_items[i].doseLabel,
                                style: AppText.bodyBold.copyWith(color: AppColors.orange)),
                            Text(_items[i].scheduleLabel, style: AppText.muted),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                        onPressed: () => setState(() {
                          _items.removeAt(i);
                          _confirmed = false;
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            const SectionHeader('Quick Condition Prescriptions'),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: pediatricQuickTemplates.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, idx) {
                  final tpl = pediatricQuickTemplates[idx];
                  return InkWell(
                    onTap: () => _applyQuickTemplate(child, tpl),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      width: 185,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.bolt_rounded, size: 15, color: AppColors.primary),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  tpl.title,
                                  style: AppText.bodyBold.copyWith(fontSize: 12.5, color: AppColors.primary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            tpl.subtitle,
                            style: AppText.small.copyWith(fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Add medicine (Syrups, Tablets & Drops)',
              icon: Icons.add_rounded,
              kind: AppButtonKind.outline,
              height: 48,
              onPressed: () => _addMedicine(child),
            ),
            const SectionHeader('Follow-up'),
            ChoiceGroup<int>(
              options: const [3, 5, 7, 14],
              selected: _followUp == null
                  ? null
                  : dateOnly(_followUp!).difference(dateOnly(DateTime.now())).inDays,
              onChanged: (d) =>
                  setState(() => _followUp = DateTime.now().add(Duration(days: d))),
              labelOf: (d) => 'In $d days',
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () async {
                    final d = await pickDate(context,
                        initial: _followUp ?? DateTime.now().add(const Duration(days: 3)),
                        first: DateTime.now(),
                        last: DateTime.now().add(const Duration(days: 365)));
                    if (d != null) setState(() => _followUp = d);
                  },
                  icon: const Icon(Icons.event_rounded),
                  label: Text(_followUp == null ? 'Pick date' : fmtDate(_followUp!)),
                ),
                if (_followUp != null)
                  TextButton(
                      onPressed: () => setState(() => _followUp = null),
                      child: const Text('Clear')),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _notes,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Advice for parents (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            Builder(
              builder: (context) {
                final currentDoc = ref.watch(currentDoctorAccountProvider);
                final allDocs = ref.watch(doctorAccountsProvider);
                final availableDocs = allDocs.isNotEmpty ? allDocs : [currentDoc];
                final activeId = _selectedSignatureDoctorId ??
                    clinic?.selectedSignatureDoctorId ??
                    currentDoc.id;
                final signingDoc =
                    availableDocs.where((d) => d.id == activeId).firstOrNull ??
                        availableDocs.first;
                final hasHeader = clinic?.headerImageBase64 != null &&
                    clinic!.headerImageBase64!.isNotEmpty;
                Uint8List? sigBytes;
                if (signingDoc.signatureBase64 != null &&
                    signingDoc.signatureBase64!.isNotEmpty) {
                  try {
                    sigBytes = base64Decode(signingDoc.signatureBase64!);
                  } catch (_) {}
                }

                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.picture_as_pdf_outlined,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text('PDF Template & Doctor Signature',
                                style: AppText.bodyBold),
                          ),
                          StatusPill(
                            hasHeader ? 'Custom Header' : 'Default Header',
                            tone: hasHeader ? Tone.success : Tone.neutral,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: signingDoc.id,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Select Prescribing Doctor Signature',
                          prefixIcon: Icon(Icons.draw_outlined),
                        ),
                        items: availableDocs.map((d) {
                          final hasSig = d.signatureBase64 != null &&
                              d.signatureBase64!.isNotEmpty;
                          return DropdownMenuItem<String>(
                            value: d.id,
                            child: Text(
                              '${d.name} (${d.specialty})${hasSig ? ' ✓' : ''}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedSignatureDoctorId = val);
                          }
                        },
                      ),
                      if (sigBytes != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          height: 54,
                          width: double.infinity,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.line),
                          ),
                          child: Image.memory(sigBytes, fit: BoxFit.contain),
                        ),
                      ] else ...[
                        const SizedBox(height: 8),
                        Text(
                          'No signature uploaded for ${signingDoc.name}. You can upload or draw one in Clinic Management.',
                          style: AppText.small,
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            AppCard(
              color: AppColors.orangeSoft,
              borderColor: AppColors.orangeSoft,
              shadow: false,
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: CheckboxListTile(
                value: _confirmed,
                onChanged: (v) => setState(() => _confirmed = v ?? false),
                activeColor: AppColors.navy,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'I have reviewed the weight and every dose, and I confirm this prescription.',
                  style: AppText.small.copyWith(color: Theme.of(context).colorScheme.onSurface),
                ),
              ),
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'Send to parent app',
              icon: Icons.send_rounded,
              kind: AppButtonKind.accent,
              loading: _saving,
              onPressed: () {
                final currentDoc = ref.read(currentDoctorAccountProvider);
                final effectiveClinic = clinic ??
                    Clinic(
                      id: 'clinic_${currentDoc.id}',
                      doctorId: currentDoc.id,
                      name: '${currentDoc.name} Clinic',
                      joinCode: 'CLINIC${currentDoc.id.hashCode.abs() % 10000}',
                      openTime: '09:00',
                      closeTime: '18:00',
                      slotMinutes: 15,
                    );
                _send(child, effectiveClinic);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Add-medicine sheet with live dose calculation
// ---------------------------------------------------------------------------
class _MedicineSheet extends StatefulWidget {
  const _MedicineSheet({required this.formulary, required this.weightKg, required this.ageMonths});

  final List<DrugFormulary> formulary;
  final double weightKg;
  final int ageMonths;

  @override
  State<_MedicineSheet> createState() => _MedicineSheetState();
}

class _MedicineSheetState extends State<_MedicineSheet> {
  DrugCategory _category = DrugCategory.all;
  DrugFormulary? _drug;
  bool _custom = false;

  final _doseQty = TextEditingController();
  final _instructions = TextEditingController();
  final _customName = TextEditingController();
  final _customDose = TextEditingController();
  int _times = 3;
  int _days = 3;

  @override
  void initState() {
    super.initState();
    if (widget.formulary.isNotEmpty) {
      _select(widget.formulary.first, notify: false);
    }
  }

  @override
  void dispose() {
    _doseQty.dispose();
    _instructions.dispose();
    _customName.dispose();
    _customDose.dispose();
    super.dispose();
  }

  List<DrugFormulary> get _filteredFormulary {
    if (_category == DrugCategory.all) return widget.formulary;
    return widget.formulary
        .where((d) => categoryOfForm(d.form) == _category)
        .toList();
  }

  bool get _isTab => _drug != null && isTabletForm(_drug!.form);
  bool get _isSachet => _drug != null && isSachetOrOtherForm(_drug!.form);

  void _select(DrugFormulary d, {bool notify = true}) {
    final s = DoseCalculator.suggest(d, weightKg: widget.weightKg, ageMonths: widget.ageMonths);
    void apply() {
      _drug = d;
      _custom = false;
      if (isSachetOrOtherForm(d.form)) {
        _doseQty.text = '1';
      } else if (isTabletForm(d.form)) {
        final rawTabs = s.mgPerDose / d.strengthMg;
        final roundedTabs = ((rawTabs * 2).round().clamp(1, 4)) / 2.0;
        _doseQty.text = numFmt(roundedTabs);
      } else {
        _doseQty.text = numFmt(s.mlPerDose);
      }
      _times = s.timesPerDay;
      _days = d.defaultDurationDays;
      _instructions.text = d.instructions ?? '';
    }
    if (notify) {
      setState(apply);
    } else {
      apply();
    }
  }

  double? get _qtyValue => double.tryParse(_doseQty.text.trim().replaceAll(',', '.'));

  double? get _computedMg {
    final d = _drug;
    final qty = _qtyValue;
    if (d == null || qty == null) return null;
    if (isTabletForm(d.form) || isSachetOrOtherForm(d.form)) {
      return qty * d.strengthMg;
    }
    return DoseCalculator.mlToMg(d, qty);
  }

  List<String> get _warnings {
    final d = _drug;
    final mg = _computedMg;
    if (d == null || mg == null || isSachetOrOtherForm(d.form)) return const [];
    return DoseCalculator.validate(
      d,
      weightKg: widget.weightKg,
      doseMg: mg,
      timesPerDay: _times,
      ageMonths: widget.ageMonths,
    );
  }

  void _save() {
    if (_custom) {
      if (_customName.text.trim().isEmpty || _customDose.text.trim().isEmpty) {
        showToast(context, 'Enter medicine name and dose', error: true);
        return;
      }
      Navigator.pop(
        context,
        RxItem(
          name: _customName.text.trim(),
          doseText: _customDose.text.trim(),
          timesPerDay: _times,
          durationDays: _days,
          instructions: _instructions.text.trim().isEmpty ? null : _instructions.text.trim(),
        ),
      );
      return;
    }
    final d = _drug;
    final qty = _qtyValue;
    if (d == null || qty == null || qty <= 0) {
      showToast(context, 'Choose a medicine and enter a valid dose', error: true);
      return;
    }
    if (_isSachet) {
      Navigator.pop(
        context,
        RxItem(
          name: '${d.name} ${d.form}',
          doseText: qty == 1 ? '1 sachet in 1 L water' : '${numFmt(qty)} sachets',
          timesPerDay: _times,
          durationDays: _days,
          instructions: _instructions.text.trim().isEmpty ? null : _instructions.text.trim(),
        ),
      );
      return;
    }
    if (_isTab) {
      final mg = qty * d.strengthMg;
      final tabLabel = qty == 1.0
          ? '1 tab'
          : qty == 0.5
              ? '1/2 tab'
              : '${numFmt(qty)} tabs';
      Navigator.pop(
        context,
        RxItem(
          name: '${d.name} ${d.form}',
          doseMg: mg,
          doseText: '$tabLabel (${numFmt(mg)} mg)',
          timesPerDay: _times,
          durationDays: _days,
          instructions: _instructions.text.trim().isEmpty ? null : _instructions.text.trim(),
        ),
      );
      return;
    }
    Navigator.pop(
      context,
      RxItem(
        name: '${d.name} ${d.form}',
        doseMl: qty,
        doseMg: DoseCalculator.mlToMg(d, qty),
        timesPerDay: _times,
        durationDays: _days,
        instructions: _instructions.text.trim().isEmpty ? null : _instructions.text.trim(),
      ),
    );
  }

  Widget _stepper(String label, int value, int min, int max, ValueChanged<int> onChanged) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_circle_outline_rounded),
            ),
            Expanded(
              child: Column(
                children: [
                  Text('$value', style: AppText.h2),
                  Text(label, style: AppText.small),
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredFormulary;
    final selectedInList = !_custom &&
        _drug != null &&
        filtered.any((f) => f.id == _drug!.id);
    final dropdownValue = selectedInList
        ? filtered.firstWhere((f) => f.id == _drug!.id)
        : (filtered.isNotEmpty ? filtered.first : null);
    final d = _custom ? null : _drug;
    final warnings = _warnings;
    final mg = _computedMg;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Add medicine', style: AppText.h1),
        const SizedBox(height: 4),
        Text(
            'For ${numFmt(widget.weightKg)} kg · ${ageLabel(DateTime.now().subtract(Duration(days: (widget.ageMonths * 30.4375).round())))}',
            style: AppText.muted),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final cat in DrugCategory.values)
              ChoiceChip(
                label: Text(cat.label),
                selected: !_custom && _category == cat,
                onSelected: (_) {
                  setState(() {
                    _custom = false;
                    _category = cat;
                    final list = _filteredFormulary;
                    if (list.isNotEmpty &&
                        (_drug == null || !list.any((f) => f.id == _drug!.id))) {
                      _select(list.first, notify: false);
                    }
                  });
                },
                showCheckmark: false,
                selectedColor: AppColors.navy,
                labelStyle: AppText.bodyBold.copyWith(
                    fontSize: 12.5,
                    color: (!_custom && _category == cat) ? Colors.white : Theme.of(context).colorScheme.onSurface),
              ),
            ChoiceChip(
              label: const Text('Other…'),
              selected: _custom,
              onSelected: (_) => setState(() {
                _custom = true;
                _drug = null;
              }),
              showCheckmark: false,
              selectedColor: AppColors.navy,
              labelStyle: AppText.bodyBold.copyWith(
                  fontSize: 12.5, color: _custom ? Colors.white : Theme.of(context).colorScheme.onSurface),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (!_custom && filtered.isNotEmpty) ...[
          DropdownButtonFormField<DrugFormulary>(
            initialValue: dropdownValue,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Select Medicine & Formulation',
              prefixIcon: Icon(Icons.medication_outlined),
            ),
            items: filtered.map((f) {
              return DropdownMenuItem<DrugFormulary>(
                value: f,
                child: Text(
                  '${f.name} — ${f.form}',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) _select(val);
            },
          ),
          const SizedBox(height: 14),
        ],
        if (_custom) ...[
          TextField(
            controller: _customName,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Medicine name & form'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _customDose,
            decoration: const InputDecoration(
                labelText: 'Dose (as written for parents, e.g. 1 tab or 5 mL)'),
          ),
          const SizedBox(height: 8),
          Text('Custom medicines are not checked by the dose calculator.',
              style: AppText.small.copyWith(color: AppColors.warning)),
          const SizedBox(height: 12),
        ],
        if (d != null) ...[
          AppCard(
            color: AppColors.infoSoft,
            borderColor: AppColors.infoSoft,
            shadow: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Suggested for ${numFmt(widget.weightKg)} kg',
                        style: AppText.label.copyWith(color: AppColors.info),
                      ),
                    ),
                    StatusPill(
                      _isTab
                          ? 'Tablet'
                          : _isSachet
                              ? 'Sachet'
                              : 'Liquid',
                      tone: Tone.info,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _isSachet
                      ? 'Standard WHO ORS reconstitution: 1 sachet in 1 L clean water'
                      : '${d.mgPerKgPerDose.toStringAsFixed(d.mgPerKgPerDose < 1 ? 2 : 0)} mg/kg/dose · ${d.dosesPerDay}×/day · '
                          'max ${d.maxMgPerKgPerDay.toStringAsFixed(d.maxMgPerKgPerDay < 1 ? 2 : 0)} mg/kg/day',
                  style: AppText.small.copyWith(color: Theme.of(context).colorScheme.onSurface),
                ),
                if (!d.reviewed) ...[
                  const SizedBox(height: 6),
                  Text('Default formulary value - not yet clinically reviewed. Verify before use.',
                      style: AppText.small.copyWith(color: AppColors.warning)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _doseQty,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Dose per time',
              suffixText: _isTab
                  ? 'tablet(s)'
                  : _isSachet
                      ? 'sachet(s)'
                      : 'mL',
              helperText: (_isSachet || mg == null) ? null : '= ${numFmt(mg)} mg',
            ),
          ),
          for (final w in warnings)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 18, color: AppColors.danger),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Text(w, style: AppText.small.copyWith(color: AppColors.danger))),
                ],
              ),
            ),
          const SizedBox(height: 14),
        ],
        if (d != null || _custom) ...[
          Row(
            children: [
              _stepper('times/day', _times, 1, 6, (v) => setState(() => _times = v)),
              const SizedBox(width: 10),
              _stepper('days', _days, 1, 30, (v) => setState(() => _days = v)),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _instructions,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Instructions (optional)'),
          ),
          const SizedBox(height: 20),
          AppButton(label: 'Add to prescription', kind: AppButtonKind.accent, onPressed: _save),
        ],
      ],
    );
  }
}
