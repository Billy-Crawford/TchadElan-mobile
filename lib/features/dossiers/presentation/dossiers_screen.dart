import 'package:flutter/material.dart';

import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_status_badge.dart';

class DossiersScreen extends StatelessWidget {
  const DossiersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Dossiers')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: HorizonStatusBadge(
              label: 'Protection des mineurs active',
              kind: HorizonStatusKind.pending,
            ),
          ),
          const SizedBox(height: 16),
          HorizonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Demandes de contact & guides',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Aucune donnée n’est transmise à une école sans ton consentement '
                  'explicite et celui de ton parent/tuteur si tu es mineur.',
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
