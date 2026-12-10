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
import '../../auth/application/auth_session_provider.dart';
import '../../home/data/dashboard_provider.dart';
import '../../orientation/domain/orientation_models.dart';
import '../data/profile_repository.dart';
import '../domain/profile_models.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _openEditSheet(
    BuildContext context,
    WidgetRef ref,
    StudentProfileData profile,
  ) async {
    HapticFeedback.selectionClick();
    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: HorizonColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditProfileSheet(profile: profile),
    );
    if (updated == true) {
      ref.invalidate(fullProfileProvider);
      ref.invalidate(dashboardDataProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncBundle = ref.watch(fullProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () => ref.invalidate(fullProfileProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: asyncBundle.when(
          loading: () => const _ProfileSkeleton(),
          error: (err, _) => Center(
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
                      err is ApiException
                          ? err.message
                          : 'Impossible de charger ton profil.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(fullProfileProvider),
                      child: const Text('Réessayer'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      key: const Key('profile_sign_out_button'),
                      onPressed: () => ref.read(authSessionProvider.notifier).signOut(),
                      child: const Text('Se déconnecter'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          data: (bundle) => RefreshIndicator(
            color: HorizonColors.primary,
            onRefresh: () async {
              ref.invalidate(fullProfileProvider);
              await ref.read(fullProfileProvider.future);
            },
            child: _ProfileContent(
              bundle: bundle,
              onEdit: () => _openEditSheet(context, ref, bundle.profile),
              onSignOut: () => ref.read(authSessionProvider.notifier).signOut(),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({
    required this.bundle,
    required this.onEdit,
    required this.onSignOut,
  });

  final FullProfileBundle bundle;
  final VoidCallback onEdit;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final user = bundle.user;
    final profile = bundle.profile;
    final fullName = (user?.fullName.isNotEmpty == true) ? user!.fullName : 'Élève TchadElan';
    final initials = fullName
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final pct = profile.completionPercentage.clamp(0, 100);
    final parsedBirth = parseIsoDate(profile.birthDate);
    final birthAge = computeAgeFromIso(profile.birthDate);
    final birthDateDisplay = parsedBirth != null && birthAge != null
        ? '${formatDisplayDate(parsedBirth)} ($birthAge ans)'
        : 'Non renseignée (requise pour les dossiers)';
    final minorBadgeText = (profile.birthDate == null || profile.birthDate!.trim().isEmpty)
        ? 'Âge à renseigner'
        : profile.isMinor == false
            ? 'Compte majeur'
            : 'Mineur • Protection EF-16';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // 1. Identity Card (Deep Navy Stitch Header)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: ShapeDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [HorizonColors.primaryDeep, HorizonColors.primary],
            ),
            shape: ContinuousRectangleBorder(
              borderRadius: BorderRadius.circular(36),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x2800236F),
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      initials.isEmpty ? 'TE' : initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (user != null && user.email.isNotEmpty)
                          Text(
                            user.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFDCE9FF),
                              fontSize: 12.5,
                            ),
                          ),
                        if (user?.phoneE164 != null && user!.phoneE164!.isNotEmpty)
                          Text(
                            user.phoneE164!,
                            style: const TextStyle(
                              color: HorizonColors.amberSoft,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      minorBadgeText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: HorizonColors.amberGlow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Profil $pct %',
                      style: const TextStyle(
                        color: HorizonColors.textPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. Academic & Guardian Details
        HorizonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text('Parcours & Coordonnées', style: textTheme.titleMedium),
                  ),
                  TextButton.icon(
                    key: const Key('profile_edit_button'),
                    onPressed: onEdit,
                    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Modifier'),
                  ),
                ],
              ),
              const Divider(height: 16),
              _InfoLine(
                label: 'Date de naissance',
                value: birthDateDisplay,
              ),
              _InfoLine(
                label: 'Établissement',
                value: profile.schoolName.isEmpty ? 'Non renseigné' : profile.schoolName,
              ),
              _InfoLine(
                label: 'Ville',
                value: profile.city.isEmpty ? 'Non renseignée' : profile.city,
              ),
              _InfoLine(
                label: 'Classe / Série',
                value: '${profile.gradeLevel.isEmpty ? "-" : profile.gradeLevel} • '
                    '${profile.series.isEmpty ? "-" : "Série ${profile.series}"}',
              ),
              _InfoLine(
                label: 'Budget max',
                value: profile.budgetMaxFcfa == null
                    ? 'Non défini'
                    : '${profile.budgetMaxFcfa} FCFA/an',
              ),
              if (profile.parentName.isNotEmpty || profile.parentEmail.isNotEmpty)
                _InfoLine(
                  label: 'Parent / Tuteur',
                  value: '${profile.parentName} (${profile.parentEmail})',
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Orientation Sessions History
        HorizonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Historique RIASEC (${bundle.sessions.length})',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (bundle.sessions.isEmpty)
                Text(
                  'Aucun test RIASEC enregistré pour le moment.',
                  style: textTheme.bodyMedium,
                )
              else
                for (final sess in bundle.sessions.take(5)) ...[
                  HorizonPressable(
                    haptic: HorizonHapticKind.selection,
                    onTap: () => context.push('/orientation/result', extra: sess),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: HorizonColors.surfaceLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Profil : ${sess.topCodes.join(" - ")}',
                                  style: const TextStyle(
                                    color: HorizonColors.primaryDeep,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  sess.completedAt.length >= 10
                                      ? 'Complété le ${sess.completedAt.substring(0, 10)}'
                                      : 'Session enregistrée',
                                  style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: HorizonColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              if (bundle.snapshots.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Snapshots annuels (EF-15) : ${bundle.snapshots.length}',
                  style: const TextStyle(
                    color: HorizonColors.textSecondary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4. Privacy & Sign Out
        HorizonCard(
          tonal: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: HorizonStatusBadge(
                  label: 'Zéro PII envoyée à l’IA',
                  kind: HorizonStatusKind.eligible,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Ton nom, e-mail et téléphone restent strictement privés et ne sont '
                'jamais transmis au modèle Gemini.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    key: const Key('profile_sign_out_button'),
                    onPressed: onSignOut,
                    child: const Text('Se déconnecter'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                color: HorizonColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: HorizonColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet({required this.profile});

  final StudentProfileData profile;

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  late final TextEditingController _schoolCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _budgetCtrl;
  late final TextEditingController _parentNameCtrl;
  late final TextEditingController _parentEmailCtrl;

  String? _birthDate;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _birthDate = widget.profile.birthDate;
    _schoolCtrl = TextEditingController(text: widget.profile.schoolName);
    _cityCtrl = TextEditingController(text: widget.profile.city);
    _budgetCtrl = TextEditingController(
      text: widget.profile.budgetMaxFcfa?.toString() ?? '',
    );
    _parentNameCtrl = TextEditingController(text: widget.profile.parentName);
    _parentEmailCtrl = TextEditingController(text: widget.profile.parentEmail);
  }

  @override
  void dispose() {
    _schoolCtrl.dispose();
    _cityCtrl.dispose();
    _budgetCtrl.dispose();
    _parentNameCtrl.dispose();
    _parentEmailCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final rawBudget = _budgetCtrl.text.trim().replaceAll(' ', '');
    final budgetVal = rawBudget.isEmpty ? null : int.tryParse(rawBudget);
    if (rawBudget.isNotEmpty && budgetVal == null) {
      setState(() => _error = 'Budget invalide (chiffres uniquement).');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref.read(profileRepositoryProvider).updateProfile(
            birthDate: _birthDate,
            schoolName: _schoolCtrl.text,
            city: _cityCtrl.text,
            budgetMaxFcfa: budgetVal,
            parentName: _parentNameCtrl.text,
            parentEmail: _parentEmailCtrl.text,
          );
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Modifier mon profil',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 12),
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: HorizonColors.errorBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: HorizonColors.errorFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              HorizonBirthDateField(
                key: const Key('profile_edit_birth_date_field'),
                birthDateIso: _birthDate,
                onChanged: (iso) => setState(() => _birthDate = iso),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('profile_edit_school_field'),
                controller: _schoolCtrl,
                decoration: const InputDecoration(labelText: 'Lycée / Établissement'),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('profile_edit_city_field'),
                controller: _cityCtrl,
                decoration: const InputDecoration(labelText: 'Ville'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _budgetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Budget max FCFA/an'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _parentNameCtrl,
                decoration: const InputDecoration(labelText: 'Nom parent / tuteur'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _parentEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'E-mail parent / tuteur'),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    key: const Key('profile_edit_save_button'),
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Enregistrer'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          height: 140,
          decoration: BoxDecoration(
            color: HorizonColors.surfaceHigh,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 170,
          decoration: BoxDecoration(
            color: HorizonColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ],
    );
  }
}
