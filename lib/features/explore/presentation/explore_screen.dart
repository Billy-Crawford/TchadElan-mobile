import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/utils/horizon_formatters.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_grouped_list.dart';
import '../../../core/widgets/horizon_segmented_control.dart';
import '../../../core/widgets/horizon_sheet_header.dart';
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
        confidenceLevel: res.data.summary.confidenceLevel,
        sources: res.data.sources,
        bodyChildren: [
          Text(
            res.data.summary.summary,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (res.data.summary.costMinFcfa != null) ...[
            const SizedBox(height: 16),
            const _DetailLabel('COÛT INDICATIF'),
            const SizedBox(height: 4),
            Text(
              res.data.summary.costMaxFcfa != null &&
                      res.data.summary.costMaxFcfa! > res.data.summary.costMinFcfa!
                  ? '${formatFcfa(res.data.summary.costMinFcfa!, perYear: false)} – ${formatFcfa(res.data.summary.costMaxFcfa!)}'
                  : 'Dès ${formatFcfa(res.data.summary.costMinFcfa!)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: HorizonColors.textPrimary,
                  ),
            ),
          ],
          if (res.data.admissionRequirements.isNotEmpty) ...[
            const SizedBox(height: 16),
            const _DetailLabel('CONDITIONS D’ACCÈS'),
            const SizedBox(height: 4),
            Text(
              res.data.admissionRequirements,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (res.data.outletsByZone.isNotEmpty) ...[
            const SizedBox(height: 16),
            const _DetailLabel('DÉBOUCHÉS PAR ZONE'),
            const SizedBox(height: 6),
            for (final entry in res.data.outletsByZone.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 72,
                      child: Text(
                        formatZone(entry.key),
                        style: const TextStyle(
                          color: HorizonColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value.toString(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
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
        confidenceLevel: res.data.summary.confidenceLevel,
        sources: res.data.sources,
        bodyChildren: [
          Text(
            res.data.summary.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (res.data.requiredSkills.isNotEmpty) ...[
            const SizedBox(height: 16),
            const _DetailLabel('COMPÉTENCES CLÉS'),
            const SizedBox(height: 4),
            Text(
              res.data.requiredSkills.join(' · '),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (res.data.evolutionProspects.isNotEmpty) ...[
            const SizedBox(height: 16),
            const _DetailLabel('PERSPECTIVES D’ÉVOLUTION'),
            const SizedBox(height: 4),
            Text(
              res.data.evolutionProspects,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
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
        subtitle:
            '${formatCity(res.data.summary.city)}, ${res.data.summary.country}',
        fromCache: res.fromCache,
        verifiedAt: res.data.summary.verifiedAt,
        confidenceLevel: res.data.summary.confidenceLevel,
        sources: res.data.sources,
        bodyChildren: [
          Text(
            res.data.summary.isPartner
                ? 'Établissement partenaire · Annuaire neutre'
                : 'Établissement non partenaire · Annuaire neutre',
            style: const TextStyle(
              color: HorizonColors.primary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            res.data.description.isEmpty
                ? 'Établissement répertorié dans l’annuaire neutre TchadElan.'
                : res.data.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (res.data.admissionDeadlines.isNotEmpty) ...[
            const SizedBox(height: 16),
            const _DetailLabel('CALENDRIER D’ADMISSION'),
            const SizedBox(height: 4),
            Text(
              res.data.admissionDeadlines,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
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
    required String confidenceLevel,
    required List<String> sources,
    required List<Widget> bodyChildren,
    required String ctaLabel,
    required VoidCallback onCta,
  }) {
    final formattedDate = formatFrenchDate(verifiedAt);
    final reliabilityLabel = formatConfidenceLevel(confidenceLevel);
    final metaLine = fromCache
        ? 'Hors-ligne · $reliabilityLabel'
        : (formattedDate.isNotEmpty
            ? 'Vérifiée le $formattedDate · $reliabilityLabel'
            : reliabilityLabel);
    final sourceItems = sources.isNotEmpty
        ? sources
        : const <String>['Référentiel TchadElan vérifié'];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: HorizonColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.68,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (_, controller) => ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              HorizonSheetHeader(
                title: title,
                subtitle: subtitle.isNotEmpty ? subtitle : null,
              ),
              const SizedBox(height: 6),
              Text(
                metaLine,
                style: const TextStyle(
                  color: HorizonColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),
              ...bodyChildren,
              const SizedBox(height: 16),
              const _DetailLabel('SOURCES & FIABILITÉ'),
              const SizedBox(height: 4),
              for (final src in sourceItems)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    '• $src',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              const SizedBox(height: 22),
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

  String _programSubtitle(ProgramSummary program) {
    final meta = <String>[
      if (program.compatibleSeries.isNotEmpty)
        'Séries ${program.compatibleSeries.join("/")}',
      if (program.costMinFcfa != null)
        'Dès ${formatFcfa(program.costMinFcfa!)}',
      formatConfidenceLevel(program.confidenceLevel),
    ].join(' · ');
    if (meta.isEmpty) return program.summary;
    return '${program.summary}\n$meta';
  }

  @override
  Widget build(BuildContext context) {
    final count = switch (_tab) {
      _ExploreTab.programs => _programs.length,
      _ExploreTab.careers => _careers.length,
      _ExploreTab.schools => _schools.length,
    };

    return Scaffold(
      backgroundColor: HorizonColors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      'Débouchés & Fiches',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  if (!_loading && count > 0)
                    Text(
                      '$count',
                      style: const TextStyle(
                        color: HorizonColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: HorizonSegmentedControl<_ExploreTab>(
                selectedValue: _tab,
                onChanged: (next) {
                  setState(() => _tab = next);
                  _loadCurrentTab();
                },
                segments: const [
                  HorizonSegment(
                    itemKey: Key('explore_tab_programs'),
                    value: _ExploreTab.programs,
                    label: 'Filières',
                  ),
                  HorizonSegment(
                    itemKey: Key('explore_tab_careers'),
                    value: _ExploreTab.careers,
                    label: 'Métiers',
                  ),
                  HorizonSegment(
                    itemKey: Key('explore_tab_schools'),
                    value: _ExploreTab.schools,
                    label: 'Écoles',
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                key: const Key('explore_search_field'),
                controller: _searchCtrl,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _loadCurrentTab(),
                decoration: InputDecoration(
                  hintText: 'Rechercher...',
                  fillColor: HorizonColors.surfaceLow,
                  prefixIcon: const Icon(
                    CupertinoIcons.search,
                    size: 18,
                    color: HorizonColors.textMuted,
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Chercher',
                    onPressed: _loadCurrentTab,
                    icon: const Icon(
                      CupertinoIcons.arrow_right_circle_fill,
                      size: 20,
                      color: HorizonColors.primary,
                    ),
                  ),
                ),
              ),
            ),

            if (_tab != _ExploreTab.careers) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _zones.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final (code, label) = _zones[idx];
                    final active = _zone == code;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _zone = code);
                        _loadCurrentTab();
                      },
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: active ? HorizonColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            color: active ? Colors.white : HorizonColors.textSecondary,
                            fontSize: 13,
                            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],

            if (_fromCache)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Text(
                  'Mode hors-ligne · Fiches en cache local (EF-18)',
                  style: TextStyle(
                    color: HorizonColors.warningFg,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            const SizedBox(height: 10),
            Expanded(child: _buildBody(context)),
          ],
        ),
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
              height: 82,
              decoration: BoxDecoration(
                color: HorizonColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 10),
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
                const Icon(CupertinoIcons.wifi_slash, size: 36, color: HorizonColors.errorFg),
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Aucune fiche ne correspond à ce filtre.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600),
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
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (_tab == _ExploreTab.programs)
            HorizonGroupedSection(
              children: [
                for (var i = 0; i < _programs.length; i++)
                  HorizonGroupedRow(
                    title: _programs[i].title,
                    subtitle: _programSubtitle(_programs[i]),
                    showChevron: true,
                    showDivider: i < _programs.length - 1,
                    onTap: () => _openProgramDetail(_programs[i]),
                  ),
              ],
            ),
          if (_tab == _ExploreTab.careers)
            HorizonGroupedSection(
              children: [
                for (var i = 0; i < _careers.length; i++)
                  HorizonGroupedRow(
                    title: _careers[i].title,
                    subtitle:
                        '${_careers[i].description}\n${formatConfidenceLevel(_careers[i].confidenceLevel)}',
                    showChevron: true,
                    showDivider: i < _careers.length - 1,
                    onTap: () => _openCareerDetail(_careers[i]),
                  ),
              ],
            ),
          if (_tab == _ExploreTab.schools) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(
                'Annuaire neutre · Sans classement sponsorisé',
                style: TextStyle(
                  color: HorizonColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            HorizonGroupedSection(
              children: [
                for (var i = 0; i < _schools.length; i++)
                  HorizonGroupedRow(
                    title: _schools[i].name,
                    subtitle:
                        '${formatCity(_schools[i].city)}, ${_schools[i].country} · ${_schools[i].isPartner ? "Partenaire" : "Non partenaire"}',
                    showChevron: true,
                    showDivider: i < _schools.length - 1,
                    onTap: () => _openSchoolDetail(_schools[i]),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailLabel extends StatelessWidget {
  const _DetailLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: HorizonColors.textSecondary,
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    );
  }
}
