import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_status_badge.dart';
import '../data/explore_repository.dart';
import '../domain/explore_models.dart';

enum _ExploreTab { programs, careers, schools }

const _zones = <(String, String)>[
  ('', 'Toutes'),
  ('tchad', 'Tchad'),
  ('africa', 'Afrique'),
  ('europe', 'Europe'),
];

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchCtrl = TextEditingController();

  _ExploreTab _tab = _ExploreTab.programs;
  String _zone = '';

  bool _loading = true;
  bool _fromCache = false;
  String? _error;

  List<ProgramSummary> _programs = const [];
  List<CareerSummary> _careers = const [];
  List<SchoolSummary> _schools = const [];

  @override
  void initState() {
    super.initState();
    _loadCurrentTab();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentTab() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final repo = ref.read(exploreRepositoryProvider);
    final query = _searchCtrl.text;

    try {
      switch (_tab) {
        case _ExploreTab.programs:
          final res = await repo.fetchPrograms(query: query, zone: _zone);
          if (!mounted) return;
          setState(() {
            _programs = res.data;
            _fromCache = res.fromCache;
            _loading = false;
          });
        case _ExploreTab.careers:
          final res = await repo.fetchCareers(query: query);
          if (!mounted) return;
          setState(() {
            _careers = res.data;
            _fromCache = res.fromCache;
            _loading = false;
          });
        case _ExploreTab.schools:
          final res = await repo.fetchSchools(query: query, zone: _zone);
          if (!mounted) return;
          setState(() {
            _schools = res.data;
            _fromCache = res.fromCache;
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

  Future<void> _openProgramDetail(ProgramSummary summary) async {
    HapticFeedback.selectionClick();
    try {
      final res =
          await ref.read(exploreRepositoryProvider).fetchProgramDetail(summary.slug);
      if (!mounted) return;
      _showDetailSheet(
        title: res.data.summary.title,
        subtitle: res.data.summary.level,
        fromCache: res.fromCache,
        verifiedAt: res.data.summary.verifiedAt,
        bodyChildren: [
          Text(res.data.summary.summary),
          if (res.data.admissionRequirements.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Conditions d’accès',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(res.data.admissionRequirements),
          ],
          if (res.data.outletsByZone.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Débouchés par zone',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            for (final entry in res.data.outletsByZone.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• ${entry.key.toUpperCase()} : ${entry.value}'),
              ),
          ],
        ],
        ctaLabel: 'Poser une question à l’IA',
        onCta: () => context.go('/chat'),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _openCareerDetail(CareerSummary summary) async {
    HapticFeedback.selectionClick();
    try {
      final res =
          await ref.read(exploreRepositoryProvider).fetchCareerDetail(summary.slug);
      if (!mounted) return;
      _showDetailSheet(
        title: res.data.summary.title,
        subtitle: 'Fiche métier vérifiée',
        fromCache: res.fromCache,
        verifiedAt: res.data.summary.verifiedAt,
        bodyChildren: [
          Text(res.data.summary.description),
          if (res.data.requiredSkills.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Compétences clés',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(res.data.requiredSkills.join(' • ')),
          ],
          if (res.data.evolutionProspects.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Perspectives d’évolution',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(res.data.evolutionProspects),
          ],
        ],
        ctaLabel: 'Explorer avec le Conseiller IA',
        onCta: () => context.go('/chat'),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _openSchoolDetail(SchoolSummary summary) async {
    HapticFeedback.selectionClick();
    try {
      final res =
          await ref.read(exploreRepositoryProvider).fetchSchoolDetail(summary.slug);
      if (!mounted) return;
      _showDetailSheet(
        title: res.data.summary.name,
        subtitle: '${res.data.summary.city}, ${res.data.summary.country}',
        fromCache: res.fromCache,
        verifiedAt: res.data.summary.verifiedAt,
        bodyChildren: [
          Text(
            res.data.description.isEmpty
                ? 'Établissement répertorié dans l’annuaire neutre TchadElan.'
                : res.data.description,
          ),
          if (res.data.admissionDeadlines.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Calendrier d’admission',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(res.data.admissionDeadlines),
          ],
        ],
        ctaLabel: 'Demander une mise en relation',
        onCta: () => context.go('/dossiers'),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  void _showDetailSheet({
    required String title,
    required String subtitle,
    required bool fromCache,
    required String? verifiedAt,
    required List<Widget> bodyChildren,
    required String ctaLabel,
    required VoidCallback onCta,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: HorizonColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (_, controller) => ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (fromCache)
                    const HorizonStatusBadge(
                      label: 'Enregistrée hors-ligne EF-18',
                      kind: HorizonStatusKind.validated,
                    )
                  else
                    HorizonStatusBadge(
                      label: verifiedAt != null && verifiedAt.length >= 10
                          ? 'Vérifiée le ${verifiedAt.substring(0, 10)}'
                          : 'Fiche vérifiée',
                      kind: HorizonStatusKind.eligible,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(ctx).textTheme.headlineSmall),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: HorizonColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              ...bodyChildren,
              const SizedBox(height: 20),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      onCta();
                    },
                    child: Text(ctaLabel, textAlign: TextAlign.center),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Débouchés & Fiches'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _loadCurrentTab,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Segmented switcher
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: HorizonColors.surfaceLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  _SegmentTab(
                    key: const Key('explore_tab_programs'),
                    label: 'Filières',
                    selected: _tab == _ExploreTab.programs,
                    onTap: () {
                      setState(() => _tab = _ExploreTab.programs);
                      _loadCurrentTab();
                    },
                  ),
                  _SegmentTab(
                    key: const Key('explore_tab_careers'),
                    label: 'Métiers',
                    selected: _tab == _ExploreTab.careers,
                    onTap: () {
                      setState(() => _tab = _ExploreTab.careers);
                      _loadCurrentTab();
                    },
                  ),
                  _SegmentTab(
                    key: const Key('explore_tab_schools'),
                    label: 'Écoles',
                    selected: _tab == _ExploreTab.schools,
                    onTap: () {
                      setState(() => _tab = _ExploreTab.schools);
                      _loadCurrentTab();
                    },
                  ),
                ],
              ),
            ),
          ),

          // Search + zone filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              key: const Key('explore_search_field'),
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _loadCurrentTab(),
              decoration: InputDecoration(
                hintText: 'Rechercher une filière, un métier, une école...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  tooltip: 'Chercher',
                  onPressed: _loadCurrentTab,
                  icon: const Icon(Icons.arrow_forward_rounded),
                ),
              ),
            ),
          ),

          if (_tab != _ExploreTab.careers) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _zones.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final (code, label) = _zones[idx];
                  final active = _zone == code;
                  return ChoiceChip(
                    label: Text(label),
                    selected: active,
                    selectedColor: HorizonColors.primary,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : HorizonColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _zone = code);
                      _loadCurrentTab();
                    },
                  );
                },
              ),
            ),
          ],

          if (_fromCache)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: HorizonColors.warningBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Mode hors-ligne • Fiches en cache local (EF-18)',
                  style: TextStyle(
                    color: HorizonColors.warningFg,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

          const SizedBox(height: 8),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (var i = 0; i < 3; i++) ...[
            Container(
              height: 112,
              decoration: BoxDecoration(
                color: HorizonColors.surface,
                borderRadius: BorderRadius.circular(20),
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
                const Icon(Icons.wifi_off_rounded, size: 40, color: HorizonColors.errorFg),
                const SizedBox(height: 12),
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadCurrentTab,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isEmpty = switch (_tab) {
      _ExploreTab.programs => _programs.isEmpty,
      _ExploreTab.careers => _careers.isEmpty,
      _ExploreTab.schools => _schools.isEmpty,
    };

    if (isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: HorizonCard(
            tonal: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.search_off_rounded, size: 38, color: HorizonColors.primary),
                const SizedBox(height: 10),
                const Text(
                  'Aucune fiche ne correspond à ce filtre.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _zone = '');
                    _loadCurrentTab();
                  },
                  child: const Text('Réinitialiser les filtres'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: HorizonColors.primary,
      onRefresh: _loadCurrentTab,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (_tab == _ExploreTab.programs)
            for (final program in _programs) ...[
              HorizonPressable(
                haptic: HorizonHapticKind.selection,
                onTap: () => _openProgramDetail(program),
                child: HorizonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (program.level.isNotEmpty)
                            HorizonStatusBadge(
                              label: program.level,
                              kind: HorizonStatusKind.validated,
                            ),
                          if (program.compatibleSeries.isNotEmpty)
                            HorizonStatusBadge(
                              label: 'Séries ${program.compatibleSeries.join("/")}',
                              kind: HorizonStatusKind.eligible,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        program.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        program.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (program.costMinFcfa != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Coût indicatif : dès ${program.costMinFcfa} FCFA/an',
                          style: const TextStyle(
                            color: HorizonColors.primaryDeep,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          if (_tab == _ExploreTab.careers)
            for (final career in _careers) ...[
              HorizonPressable(
                haptic: HorizonHapticKind.selection,
                onTap: () => _openCareerDetail(career),
                child: HorizonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HorizonStatusBadge(
                        label: 'Métier documenté',
                        kind: HorizonStatusKind.eligible,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        career.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        career.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          if (_tab == _ExploreTab.schools) ...[
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: HorizonStatusBadge(
                label: 'Annuaire neutre • Sans classement sponsorisé',
                kind: HorizonStatusKind.validated,
              ),
            ),
            for (final school in _schools) ...[
              HorizonPressable(
                haptic: HorizonHapticKind.selection,
                onTap: () => _openSchoolDetail(school),
                child: HorizonCard(
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: HorizonColors.surfaceLow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.account_balance_rounded,
                          color: HorizonColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              school.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${school.city}, ${school.country}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: HorizonColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? HorizonColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x0F1E3A8A),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? HorizonColors.primaryDeep : HorizonColors.textSecondary,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
