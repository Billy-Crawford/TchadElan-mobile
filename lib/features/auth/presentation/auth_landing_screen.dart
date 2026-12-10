import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_pressable.dart';

/// Écran d'accueil Apple minimaliste (fond blanc pur, zéro carte décorative, zéro badge criard).
class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: HorizonColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 44).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 12),
                        Center(
                          child: Image.asset(
                            'assets/images/logo_tchadelan.png',
                            height: 82,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Ton orientation après le Bac',
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall?.copyWith(fontSize: 27),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'TchadElan — 100 % gratuit, neutre et vérifié pour le Tchad, '
                          'l’Afrique et l’Europe.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: HorizonColors.textSecondary,
                            fontSize: 14.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 32),
                        const _MinimalFeatureItem(
                          icon: CupertinoIcons.compass,
                          title: 'Test RIASEC adapté au Tchad',
                          subtitle: '18 questions et un classement neutre sans pub.',
                        ),
                        const SizedBox(height: 20),
                        const _MinimalFeatureItem(
                          icon: CupertinoIcons.chat_bubble_2,
                          title: 'Conseiller IA strictement sourcé',
                          subtitle: 'Réponses vérifiées, zéro donnée personnelle envoyée.',
                        ),
                        const SizedBox(height: 20),
                        const _MinimalFeatureItem(
                          icon: CupertinoIcons.doc_text,
                          title: 'Fiches et guides hors ligne',
                          subtitle: 'Filières, coûts FCFA et dossiers accessibles partout.',
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HorizonPressable(
                          haptic: HorizonHapticKind.light,
                          onTap: () => context.push('/auth/register'),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 52),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => context.push('/auth/register'),
                                child: const Text('Créer mon compte élève'),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: HorizonColors.primary,
                                textStyle: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () => context.push('/auth/login'),
                              child: const Text('J’ai déjà un compte'),
                            ),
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

class _MinimalFeatureItem extends StatelessWidget {
  const _MinimalFeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 22, color: HorizonColors.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: HorizonColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: HorizonColors.textSecondary,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
