import 'package:flutter/material.dart';

import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_status_badge.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Débouchés & Fiches')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: HorizonStatusBadge(
              label: 'Cache hors-ligne EF-18 prêt',
              kind: HorizonStatusKind.validated,
            ),
          ),
          const SizedBox(height: 16),
          HorizonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filières, métiers et établissements',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Annuaire neutre couvrant Tchad, Afrique et Europe. '
                  'Les fiches consultées restent disponibles hors ligne.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
