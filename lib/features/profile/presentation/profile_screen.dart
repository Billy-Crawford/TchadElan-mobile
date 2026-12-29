import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/utils/horizon_formatters.dart';
import '../../../core/widgets/horizon_birth_date_field.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_grouped_list.dart';
import '../../../core/widgets/horizon_sheet_header.dart';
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
      backgroundColor: HorizonColors.canvas,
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
                      CupertinoIcons.wifi_slash,
                      size: 36,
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
    final birthAge = computeAgeFromIso(profile.birthDate);
    final formattedBirth = formatFrenchDate(profile.birthDate);
    final birthDateDisplay = formattedBirth.isNotEmpty && birthAge != null
        ? '$formattedBirth ($birthAge ans)'
        : 'Non renseignée (requise pour les dossiers)';
    final statusLine = (profile.birthDate == null || profile.birthDate!.trim().isEmpty)
        ? 'Âge à renseigner · Profil $pct %'
        : profile.isMinor == false
            ? 'Majeur · Profil $pct %'
            : 'Mineur · Accord parental requis · Profil $pct %';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Text(
          'Mon Profil',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: 14),

        // 1. Apple ID-style Flat White Identity Card
        HorizonCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: HorizonColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initials.isEmpty ? 'TE' : initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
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
                        color: HorizonColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    if (user != null && user.email.isNotEmpty)
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: HorizonColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      statusLine,
                      style: const TextStyle(
                        color: HorizonColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 2. iOS Settings Grouped Section — Parcours & Coordonnées
        HorizonGroupedSection(
          title: 'Parcours & Coordonnées',
          trailing: GestureDetector(
            key: const Key('profile_edit_button'),
            onTap: onEdit,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(
                'Modifier',
                style: TextStyle(
                  color: HorizonColors.primary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          children: [
            HorizonGroupedRow(
              title: 'Date de naissance',
              subtitle: birthDateDisplay,
            ),
            HorizonGroupedRow(
              title: 'Établissement',
              subtitle: profile.schoolName.isEmpty ? 'Non renseigné' : profile.schoolName,
            ),
            HorizonGroupedRow(
              title: 'Ville',
              subtitle: profile.city.isEmpty
                  ? 'Non renseignée'
                  : formatCity(profile.city),
            ),
            HorizonGroupedRow(
              title: 'Classe & Série',
              subtitle: '${formatGradeLevel(profile.gradeLevel)} · '
                  '${profile.series.isEmpty ? "-" : "Série ${profile.series}"}',
            ),
            HorizonGroupedRow(
              title: 'Budget max',
              subtitle: profile.budgetMaxFcfa == null
                  ? 'Non défini'
                  : formatFcfa(profile.budgetMaxFcfa!),
              showDivider:
                  profile.parentName.isNotEmpty || profile.parentEmail.isNotEmpty,
            ),
            if (profile.parentName.isNotEmpty || profile.parentEmail.isNotEmpty)
              HorizonGroupedRow(
                title: 'Parent / Tuteur',
                subtitle: '${profile.parentName} (${profile.parentEmail})',
                showDivider: false,
              ),
          ],
        ),
        const SizedBox(height: 22),

        // 3. Historique RIASEC
        HorizonGroupedSection(
          title: 'Historique RIASEC (${bundle.sessions.length})',
          children: [
            if (bundle.sessions.isEmpty)
              const HorizonGroupedRow(
                title: 'Aucun test RIASEC enregistré',
                subtitle: 'Lance le questionnaire depuis l’accueil.',
                showDivider: false,
              )
            else ...[
              for (var i = 0; i < bundle.sessions.take(5).length; i++)
                HorizonGroupedRow(
                  title: 'Profil : ${bundle.sessions[i].topCodes.join(" - ")}',
                  subtitle: () {
                    final d = formatFrenchDate(bundle.sessions[i].completedAt);
                    return d.isNotEmpty ? 'Complété le $d' : 'Session enregistrée';
                  }(),
                  showChevron: true,
                  showDivider: i < bundle.sessions.take(5).length - 1 ||
                      bundle.snapshots.isNotEmpty,
                  onTap: () => context.push(
                    '/orientation/result',
                    extra: bundle.sessions[i],
                  ),
                ),
            ],
            if (bundle.snapshots.isNotEmpty)
              HorizonGroupedRow(
                title: 'Snapshots annuels (EF-15) : ${bundle.snapshots.length}',
                showDivider: false,
              ),
          ],
        ),
        const SizedBox(height: 22),

        // 4. Confidentialité
        const HorizonGroupedSection(
          title: 'Confidentialité',
          children: [
            HorizonGroupedRow(
              title: 'Échanges anonymes avec le Conseiller IA',
              subtitle:
                  'Ton nom, e-mail et téléphone ne sont jamais transmis au modèle Gemini.',
              showDivider: false,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 5. Standalone iOS Sign Out Cell
        HorizonGroupedSection(
          children: [
            HorizonGroupedRow(
              key: const Key('profile_sign_out_button'),
              title: 'Se déconnecter',
              destructive: true,
              showDivider: false,
              onTap: onSignOut,
            ),
          ],
        ),
      ],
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
              const HorizonSheetHeader(
                title: 'Modifier mon profil',
                subtitle: 'Tes informations restent strictement confidentielles',
              ),
              const SizedBox(height: 14),
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: HorizonColors.errorBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: HorizonColors.errorFg,
                      fontWeight: FontWeight.w500,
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
          height: 88,
          decoration: BoxDecoration(
            color: HorizonColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 210,
          decoration: BoxDecoration(
            color: HorizonColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ],
    );
  }
}
