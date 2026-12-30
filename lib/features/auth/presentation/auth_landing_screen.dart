import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';

/// Écran d'accueil Direction C — Atelier (clair ivoire / sombre ardoise, titres serif).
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
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 40).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/logo_tchadelan.png',
                              height: 42,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: HorizonIndexTag(
                                  index: 'V1',
                                  label: 'ORIENTATION',
                                  accentDot: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Ton orientation\naprès le Bac.',
                          style: atelierSerif(
                            color: p.ink,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            height: 1.16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'TchadElan — 100 % gratuit, neutre et vérifié pour le Tchad, '
                          'l’Afrique et l’Europe.',
                          style: TextStyle(
                            color: p.muted,
                            fontSize: 14.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Divider(height: 1, thickness: 1, color: p.line),
                        _IndexedFeatureRow(
                          accentColor: p.sage,
                          title: 'Test RIASEC adapté au Tchad',
                          subtitle: '18 questions et un classement neutre sans pub.',
                        ),
                        Divider(height: 1, thickness: 1, color: p.line),
                        _IndexedFeatureRow(
                          accentColor: p.cobalt,
                          title: 'Conseiller IA strictement sourcé',
                          subtitle: 'Réponses vérifiées et échanges anonymes.',
                        ),
                        Divider(height: 1, thickness: 1, color: p.line),
                        _IndexedFeatureRow(
                          accentColor: p.ochre,
                          title: 'Fiches et guides hors ligne',
                          subtitle: 'Filières, coûts FCFA et dossiers accessibles partout.',
                        ),
                        Divider(height: 1, thickness: 1, color: p.line),
                      ],
                    ),
                    const SizedBox(height: 24),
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

class _IndexedFeatureRow extends StatelessWidget {
  const _IndexedFeatureRow({
    required this.accentColor,
    required this.title,
    required this.subtitle,
  });

  final Color accentColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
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
                  style: TextStyle(color: p.muted, fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
