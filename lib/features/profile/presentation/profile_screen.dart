import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../core/utils/horizon_formatters.dart';
import '../../../core/widgets/horizon_birth_date_field.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_segmented_control.dart';
import '../../../core/widgets/horizon_sheet_header.dart';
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
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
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
    final themeMode = ref.watch(themeModeProvider);
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.bg,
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
                    Icon(CupertinoIcons.wifi_slash, size: 32, color: p.errorFg),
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
            color: p.cobalt,
            onRefresh: () async {
              ref.invalidate(fullProfileProvider);
              await ref.read(fullProfileProvider.future);
            },
            child: _ProfileContent(
              bundle: bundle,
              themeMode: themeMode,
              onThemeModeChanged: (mode) =>
                  ref.read(themeModeProvider.notifier).setThemeMode(mode),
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
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onEdit,
    required this.onSignOut,
  });

  final FullProfileBundle bundle;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final VoidCallback onEdit;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final user = bundle.user;
    final profile = bundle.profile;
    final fullName =
        (user?.fullName.isNotEmpty == true) ? user!.fullName : 'Élève TchadElan';
    final initials = fullName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final pct = profile.completionPercentage.clamp(0, 100);
    final birthAge = computeAgeFromIso(profile.birthDate);
    final formattedBirth = formatFrenchDate(profile.birthDate);
    final birthDateDisplay = formattedBirth.isNotEmpty && birthAge != null
        ? '$formattedBirth ($birthAge ans)'
        : 'À renseigner';
    final statusBadgeLabel =
        (profile.birthDate == null || profile.birthDate!.trim().isEmpty)
            ? 'Âge à renseigner · $pct %'
            : profile.isMinor == false
                ? 'Majeur · $pct %'
                : 'Mineur · $pct %';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      children: [
        // 1. En-tête Atelier Serif + Modifier
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'Mon Profil',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: atelierSerif(
                  color: p.ink,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              key: const Key('profile_edit_button'),
              onPressed: onEdit,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(44, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              icon: const Icon(CupertinoIcons.pencil, size: 15),
              label: const Text('Modifier'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 2. Carte identité Atelier
        HorizonCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.ink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  initials.isEmpty ? 'TE' : initials,
                  style: atelierSerif(
                    color: p.bg,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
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
                      style: atelierSerif(
                        color: p.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (user != null && user.email.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.muted, fontSize: 12.5),
                      ),
                    ],
                    const SizedBox(height: 8),
                    HorizonStatusBadge(
                      label: statusBadgeLabel,
                      kind: HorizonStatusKind.validated,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Sélecteur de thème Clair / Sombre / Système
        Text(
          'APPARENCE',
          style: TextStyle(
            color: p.muted,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 8),
        HorizonSegmentedControl<ThemeMode>(
          selectedValue: themeMode,
          onChanged: onThemeModeChanged,
          segments: const [
            HorizonSegment(
              itemKey: Key('theme_mode_system'),
              value: ThemeMode.system,
              label: 'Système',
            ),
            HorizonSegment(
              itemKey: Key('theme_mode_light'),
              value: ThemeMode.light,
              label: 'Clair',
            ),
            HorizonSegment(
              itemKey: Key('theme_mode_dark'),
              value: ThemeMode.dark,
              label: 'Sombre',
            ),
          ],
        ),
        const SizedBox(height: 18),

        // 4. Grille Bento 2×2 pour le parcours scolaire
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MetricCell(
                label: 'CLASSE & SÉRIE',
                value:
                    '${formatGradeLevel(profile.gradeLevel)} · ${profile.series.isEmpty ? "-" : "Série ${profile.series}"}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCell(
                label: 'BUDGET MAX',
                value: profile.budgetMaxFcfa == null
                    ? 'Non défini'
                    : formatFcfa(profile.budgetMaxFcfa!),
                tabular: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MetricCell(
                label: 'VILLE',
                value: profile.city.isEmpty
                    ? 'Non renseignée'
                    : formatCity(profile.city),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCell(
                label: 'NAISSANCE',
                value: birthDateDisplay,
                tabular: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _MetricCell(
          label: 'ÉTABLISSEMENT ACTUEL',
          value: profile.schoolName.isEmpty ? 'Non renseigné' : profile.schoolName,
        ),
        if (profile.parentName.isNotEmpty || profile.parentEmail.isNotEmpty) ...[
          const SizedBox(height: 10),
          _MetricCell(
            label: 'PARENT / TUTEUR',
            value: '${profile.parentName} (${profile.parentEmail})',
          ),
        ],
        const SizedBox(height: 22),

        // 5. Timeline verticale Historique RIASEC
        Text(
          'HISTORIQUE RIASEC (${bundle.sessions.length})',
          style: TextStyle(
            color: p.muted,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 10),
        if (bundle.sessions.isEmpty && bundle.snapshots.isEmpty)
          HorizonCard(
            tonal: true,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aucun test RIASEC enregistré',
                  style: TextStyle(
                    color: p.ink,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lance le questionnaire depuis ton carnet d’accueil.',
                  style: TextStyle(color: p.muted, fontSize: 13),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < bundle.sessions.take(5).length; i++)
                  _TimelineSessionItem(
                    session: bundle.sessions[i],
                    isLast: i == bundle.sessions.take(5).length - 1 &&
                        bundle.snapshots.isEmpty,
                    onTap: () => context.push(
                      '/orientation/result',
                      extra: bundle.sessions[i],
                    ),
                  ),
                if (bundle.snapshots.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: p.surfaceSubtle,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.line, width: 1),
                      ),
                      child: Text(
                        'Snapshots annuels (EF-15) : ${bundle.snapshots.length}',
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 20),

        // 6. Confidentialité
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surfaceSubtle,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.line, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Échanges anonymes avec le Conseiller IA',
                style: TextStyle(
                  color: p.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ton nom, e-mail et téléphone ne sont jamais transmis au modèle Gemini.',
                style: TextStyle(color: p.muted, fontSize: 12.5, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 7. Déconnexion compacte contour rouge fin
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const Key('profile_sign_out_button'),
            onPressed: onSignOut,
            style: OutlinedButton.styleFrom(
              backgroundColor: p.errorBg,
              foregroundColor: p.errorFg,
              side: BorderSide(color: p.errorFg, width: 1),
            ),
            icon: const Icon(CupertinoIcons.square_arrow_right, size: 16),
            label: const Text('Se déconnecter'),
          ),
        ),
      ],
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: p.muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              color: p.ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.15,
              fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineSessionItem extends StatelessWidget {
  const _TimelineSessionItem({
    required this.session,
    required this.isLast,
    required this.onTap,
  });

  final OrientationSessionResult session;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final d = formatFrenchDate(session.completedAt);
    final subtitle = d.isNotEmpty ? 'Complété le $d' : 'Session enregistrée';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: p.cobalt,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 1.5,
                    height: 28,
                    margin: const EdgeInsets.only(top: 4),
                    color: p.line,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profil : ${session.topCodes.join(" - ")}',
                    style: atelierSerif(
                      color: p.ink,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: p.muted, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Icon(Icons.north_east_rounded, size: 15, color: p.muted),
            ),
          ],
        ),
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
    final p = context.palette;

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
                    color: p.errorBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.errorBorder),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: p.errorFg,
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
              ElevatedButton(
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
    final p = context.palette;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          height: 88,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.line),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.line),
          ),
        ),
      ],
    );
  }
}
