import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/utils/horizon_formatters.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_segmented_control.dart';
import '../../../core/widgets/horizon_sheet_header.dart';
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
      final p = context.palette;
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
                    fontWeight: FontWeight.w700,
                    color: p.ink,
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
                        style: TextStyle(
                          color: p.cobalt,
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
          HorizonStatusBadge(
            label: res.data.summary.isPartner
                ? 'Établissement partenaire · Annuaire neutre'
                : 'Établissement non partenaire · Annuaire neutre',
            kind: res.data.summary.isPartner
                ? HorizonStatusKind.eligible
                : HorizonStatusKind.validated,
          ),
          const SizedBox(height: 12),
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
    final p = context.palette;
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
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        final mp = ctx.palette;
        return SafeArea(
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
                const SizedBox(height: 10),
                Text(
                  metaLine,
                  style: TextStyle(
                    color: mp.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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
                      '— $src',
                      style: Theme.of(ctx).textTheme.bodyMedium,
                    ),
                  ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onCta();
                  },
                  child: Text(ctaLabel, textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final count = switch (_tab) {
      _ExploreTab.programs => _programs.length,
      _ExploreTab.careers => _careers.length,
      _ExploreTab.schools => _schools.length,
    };

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      'Débouchés & Fiches',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: atelierSerif(
                        color: p.ink,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (!_loading && count > 0)
                    Text(
                      '$count fiches',
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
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
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                key: const Key('explore_search_field'),
                controller: _searchCtrl,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _loadCurrentTab(),
                decoration: InputDecoration(
                  hintText: 'Rechercher une filière, un métier…',
                  prefixIcon: Icon(
                    CupertinoIcons.search,
                    size: 18,
                    color: p.muted,
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Chercher',
                    onPressed: _loadCurrentTab,
                    icon: Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: p.cobalt,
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
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _zones.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final (code, label) = _zones[idx];
                    final active = _zone == code;
                    return InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _zone = code);
                        _loadCurrentTab();
                      },
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        decoration: BoxDecoration(
                          color: active ? p.ink : p.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: active ? p.ink : p.lineStrong,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            color: active ? p.bg : p.ink,
                            fontSize: 12.5,
                            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],

            if (_fromCache)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                  decoration: BoxDecoration(
                    color: p.warningBg,
                    border: Border(
                      left: BorderSide(color: p.ochre, width: 2),
                    ),
                  ),
                  child: Text(
                    'Mode hors-ligne · Fiches en cache local (EF-18)',
                    style: TextStyle(
                      color: p.warningFg,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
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
    final p = context.palette;

    if (_loading) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (var i = 0; i < 3; i++) ...[
            Container(
              height: 88,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.line),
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
                Icon(CupertinoIcons.wifi_slash, size: 32, color: p.errorFg),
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
      color: p.cobalt,
      onRefresh: _loadCurrentTab,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          if (_tab == _ExploreTab.programs)
            for (final program in _programs) ...[
              _AtelierDirectoryCard(
                dotColor: p.sage,
                topLeftBadge: program.compatibleSeries.isNotEmpty
                    ? 'Séries ${program.compatibleSeries.join("/")}'
                    : program.level,
                topRightBadge: formatConfidenceLevel(program.confidenceLevel),
                title: program.title,
                summary: program.summary,
                footerText: program.costMinFcfa != null
                    ? 'Dès ${formatFcfa(program.costMinFcfa!)}'
                    : 'Filière vérifiée',
                onTap: () => _openProgramDetail(program),
              ),
              const SizedBox(height: 10),
            ],
          if (_tab == _ExploreTab.careers)
            for (final career in _careers) ...[
              _AtelierDirectoryCard(
                dotColor: p.cobalt,
                topLeftBadge: 'Métier',
                topRightBadge: formatConfidenceLevel(career.confidenceLevel),
                title: career.title,
                summary: career.description,
                footerText: formatFrenchDate(career.verifiedAt).isNotEmpty
                    ? 'Vérifiée le ${formatFrenchDate(career.verifiedAt)}'
                    : 'Fiche métier vérifiée',
                onTap: () => _openCareerDetail(career),
              ),
              const SizedBox(height: 10),
            ],
          if (_tab == _ExploreTab.schools) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: BoxDecoration(
                color: p.surfaceSubtle,
                border: Border(left: BorderSide(color: p.cobalt, width: 2)),
              ),
              child: Text(
                'Annuaire neutre · Sans classement sponsorisé',
                style: TextStyle(
                  color: p.muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final school in _schools) ...[
              _AtelierDirectoryCard(
                dotColor: school.isPartner ? p.sage : p.ochre,
                topLeftBadge: '${formatCity(school.city)}, ${school.country}',
                topRightBadge: school.isPartner ? 'Partenaire' : 'Non partenaire',
                highlightRightBadge: school.isPartner,
                title: school.name,
                summary:
                    'Établissement répertorié · ${formatConfidenceLevel(school.confidenceLevel)}',
                footerText: school.isPartner
                    ? 'Partenaire vérifié'
                    : (formatFrenchDate(school.verifiedAt).isNotEmpty
                        ? 'Vérifié le ${formatFrenchDate(school.verifiedAt)}'
                        : 'Fiche établissement vérifiée'),
                onTap: () => _openSchoolDetail(school),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class _AtelierDirectoryCard extends StatelessWidget {
  const _AtelierDirectoryCard({
    required this.dotColor,
    required this.topLeftBadge,
    required this.topRightBadge,
    required this.title,
    required this.summary,
    required this.footerText,
    required this.onTap,
    this.highlightRightBadge = false,
  });

  final Color dotColor;
  final String topLeftBadge;
  final String topRightBadge;
  final String title;
  final String summary;
  final String footerText;
  final bool highlightRightBadge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return HorizonCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              if (topLeftBadge.isNotEmpty)
                Flexible(
                  child: Text(
                    topLeftBadge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              Flexible(
                child: HorizonStatusBadge(
                  label: topRightBadge,
                  kind: highlightRightBadge
                      ? HorizonStatusKind.eligible
                      : HorizonStatusKind.validated,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.north_east_rounded, size: 15, color: p.muted),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: atelierSerif(
              color: p.ink,
              fontSize: 17.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (summary.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.muted,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Divider(height: 1, thickness: 1, color: p.line),
          const SizedBox(height: 8),
          Text(
            footerText,
            style: TextStyle(
              color: p.cobalt,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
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
    final p = context.palette;
    return Text(
      text,
      style: TextStyle(
        color: p.muted,
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
    );
  }
}
