import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_pressable.dart';

/// Écran d'accueil épuré : typographie sobre, zéro forme géométrique, zéro carte décorative.
class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 52).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset(
                          'assets/images/logo_tchadelan.png',
                          height: 44,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 36),
                        Text(
                          'Ton orientation après le Bac.',
                          style: atelierSerif(
                            color: p.ink,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            height: 1.18,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'TchadElan — 100 % gratuit, neutre et vérifié pour le Tchad, '
                          'l’Afrique et l’Europe.',
                          style: TextStyle(
                            color: p.muted,
                            fontSize: 15,
                            height: 1.48,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Divider(height: 1, thickness: 1, color: p.line),
                        const _PlainFeatureLine(
                          title: 'Test RIASEC adapté au Tchad',
                          subtitle: '18 questions et un classement neutre sans publicité.',
                        ),
                        Divider(height: 1, thickness: 1, color: p.line),
                        const _PlainFeatureLine(
                          title: 'Conseiller IA sourcé',
                          subtitle: 'Réponses vérifiées et échanges anonymes.',
                        ),
                        Divider(height: 1, thickness: 1, color: p.line),
                        const _PlainFeatureLine(
                          title: 'Fiches et guides hors ligne',
                          subtitle: 'Filières, coûts FCFA et dossiers accessibles partout.',
                        ),
                        Divider(height: 1, thickness: 1, color: p.line),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HorizonPressable(
                          haptic: HorizonHapticKind.light,
                          onTap: () => context.push('/auth/register'),
                          child: ElevatedButton(
                            onPressed: () => context.push('/auth/register'),
                            child: const Text('Créer mon compte élève'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: () => context.push('/auth/login'),
                          child: const Text('J’ai déjà un compte'),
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

class _PlainFeatureLine extends StatelessWidget {
  const _PlainFeatureLine({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: atelierSerif(
              color: p.ink,
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(color: p.muted, fontSize: 13.5, height: 1.4),
          ),
        ],
      ),
    );
  }
}
