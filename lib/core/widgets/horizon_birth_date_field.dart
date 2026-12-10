import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/horizon_colors.dart';

DateTime? parseIsoDate(String? iso) {
  if (iso == null || iso.trim().isEmpty) return null;
  final raw = iso.trim();
  final datePart = raw.length >= 10 ? raw.substring(0, 10) : raw;
  return DateTime.tryParse(datePart);
}

String formatIsoDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String formatDisplayDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$d/$m/$y';
}

int? computeAgeFromIso(String? iso) {
  final birth = parseIsoDate(iso);
  if (birth == null) return null;
  final now = DateTime.now();
  var age = now.year - birth.year;
  if (now.month < birth.month || (now.month == birth.month && now.day < birth.day)) {
    age--;
  }
  return age < 0 ? 0 : age;
}

bool? computeIsMinorFromIso(String? iso) {
  final age = computeAgeFromIso(iso);
  if (age == null) return null;
  return age < 18;
}

/// Sélecteur de date de naissance style Apple HIG avec aperçu d'âge et statut mineur/majeur.
class HorizonBirthDateField extends StatelessWidget {
  const HorizonBirthDateField({
    super.key,
    required this.birthDateIso,
    required this.onChanged,
    this.label = 'Date de naissance',
  });

  final String? birthDateIso;
  final ValueChanged<String> onChanged;
  final String label;

  Future<void> _pickDate(BuildContext context) async {
    HapticFeedback.selectionClick();
    final now = DateTime.now();
    final current = parseIsoDate(birthDateIso);
    final firstDate = DateTime(1985, 1, 1);
    final lastDate = DateTime(now.year - 10, 12, 31);
    final defaultInitial = DateTime(now.year - 17, 6, 15);
    final initial = current != null && !current.isBefore(firstDate) && !current.isAfter(lastDate)
        ? current
        : defaultInitial;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: label,
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (picked != null) {
      HapticFeedback.lightImpact();
      onChanged(formatIsoDate(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final parsed = parseIsoDate(birthDateIso);
    final age = computeAgeFromIso(birthDateIso);
    final isMinor = computeIsMinorFromIso(birthDateIso);

    final valueText = parsed != null && age != null
        ? '${formatDisplayDate(parsed)} • $age ans (${isMinor == true ? "Mineur" : "Majeur"})'
        : 'Sélectionner ta date de naissance';

    return InkWell(
      onTap: () => _pickDate(context),
      borderRadius: BorderRadius.circular(14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: HorizonColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: parsed == null ? HorizonColors.amber : HorizonColors.neutralBorder,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.cake_outlined,
                size: 20,
                color: parsed == null ? HorizonColors.warningFg : HorizonColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: HorizonColors.textMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      valueText,
                      style: TextStyle(
                        color: parsed == null
                            ? HorizonColors.textSecondary
                            : HorizonColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: HorizonColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
