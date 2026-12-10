import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_birth_date_field.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_status_badge.dart';
import '../data/orientation_repository.dart';

const _gradeOptions = <(String, String)>[
  ('seconde', 'Seconde'),
  ('premiere', 'Première'),
  ('terminale', 'Terminale'),
];

const _seriesOptions = <(String, String)>[
  ('A4', 'A4 • Littéraire'),
  ('C', 'C • Maths & Sciences'),
  ('D', 'D • Sciences Exp.'),
  ('E', 'E • Technique'),
  ('G', 'G • Gestion'),
  ('autre', 'Autre / En choix'),
];

const _mobilityOptions = <(String, String)>[
  ('tchad_only', 'Tchad uniquement'),
  ('africa', 'Tchad & Afrique'),
  ('europe', 'Europe envisagée'),
  ('any', 'Ouvert partout'),
];

const _subjectOptions = <String>[
  'Mathématiques',
  'Physique-Chimie',
  'SVT',
  'Français',
  'Anglais',
  'Économie & Gestion',
  'Histoire-Géo',
  'Informatique',
];

class OnboardingProfileScreen extends ConsumerStatefulWidget {
  const OnboardingProfileScreen({super.key});

  @override
  ConsumerState<OnboardingProfileScreen> createState() =>
      _OnboardingProfileScreenState();
}

class _OnboardingProfileScreenState extends ConsumerState<OnboardingProfileScreen> {
  final _cityCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();

  String _gradeLevel = 'terminale';
  String _series = 'D';
  String _mobility = 'tchad_only';
  String? _birthDate;
  final Set<String> _strongSubjects = <String>{'Mathématiques'};

  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _cityCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final profile = await ref.read(orientationRepositoryProvider).fetchProfile();
      if (!mounted) return;
      setState(() {
        if (profile.gradeLevel.isNotEmpty) _gradeLevel = profile.gradeLevel;
        if (profile.series.isNotEmpty) _series = profile.series;
        if (profile.mobilityPreference.isNotEmpty) {
          _mobility = profile.mobilityPreference;
        }
        if (profile.birthDate != null && profile.birthDate!.trim().isNotEmpty) {
          _birthDate = profile.birthDate!.trim();
        }
        if (profile.city.isNotEmpty) _cityCtrl.text = profile.city;
        if (profile.budgetMaxFcfa != null) {
          _budgetCtrl.text = profile.budgetMaxFcfa.toString();
        }
        if (profile.strongSubjects.isNotEmpty) {
          _strongSubjects
            ..clear()
            ..addAll(profile.strongSubjects);
        }
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = e.message;
      });
    }
  }

  Future<void> _saveAndContinue() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });

    final budgetRaw = _budgetCtrl.text.trim().replaceAll(' ', '');
    final budgetVal = budgetRaw.isEmpty ? null : int.tryParse(budgetRaw);
    if (budgetRaw.isNotEmpty && budgetVal == null) {
      setState(() {
        _saving = false;
        _saveError = 'Saisis un montant valide en FCFA (chiffres uniquement).';
      });
      return;
    }

    try {
      await ref.read(orientationRepositoryProvider).updateOnboardingProfile(
            gradeLevel: _gradeLevel,
            series: _series,
            mobilityPreference: _mobility,
            strongSubjects: _strongSubjects.toList(growable: false),
            birthDate: _birthDate,
            city: _cityCtrl.text,
            budgetMaxFcfa: budgetVal,
          );
      HapticFeedback.lightImpact();
      if (!mounted) return;
      context.push('/orientation/test');
    } on ApiException catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() => _saveError = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon profil scolaire'),
        actions: [
          TextButton(
            onPressed: () => context.push('/orientation/test'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: const Text('Passer'),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const _OnboardingSkeleton()
            : _loadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: HorizonCard(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.wifi_off_rounded,
                              size: 40,
                              color: HorizonColors.errorFg,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _loadError!,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadProfile,
                              child: const Text('Réessayer'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: ListView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.all(16),
                          children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: HorizonStatusBadge(
                          label: 'Étape 1 sur 2 • Sans PII pour l’IA',
                          kind: HorizonStatusKind.validated,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Affinons tes recommandations',
                        style: textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ces critères servent à filtrer les filières compatibles au Tchad, '
                        'en Afrique et en Europe.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      if (_saveError != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: HorizonColors.errorBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _saveError!,
                            style: const TextStyle(
                              color: HorizonColors.errorFg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      HorizonCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Classe actuelle', style: textTheme.titleMedium),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final (code, label) in _gradeOptions)
                                  _ChoiceChipButton(
                                    label: label,
                                    selected: _gradeLevel == code,
                                    onTap: () => setState(() => _gradeLevel = code),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text('Série du Bac', style: textTheme.titleMedium),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final (code, label) in _seriesOptions)
                                  _ChoiceChipButton(
                                    label: label,
                                    selected: _series == code,
                                    onTap: () => setState(() => _series = code),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      HorizonCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Matières où tu es à l’aise', style: textTheme.titleMedium),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final subject in _subjectOptions)
                                  _ChoiceChipButton(
                                    label: subject,
                                    selected: _strongSubjects.contains(subject),
                                    onTap: () {
                                      setState(() {
                                        if (_strongSubjects.contains(subject)) {
                                          _strongSubjects.remove(subject);
                                        } else {
                                          _strongSubjects.add(subject);
                                        }
                                      });
                                    },
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text('Zone d’études souhaitée', style: textTheme.titleMedium),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final (code, label) in _mobilityOptions)
                                  _ChoiceChipButton(
                                    label: label,
                                    selected: _mobility == code,
                                    onTap: () => setState(() => _mobility = code),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      HorizonCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            HorizonBirthDateField(
                              key: const Key('onboarding_birth_date_field'),
                              birthDateIso: _birthDate,
                              label: 'Date de naissance (optionnel, requise pour les dossiers)',
                              onChanged: (iso) => setState(() => _birthDate = iso),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _cityCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Ville (optionnel)',
                                hintText: "ex. N'Djamena, Moundou, Sarh",
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _budgetCtrl,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Budget annuel max en FCFA (optionnel)',
                                hintText: 'ex. 350000',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                          ],
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        decoration: const BoxDecoration(
                          color: HorizonColors.surface,
                          border: Border(
                            top: BorderSide(color: HorizonColors.neutralBorder),
                          ),
                        ),
                        child: HorizonPressable(
                          haptic: HorizonHapticKind.light,
                          onTap: _saving ? null : _saveAndContinue,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 52),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                key: const Key('onboarding_submit_button'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: HorizonColors.amber,
                                  foregroundColor: HorizonColors.textPrimary,
                                ),
                                onPressed: _saving ? null : _saveAndContinue,
                                child: _saving
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: HorizonColors.textPrimary,
                                        ),
                                      )
                                    : const Text('Enregistrer et lancer le test'),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _ChoiceChipButton extends StatelessWidget {
  const _ChoiceChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? HorizonColors.primary : HorizonColors.surfaceLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check_rounded, size: 15, color: HorizonColors.amberGlow),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : HorizonColors.textPrimary,
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSkeleton extends StatelessWidget {
  const _OnboardingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 28,
            width: 180,
            decoration: BoxDecoration(
              color: HorizonColors.neutralBorder,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: HorizonColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: HorizonColors.cardBorder),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: HorizonColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: HorizonColors.cardBorder),
            ),
          ),
        ],
      ),
    );
  }
}
