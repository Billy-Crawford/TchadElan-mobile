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
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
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
                            const Icon(
                              Icons.wifi_off_rounded,
                              size: 40,
                              color: HorizonColors.errorFg,
                            ),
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
                    : _buildQuestionFlow(context, textTheme),
      ),
    );
  }

  Widget _buildQuestionFlow(BuildContext context, TextTheme textTheme) {
    final question = _questions[_index];
    final currentAnswer = _answers[question.id];
    final isLast = _index == _questions.length - 1;
    final progress = (_index + 1) / _questions.length;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
                      style: const TextStyle(
                        color: HorizonColors.primary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(progress * 100).round()} %',
                    style: const TextStyle(
                      color: HorizonColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 6,
                  color: HorizonColors.surfaceContainer,
                  alignment: Alignment.centerLeft,
                  child: AnimatedFractionallySizedBox(
                    duration: disableAnim
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    curve: Curves.fastOutSlowIn,
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: HorizonColors.amberGlow,
                        borderRadius: BorderRadius.circular(999),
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
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_submitError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: HorizonColors.errorBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _submitError!,
                      style: const TextStyle(
                        color: HorizonColors.errorFg,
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
                  child: Container(
                    key: ValueKey(question.id),
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: ShapeDecoration(
                      color: HorizonColors.surface,
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                        side: const BorderSide(color: HorizonColors.cardBorder),
                      ),
                    ),
                    child: Text(
                      question.text,
                      style: textTheme.headlineSmall?.copyWith(fontSize: 19),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                for (final (score, title, subtitle) in _likertChoices) ...[
                  _LikertOptionTile(
                    key: Key('likert_${question.id}_$score'),
                    score: score,
                    title: title,
                    subtitle: subtitle,
                    selected: currentAnswer == score,
                    onTap: () {
                      setState(() => _answers[question.id] = score);
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(
            color: HorizonColors.surface,
            border: Border(top: BorderSide(color: HorizonColors.neutralBorder)),
          ),
          child: Row(
            children: [
              if (_index > 0) ...[
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 50),
                    child: OutlinedButton(
                      key: const Key('test_prev_button'),
                      onPressed: _submitting ? null : () => setState(() => _index--),
                      child: const Text('Précédent'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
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
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 50),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        key: Key(isLast ? 'test_submit_button' : 'test_next_button'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isLast ? HorizonColors.amber : HorizonColors.primary,
                          foregroundColor:
                              isLast ? HorizonColors.textPrimary : Colors.white,
                        ),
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
                                  color: HorizonColors.textPrimary,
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
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LikertOptionTile extends StatelessWidget {
  const _LikertOptionTile({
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
    return HorizonPressable(
      haptic: HorizonHapticKind.selection,
      onTap: onTap,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? HorizonColors.primaryFixed : HorizonColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? HorizonColors.primary : HorizonColors.cardBorder,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? HorizonColors.primary : HorizonColors.surfaceLow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$score',
                style: TextStyle(
                  color: selected ? HorizonColors.amberGlow : HorizonColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: selected ? HorizonColors.primary : HorizonColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: HorizonColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded, color: HorizonColors.primary),
          ],
        ),
      ),
    );
  }
}

class _TestSkeleton extends StatelessWidget {
  const _TestSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 16,
            decoration: BoxDecoration(
              color: HorizonColors.neutralBorder,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: HorizonColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < 4; i++) ...[
            Container(
              height: 54,
              decoration: BoxDecoration(
                color: HorizonColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
