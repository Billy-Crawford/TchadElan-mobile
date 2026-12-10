import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';

/// Écran d'accueil Auth Stitch N'Djamena Horizon 2.0 (100 % gratuit & neutre).
class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 40).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: ShapeDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                HorizonColors.primaryDeep,
                                HorizonColors.primary,
                              ],
                            ),
                            shape: ContinuousRectangleBorder(
                              borderRadius: BorderRadius.circular(36),
                            ),
                            shadows: const [
                              BoxShadow(
                                color: Color(0x2A00236F),
                                blurRadius: 20,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.verified_rounded,
                                          size: 14,
                                          color: HorizonColors.amberGlow,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          '100 % gratuit • Orientation neutre',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: ShapeDecoration(
                                      color: Colors.white,
                                      shape: ContinuousRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: Image.asset(
                                      'assets/images/icon_tchadelan.png',
                                      width: 42,
                                      height: 42,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'TchadElan',
                                style: textTheme.headlineSmall?.copyWith(
                                  fontSize: 30,
                                  color: Colors.white,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Choisis ta filière après le Bac avec des données '
                                'vérifiées pour le Tchad, l’Afrique et l’Europe.',
                                style: TextStyle(
                                  color: Color(0xFFDCE9FF),
                                  fontSize: 14.5,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const HorizonCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ton compagnon d’orientation',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: HorizonColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 12),
                              _FeatureLine(
                                icon: Icons.quiz_rounded,
                                iconBg: HorizonColors.surfaceLow,
                                iconColor: HorizonColors.primary,
                                text: 'Test RIASEC 18 questions adapté au Tchad',
                              ),
                              SizedBox(height: 10),
                              _FeatureLine(
                                icon: Icons.auto_awesome_rounded,
                                iconBg: HorizonColors.warningBg,
                                iconColor: HorizonColors.warningFg,
                                text: 'Conseiller IA strict avec sources citées',
                              ),
                              SizedBox(height: 10),
                              _FeatureLine(
                                icon: Icons.offline_pin_rounded,
                                iconBg: HorizonColors.successBg,
                                iconColor: HorizonColors.successFg,
                                text: 'Fiches filières et écoles consultables hors ligne',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HorizonPressable(
                          haptic: HorizonHapticKind.light,
                          onTap: () => context.push('/auth/login'),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 52),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => context.push('/auth/login'),
                                child: const Text('Se connecter'),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        HorizonPressable(
                          haptic: HorizonHapticKind.selection,
                          onTap: () => context.push('/auth/register'),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 52),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: HorizonColors.amberGlow,
                                  foregroundColor: HorizonColors.textPrimary,
                                ),
                                onPressed: () => context.push('/auth/register'),
                                child: const Text('Créer mon compte élève'),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton(
                            onPressed: () => context.push('/auth/verify-email'),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              foregroundColor: HorizonColors.primary,
                            ),
                            child: const Text('J’ai déjà un code d’activation'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: HorizonColors.textSecondary,
              fontSize: 13.5,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
