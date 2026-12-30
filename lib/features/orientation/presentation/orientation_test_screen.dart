import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../data/orientation_repository.dart';
import '../domain/orientation_models.dart';

const _likertChoices = <(int, String, String)>[
  (1, 'Pas du tout', 'Ne me ressemble pas'),
  (2, 'Plutôt non', 'Rarement envie'),
  (3, 'Moyen', 'Indifférent'),
  (4, 'Beaucoup', 'M’intéresse vraiment'),
  (5, 'Tout à fait', 'C’est totalement moi'),
];

class OrientationTestScreen extends ConsumerStatefulWidget {
  const OrientationTestScreen({super.key});

  @override
  ConsumerState<OrientationTestScreen> createState() =>
      _OrientationTestScreenState();
}

class _OrientationTestScreenState extends ConsumerState<OrientationTestScreen> {
  List<OrientationQuestion> _questions = const [];
  final Map<String, int> _answers = <String, int>{};

  int _index = 0;
  bool _loading = true;
  bool _submitting = false;
  String? _loadError;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final list = await ref.read(orientationRepositoryProvider).fetchQuestions();
      if (!mounted) return;
      setState(() {
        _questions = list;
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

  Future<void> _submitTest() async {
    if (_submitting || _answers.length < _questions.length) return;
    setState(() {
      _submitting = true;
      _submitError = null;
    });

    try {
      final result =
          await ref.read(orientationRepositoryProvider).submitSession(_answers);
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      context.go('/orientation/result', extra: result);
    } on ApiException catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() => _submitError = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(title: const Text('Test d’orientation')),
      body: SafeArea(
        child: _loading
            ? const _TestSkeleton()
            : _loadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: HorizonCard(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.wifi_off_rounded, size: 36, color: p.errorFg),
                            const SizedBox(height: 12),
                            Text(_loadError!, textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadQuestions,
                              child: const Text('Réessayer'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : _questions.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: HorizonCard(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Aucune question active pour le moment.',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton(
                                  onPressed: _loadQuestions,
                                  child: const Text('Actualiser'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : _buildQuestionFlow(context),
      ),
    );
  }

  Widget _buildQuestionFlow(BuildContext context) {
    final p = context.palette;
    final question = _questions[_index];
    final currentAnswer = _answers[question.id];
    final isLast = _index == _questions.length - 1;
    final progress = (_index + 1) / _questions.length;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Question ${_index + 1} / ${_questions.length}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(progress * 100).round()} %',
                    style: atelierSerif(
                      color: p.cobalt,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  height: 5,
                  color: p.line,
                  alignment: Alignment.centerLeft,
                  child: AnimatedFractionallySizedBox(
                    duration: disableAnim
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    curve: Curves.fastOutSlowIn,
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.cobalt,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_submitError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.errorBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.errorBorder),
                    ),
                    child: Text(
                      _submitError!,
                      style: TextStyle(
                        color: p.errorFg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                AnimatedSwitcher(
                  duration:
                      disableAnim ? Duration.zero : const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutCubic,
                  child: HorizonCard(
                    key: ValueKey(question.id),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HorizonIndexTag(
                          index: (_index + 1).toString().padLeft(2, '0'),
                          label: 'AFFIRMATION',
                          accentDot: true,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          question.text,
                          style: atelierSerif(
                            color: p.ink,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            height: 1.28,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < _likertChoices.length; i++) ...[
                  _LikertOptionCard(
                    key: Key('likert_${question.id}_${_likertChoices[i].$1}'),
                    score: _likertChoices[i].$1,
                    title: _likertChoices[i].$2,
                    subtitle: _likertChoices[i].$3,
                    selected: currentAnswer == _likertChoices[i].$1,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _answers[question.id] = _likertChoices[i].$1);
                    },
                  ),
                  if (i < _likertChoices.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          decoration: BoxDecoration(
            color: p.bg,
            border: Border(top: BorderSide(color: p.line, width: 1)),
          ),
          child: Row(
            children: [
              if (_index > 0) ...[
                Expanded(
                  child: OutlinedButton(
                    key: const Key('test_prev_button'),
                    onPressed: _submitting ? null : () => setState(() => _index--),
                    child: const Text('Précédent'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 2,
                child: HorizonPressable(
                  haptic: isLast ? HorizonHapticKind.medium : HorizonHapticKind.light,
                  onTap: currentAnswer == null || _submitting
                      ? null
                      : () {
                          if (!isLast) {
                            setState(() => _index++);
                          } else {
                            _submitTest();
                          }
                        },
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      key: Key(isLast ? 'test_submit_button' : 'test_next_button'),
                      onPressed: currentAnswer == null || _submitting
                          ? null
                          : () {
                              if (!isLast) {
                                setState(() => _index++);
                              } else {
                                _submitTest();
                              }
                            },
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isLast ? 'Voir mes résultats' : 'Suivant',
                              textAlign: TextAlign.center,
                            ),
                    ),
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

class _LikertOptionCard extends StatelessWidget {
  const _LikertOptionCard({
    super.key,
    required this.score,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final int score;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Material(
      color: selected ? p.ink : p.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? p.ink : p.line,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  '0$score',
                  style: TextStyle(
                    color: selected ? p.ochre : p.muted,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: selected ? p.bg : p.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: selected ? p.bg.withValues(alpha: 0.72) : p.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(CupertinoIcons.checkmark_alt, size: 18, color: p.bg),
            ],
          ),
        ),
      ),
    );
  }
}

class _TestSkeleton extends StatelessWidget {
  const _TestSkeleton();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 16,
            decoration: BoxDecoration(
              color: p.surfaceSubtle,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < 4; i++) ...[
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.line),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
