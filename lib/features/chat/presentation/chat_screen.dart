import 'package:flutter/material.dart';

import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_status_badge.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conseiller IA')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: HorizonStatusBadge(
              label: 'RAG strict • Zéro PII',
              kind: HorizonStatusKind.eligible,
            ),
          ),
          const SizedBox(height: 16),
          HorizonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pose tes questions sur les filières et métiers',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Chaque réponse cite sa fiche source et sa date de vérification. '
                  'Le streaming temps réel SSE sera branché dans V1-MOB-04.',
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
