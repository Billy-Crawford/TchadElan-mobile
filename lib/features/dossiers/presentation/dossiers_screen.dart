import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_birth_date_field.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_segmented_control.dart';
import '../../../core/widgets/horizon_sheet_header.dart';
import '../../../core/widgets/horizon_simple_markdown.dart';
import '../../../core/widgets/horizon_status_badge.dart';
import '../../explore/data/explore_repository.dart';
import '../../explore/domain/explore_models.dart';
import '../../home/data/dashboard_provider.dart';
import '../../orientation/data/orientation_repository.dart';
import '../../orientation/domain/orientation_models.dart';
import '../../profile/data/profile_repository.dart';
import '../data/dossiers_repository.dart';
import '../domain/dossiers_models.dart';

enum _DossiersTab { requests, guides }

class DossiersScreen extends ConsumerStatefulWidget {
  const DossiersScreen({super.key});

  @override
  ConsumerState<DossiersScreen> createState() => _DossiersScreenState();
}

class _DossiersScreenState extends ConsumerState<DossiersScreen> {
  _DossiersTab _tab = _DossiersTab.requests;

  bool _loading = true;
  bool _guidesFromCache = false;
  String? _error;

  List<ContactRequestModel> _requests = const [];
  List<GuideResourceModel> _guides = const [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final repo = ref.read(dossiersRepositoryProvider);
    try {
      if (_tab == _DossiersTab.requests) {
        final items = await repo.fetchContactRequests();
        if (!mounted) return;
        setState(() {
          _requests = items;
          _loading = false;
        });
      } else {
        final res = await repo.fetchGuides();
        if (!mounted) return;
        setState(() {
          _guides = res.data;
          _guidesFromCache = res.fromCache;
          _loading = false;
        });
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  (String, HorizonStatusKind, Color) _statusMeta(HorizonPalette p, String status) {
    return switch (status) {
      'enrolled' || 'accepted' => (
        'Validée / Acceptée',
        HorizonStatusKind.eligible,
        p.sage,
      ),
      'transmitted' || 'in_review' => (
        'Transmise à l’école',
        HorizonStatusKind.validated,
        p.cobalt,
      ),
      'awaiting_parental_consent' => (
        'Accord parental requis',
        HorizonStatusKind.pending,
        p.ochre,
      ),
      _ => (
        'En attente',
        HorizonStatusKind.pending,
        p.ochre,
      ),
    };
  }

  Future<void> _confirmEnrollment(ContactRequestModel req) async {
    HapticFeedback.mediumImpact();
    try {
      await ref.read(dossiersRepositoryProvider).confirmEnrollment(req.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Confirmation enregistrée !')),
      );
      _loadData();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _openCreateContactSheet() async {
    HapticFeedback.selectionClick();
    List<SchoolSummary> schools = const [];
    StudentProfileData? profile;
    try {
      final res = await Future.wait<dynamic>([
        ref.read(exploreRepositoryProvider).fetchSchools(),
        ref.read(orientationRepositoryProvider).fetchProfile(),
      ]);
      schools = (res[0] as OfflineResource<List<SchoolSummary>>).data;
      profile = res[1] as StudentProfileData;
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }

    if (!mounted) return;
    if (schools.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucune école publiée disponible pour le moment.')),
      );
      return;
    }

    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => _CreateContactSheet(
        schools: schools,
        profile: profile,
      ),
    );
    if (created == true) {
      _loadData();
    }
  }

  void _openGuideSheet(GuideResourceModel guide) {
    HapticFeedback.selectionClick();
    final p = context.palette;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          maxChildSize: 0.92,
          minChildSize: 0.45,
          builder: (_, controller) => ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              HorizonSheetHeader(
                title: guide.title,
                subtitle: guide.summary.isNotEmpty ? guide.summary : null,
              ),
              const SizedBox(height: 16),
              HorizonSimpleMarkdown(
                data: guide.contentMarkdown.isEmpty ? guide.summary : guide.contentMarkdown,
                textColor: ctx.palette.ink,
                fontSize: 14.5,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Mes Dossiers',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: atelierSerif(
                        color: p.ink,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_tab == _DossiersTab.requests) ...[
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      key: const Key('dossiers_new_request_button'),
                      onPressed: _openCreateContactSheet,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(44, 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        backgroundColor: p.surface,
                        foregroundColor: p.cobalt,
                        side: BorderSide(color: p.cobalt, width: 1),
                      ),
                      icon: const Icon(CupertinoIcons.plus, size: 15),
                      label: const Text('Demande'),
                    ),
                  ],
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: HorizonSegmentedControl<_DossiersTab>(
                selectedValue: _tab,
                onChanged: (next) {
                  setState(() => _tab = next);
                  _loadData();
                },
                segments: const [
                  HorizonSegment(
                    itemKey: Key('dossiers_tab_requests'),
                    value: _DossiersTab.requests,
                    label: 'Mes demandes',
                  ),
                  HorizonSegment(
                    itemKey: Key('dossiers_tab_guides'),
                    value: _DossiersTab.guides,
                    label: 'Guides dossier',
                  ),
                ],
              ),
            ),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final p = context.palette;

    if (_loading) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (var i = 0; i < 2; i++) ...[
            Container(
              height: 92,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.line),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: HorizonCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CupertinoIcons.wifi_slash, size: 32, color: p.errorFg),
                const SizedBox(height: 12),
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _loadData, child: const Text('Réessayer')),
              ],
            ),
          ),
        ),
      );
    }

    if (_tab == _DossiersTab.requests) {
      if (_requests.isEmpty) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            HorizonCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HorizonStatusBadge(
                    label: 'Protection des mineurs active',
                    kind: HorizonStatusKind.validated,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Aucune demande envoyée pour l’instant',
                    style: atelierSerif(
                      color: p.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tu peux demander une mise en relation avec une école : aucune donnée '
                    'n’est transmise sans ton accord (et celui de ton parent/tuteur si mineur).',
                    style: TextStyle(color: p.muted, fontSize: 13.5, height: 1.44),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _openCreateContactSheet,
                    icon: const Icon(CupertinoIcons.plus, size: 15),
                    label: const Text('Nouvelle demande'),
                  ),
                ],
              ),
            ),
          ],
        );
      }

      return RefreshIndicator(
        color: p.cobalt,
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            for (final req in _requests) ...[
              Builder(
                builder: (_) {
                  final (label, kind, accentColor) = _statusMeta(p, req.status);
                  return Container(
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.line, width: 1),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: accentColor, width: 3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HorizonStatusBadge(label: label, kind: kind),
                          const SizedBox(height: 10),
                          Text(
                            req.schoolName,
                            style: atelierSerif(
                              color: p.ink,
                              fontSize: 17.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (req.programTitle != null &&
                              req.programTitle!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              req.programTitle!,
                              style: TextStyle(color: p.muted, fontSize: 13.5),
                            ),
                          ],
                          if (req.parentalConsent != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Accord parental (${req.parentalConsent!.parentName}) : '
                              '${req.parentalConsent!.status == "granted" ? "Accordé" : "En attente mail"}',
                              style: TextStyle(
                                color: p.muted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          if (req.studentConfirmedEnrollmentAt == null &&
                              (req.status == 'transmitted' ||
                                  req.status == 'accepted')) ...[
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () => _confirmEnrollment(req),
                              child: const Text('Confirmer mon inscription'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      );
    }

    if (_guides.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: HorizonCard(
            tonal: true,
            child: const Text(
              'Les guides de constitution de dossier seront publiés prochainement.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: p.cobalt,
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          if (_guidesFromCache)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
              decoration: BoxDecoration(
                color: p.warningBg,
                border: Border(left: BorderSide(color: p.ochre, width: 2)),
              ),
              child: Text(
                'Guides lus depuis le cache hors-ligne (EF-18)',
                style: TextStyle(
                  color: p.warningFg,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          for (var i = 0; i < _guides.length; i++)
            InkWell(
              onTap: () => _openGuideSheet(_guides[i]),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.line, width: 1)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        (i + 1).toString().padLeft(2, '0'),
                        style: atelierSerif(
                          color: p.cobalt,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _guides[i].title,
                            style: atelierSerif(
                              color: p.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (_guides[i].summary.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              _guides[i].summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.muted,
                                fontSize: 12.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.north_east_rounded, size: 15, color: p.muted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CreateContactSheet extends ConsumerStatefulWidget {
  const _CreateContactSheet({
    required this.schools,
    required this.profile,
  });

  final List<SchoolSummary> schools;
  final StudentProfileData? profile;

  @override
  ConsumerState<_CreateContactSheet> createState() => _CreateContactSheetState();
}

class _CreateContactSheetState extends ConsumerState<_CreateContactSheet> {
  final _motivationCtrl = TextEditingController();
  final _parentNameCtrl = TextEditingController();
  final _parentEmailCtrl = TextEditingController();
  final _parentPhoneCtrl = TextEditingController();

  String? _selectedSchoolId;
  String? _birthDate;
  bool _studentConsent = false;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    if (p != null) {
      if (p.birthDate != null && p.birthDate!.trim().isNotEmpty) {
        _birthDate = p.birthDate!.trim();
      }
      if (p.parentName.isNotEmpty) _parentNameCtrl.text = p.parentName;
      if (p.parentEmail.isNotEmpty) _parentEmailCtrl.text = p.parentEmail;
      if (p.parentPhoneE164.isNotEmpty) {
        _parentPhoneCtrl.text = p.parentPhoneE164.replaceFirst('+235', '').trim();
      }
    }
  }

  SchoolSummary? get _selectedSchool {
    final id = _selectedSchoolId;
    if (id == null) return null;
    for (final school in widget.schools) {
      if (school.id == id) return school;
    }
    return null;
  }

  bool get _needsBirthDateInput {
    final existing = widget.profile?.birthDate;
    return existing == null || existing.trim().isEmpty;
  }

  bool get _requiresParentConsent {
    if (_birthDate != null && _birthDate!.trim().isNotEmpty) {
      return computeIsMinorFromIso(_birthDate) ?? true;
    }
    return widget.profile?.isMinor ?? true;
  }

  @override
  void dispose() {
    _motivationCtrl.dispose();
    _parentNameCtrl.dispose();
    _parentEmailCtrl.dispose();
    _parentPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedSchoolId == null || _selectedSchoolId!.isEmpty) {
      HapticFeedback.heavyImpact();
      setState(
        () => _error = 'Choisis un établissement avant d’envoyer ta demande.',
      );
      return;
    }
    if (_birthDate == null || _birthDate!.trim().isEmpty) {
      HapticFeedback.heavyImpact();
      setState(
        () => _error = 'Indique ta date de naissance avant d’envoyer ta demande.',
      );
      return;
    }
    if (!_studentConsent) {
      HapticFeedback.heavyImpact();
      setState(() => _error = 'Ton consentement explicite est obligatoire.');
      return;
    }
    if (_requiresParentConsent &&
        (_parentNameCtrl.text.trim().isEmpty ||
            !_parentEmailCtrl.text.contains('@'))) {
      HapticFeedback.heavyImpact();
      setState(() {
        _error =
            'Pour un élève mineur, indique le nom et l’e-mail du parent/tuteur (EF-16).';
      });
      return;
    }
    if (_submitting) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      if (_birthDate != widget.profile?.birthDate) {
        await ref.read(profileRepositoryProvider).updateProfile(birthDate: _birthDate);
        ref.invalidate(fullProfileProvider);
        ref.invalidate(dashboardDataProvider);
      }
      await ref.read(dossiersRepositoryProvider).createContactRequest(
            schoolId: _selectedSchoolId!,
            motivationMessage: _motivationCtrl.text,
            studentConsent: _studentConsent,
            parentName: _parentNameCtrl.text,
            parentEmail: _parentEmailCtrl.text,
            parentPhone: _parentPhoneCtrl.text,
          );
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() {
        _submitting = false;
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
                title: 'Demander un contact école',
                subtitle: 'Mise en relation encadrée et 100 % consentie',
              ),
              const SizedBox(height: 14),
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.errorBg,
                    borderRadius: BorderRadius.circular(12),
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
                const SizedBox(height: 12),
              ],
              DropdownButtonFormField<String>(
                key: const Key('contact_school_dropdown'),
                initialValue: _selectedSchoolId,
                isExpanded: true,
                hint: const Text('Choisir un établissement'),
                decoration: const InputDecoration(labelText: 'Établissement'),
                items: [
                  for (final school in widget.schools)
                    DropdownMenuItem(
                      value: school.id,
                      child: Text(
                        '${school.name} · ${school.isPartner ? "Partenaire" : "Non partenaire"}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (val) {
                  setState(() {
                    _selectedSchoolId = val;
                    _error = null;
                  });
                },
              ),
              if (_selectedSchool != null) ...[
                const SizedBox(height: 6),
                Text(
                  _selectedSchool!.isPartner
                      ? 'Établissement partenaire'
                      : 'Établissement non partenaire (annuaire neutre)',
                  style: TextStyle(
                    color: p.cobalt,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _motivationCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Message court (optionnel)',
                  hintText: 'Ex. Je prépare le Bac D et vise cette filière.',
                ),
              ),
              if (_needsBirthDateInput) ...[
                const SizedBox(height: 14),
                Text(
                  'Âge requis avant mise en relation (EF-16)',
                  style: TextStyle(
                    color: p.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 6),
                HorizonBirthDateField(
                  key: const Key('contact_birth_date_field'),
                  birthDateIso: _birthDate,
                  onChanged: (iso) => setState(() {
                    _birthDate = iso;
                    _error = null;
                  }),
                ),
              ],
              if (_requiresParentConsent) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  decoration: BoxDecoration(
                    color: p.warningBg,
                    border: Border(left: BorderSide(color: p.ochre, width: 2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Protection des mineurs (EF-16)',
                        style: TextStyle(
                          color: p.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Un lien de confirmation sera envoyé par e-mail à ton parent/tuteur avant toute transmission.',
                        style: TextStyle(fontSize: 12, color: p.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('contact_parent_name_field'),
                  controller: _parentNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nom du parent / tuteur',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('contact_parent_email_field'),
                  controller: _parentEmailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-mail du parent / tuteur',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _parentPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Téléphone parent (optionnel)',
                    prefixText: '+235 ',
                  ),
                ),
              ] else ...[
                const SizedBox(height: 12),
                Text(
                  'Statut majeur : aucun accord parental requis (les mineurs suivent une validation parentale par e-mail).',
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.line, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Données transmises à l’établissement',
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '— Prénom, nom, classe, série et établissement actuel\n'
                      '— Adresse e-mail et numéro de téléphone\n'
                      '— Ton message de motivation (si renseigné)\n'
                      '— Accord parental par e-mail si tu es mineur',
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _studentConsent = !_studentConsent);
                },
                child: Row(
                  children: [
                    Checkbox(
                      key: const Key('contact_student_consent_checkbox'),
                      value: _studentConsent,
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        setState(() => _studentConsent = v ?? false);
                      },
                    ),
                    const Expanded(
                      child: Text(
                        'J’ai lu la liste des données transmises et j’autorise TchadElan à contacter cet établissement.',
                        style: TextStyle(fontSize: 13.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                key: const Key('contact_submit_button'),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Envoyer ma demande'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
