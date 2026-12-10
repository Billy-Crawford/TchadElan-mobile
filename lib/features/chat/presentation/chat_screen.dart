import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_grouped_list.dart';
import '../../../core/widgets/horizon_sheet_header.dart';
import '../../../core/widgets/horizon_simple_markdown.dart';
import '../data/chat_repository.dart';
import '../domain/chat_models.dart';

const _quickPrompts = <String>[
  'Filières après un Bac D au Tchad ?',
  'Comment obtenir une bourse ?',
  'Débouchés en Informatique ?',
  'Dossier Campus France ?',
];

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  String? _conversationId;
  List<ChatMessageModel> _messages = <ChatMessageModel>[];
  int? _remainingQuota;

  bool _loading = true;
  bool _sending = false;
  String? _loadError;
  String? _sendError;

  @override
  void initState() {
    super.initState();
    _bootstrapConversation();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _bootstrapConversation({bool forceNew = false}) async {
    setState(() {
      _loading = true;
      _loadError = null;
      _sendError = null;
    });

    try {
      final repo = ref.read(chatRepositoryProvider);
      ChatConversationModel conv;
      if (forceNew) {
        conv = await repo.createConversation();
      } else {
        final existing = await repo.listConversations();
        conv = existing.isNotEmpty ? existing.first : await repo.createConversation();
      }

      final history = forceNew
          ? <ChatMessageModel>[]
          : await repo.fetchMessages(conv.id);

      if (!mounted) return;
      setState(() {
        _conversationId = conv.id;
        _messages = history;
        _loading = false;
      });
      _scrollToBottom();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = e.message;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _sendQuestion([String? preset]) async {
    final raw = (preset ?? _inputCtrl.text).trim();
    if (raw.length < 2 || _sending || _conversationId == null) {
      if (raw.length < 2 && !_sending) {
        setState(() {
          _sendError = 'Écris une question d’au moins 2 caractères.';
        });
      }
      return;
    }

    HapticFeedback.lightImpact();
    if (preset == null) {
      _inputCtrl.clear();
    }

    final userMsg = ChatMessageModel(
      id: 'local-u-${DateTime.now().microsecondsSinceEpoch}',
      role: 'user',
      content: raw,
    );
    final assistantId = 'local-a-${DateTime.now().microsecondsSinceEpoch}';
    final placeholder = ChatMessageModel(
      id: assistantId,
      role: 'assistant',
      content: '',
      isStreaming: true,
    );

    setState(() {
      _sending = true;
      _sendError = null;
      _messages = [..._messages, userMsg, placeholder];
    });
    _scrollToBottom();

    try {
      final repo = ref.read(chatRepositoryProvider);
      await for (final event in repo.askStream(
        conversationId: _conversationId!,
        question: raw,
      )) {
        if (!mounted) return;
        _applyStreamEvent(assistantId, event);
      }
    } on ApiException catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() {
        _sendError = e.message;
        _messages = _messages.where((m) => m.id != assistantId).toList();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sendError = 'Connexion interrompue pendant la réponse IA.';
        _messages = _messages
            .map((m) => m.id == assistantId ? m.copyWith(isStreaming: false) : m)
            .toList();
      });
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
          _messages = _messages
              .map((m) => m.id == assistantId ? m.copyWith(isStreaming: false) : m)
              .toList();
        });
        _scrollToBottom();
      }
    }
  }

  void _applyStreamEvent(String assistantId, ChatStreamEvent event) {
    switch (event.type) {
      case ChatStreamEventType.delta:
        final delta = event.data['text']?.toString() ?? '';
        if (delta.isEmpty) return;
        setState(() {
          _messages = _messages.map((m) {
            if (m.id != assistantId) return m;
            return m.copyWith(content: '${m.content}$delta');
          }).toList();
        });
        _scrollToBottom();
      case ChatStreamEventType.citations:
        final rawList = event.data['citations'];
        final list = rawList is List
            ? rawList
                .whereType<Map<String, dynamic>>()
                .map(ChatCitation.fromJson)
                .toList(growable: false)
            : const <ChatCitation>[];
        setState(() {
          _messages = _messages.map((m) {
            if (m.id != assistantId) return m;
            return m.copyWith(citations: list);
          }).toList();
        });
      case ChatStreamEventType.done:
        final quota = event.data['remaining_daily_quota'];
        setState(() {
          if (quota is num) {
            _remainingQuota = quota.toInt();
          }
          _messages = _messages.map((m) {
            if (m.id != assistantId) return m;
            return m.copyWith(
              id: event.data['message_id']?.toString() ?? m.id,
              isRefusal: event.data['is_refusal'] == true,
              flaggedDistress: event.data['flagged_distress'] == true,
              isStreaming: false,
            );
          }).toList();
        });
      case ChatStreamEventType.error:
        final detail =
            event.data['detail']?.toString() ?? 'Service IA momentanément indisponible.';
        HapticFeedback.heavyImpact();
        setState(() {
          _sendError = detail;
          _messages = _messages.where((m) => m.id != assistantId).toList();
        });
    }
  }

  void _openCitationsSheet(List<ChatCitation> citations) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: HorizonColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HorizonSheetHeader(
                title: 'Sources certifiées RAG',
                subtitle: 'Chaque réponse factuelle s’appuie uniquement sur nos fiches vérifiées.',
              ),
              const SizedBox(height: 14),
              for (final cit in citations) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: HorizonColors.surfaceLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              cit.title,
                              style: const TextStyle(
                                color: HorizonColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: HorizonColors.surface,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              cit.zone.toUpperCase(),
                              style: const TextStyle(
                                color: HorizonColors.primary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${cit.sourceLabel} • Vérifiée le ${cit.verifiedAt}',
                        style: const TextStyle(
                          color: HorizonColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HorizonColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // Slim Apple Chat Top Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              decoration: const BoxDecoration(
                color: HorizonColors.surface,
                border: Border(
                  bottom: BorderSide(color: HorizonColors.cardBorder, width: 0.8),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: HorizonColors.surfaceLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.asset(
                      'assets/images/icon_tchadelan.png',
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Conseiller IA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: HorizonColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 3.5,
                              backgroundColor: HorizonColors.emeraldBright,
                            ),
                            SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                'Sources vérifiées • 0 PII',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: HorizonColors.emeraldDeep,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_remainingQuota != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: HorizonColors.primaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$_remainingQuota/20',
                        style: const TextStyle(
                          color: HorizonColors.primary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 4),
                  IconButton(
                    key: const Key('chat_new_conversation_button'),
                    tooltip: 'Nouvelle discussion',
                    onPressed: _sending ? null : () => _bootstrapConversation(forceNew: true),
                    icon: const Icon(Icons.edit_square, color: HorizonColors.primary),
                  ),
                ],
              ),
            ),

            // Feed / Loading / Error / Empty
            Expanded(
              child: _loading
                  ? const _ChatSkeleton()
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
                                    onPressed: _bootstrapConversation,
                                    child: const Text('Réessayer'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : ListView(
                          controller: _scrollCtrl,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          children: [
                            if (_messages.isEmpty)
                              _AiWelcomeView(
                                sending: _sending,
                                onSelectPrompt: _sendQuestion,
                              ),
                            for (final msg in _messages) ...[
                              _MessageBubble(
                                message: msg,
                                onOpenCitations: msg.citations.isNotEmpty
                                    ? () => _openCitationsSheet(msg.citations)
                                    : null,
                              ),
                              const SizedBox(height: 12),
                            ],
                          ],
                        ),
            ),

            if (_sendError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: HorizonColors.errorBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _sendError!,
                    style: const TextStyle(
                      color: HorizonColors.errorFg,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

            // Quick chips row when already chatting
            if (!_loading && _loadError == null && _messages.isNotEmpty)
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _quickPrompts.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final prompt = _quickPrompts[idx];
                    return ActionChip(
                      backgroundColor: HorizonColors.surface,
                      side: const BorderSide(color: HorizonColors.cardBorder),
                      label: Text(
                        prompt,
                        style: const TextStyle(
                          color: HorizonColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: _sending ? null : () => _sendQuestion(prompt),
                    );
                  },
                ),
              ),

            // Sculpted Composer Pill
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: const BoxDecoration(
                color: HorizonColors.surface,
                border: Border(top: BorderSide(color: HorizonColors.cardBorder, width: 0.8)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('chat_input_field'),
                      controller: _inputCtrl,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendQuestion(),
                      decoration: InputDecoration(
                        hintText: 'Pose ta question d’orientation...',
                        filled: true,
                        fillColor: HorizonColors.surfaceLow,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                            color: HorizonColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: ElevatedButton(
                      key: const Key('chat_send_button'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: HorizonColors.primary,
                        foregroundColor: Colors.white,
                        shape: const CircleBorder(),
                      ),
                      onPressed: _sending || _loadError != null
                          ? null
                          : () => _sendQuestion(),
                      child: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.arrow_upward_rounded, size: 22),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiWelcomeView extends StatelessWidget {
  const _AiWelcomeView({
    required this.sending,
    required this.onSelectPrompt,
  });

  final bool sending;
  final ValueChanged<String> onSelectPrompt;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        Center(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: ShapeDecoration(
              color: HorizonColors.surface,
              shape: ContinuousRectangleBorder(
                borderRadius: BorderRadius.circular(32),
                side: const BorderSide(color: HorizonColors.cardBorder),
              ),
            ),
            child: Image.asset(
              'assets/images/icon_tchadelan.png',
              width: 44,
              height: 44,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Salam ! Comment puis-je t’aider ?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: HorizonColors.textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Je réponds uniquement à partir de nos fiches vérifiées pour le Tchad, '
          'l’Afrique et l’Europe — sans jamais inventer.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: HorizonColors.textSecondary,
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 18),
        HorizonGroupedSection(
          title: 'Questions fréquentes',
          children: [
            for (var i = 0; i < _quickPrompts.length; i++)
              HorizonGroupedRow(
                leadingIcon: Icons.chat_bubble_outline_rounded,
                iconBg: HorizonColors.primaryFixed,
                iconColor: HorizonColors.primary,
                title: _quickPrompts[i],
                showChevron: true,
                showDivider: i < _quickPrompts.length - 1,
                onTap: sending ? null : () => onSelectPrompt(_quickPrompts[i]),
              ),
          ],
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    this.onOpenCitations,
  });

  final ChatMessageModel message;
  final VoidCallback? onOpenCitations;

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: const BoxDecoration(
            color: HorizonColors.primary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(6),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(18),
            ),
          ),
          child: Text(
            message.content,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              height: 1.45,
            ),
          ),
        ),
      );
    }

    final bubble = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HorizonColors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(18),
        ),
        border: Border.all(color: HorizonColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080B1F44),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.flaggedDistress) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: HorizonColors.warningBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Soutien prioritaire • Parle à un adulte de confiance',
                style: TextStyle(
                  color: HorizonColors.warningFg,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          if (message.isRefusal) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: HorizonColors.surfaceLow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Hors base vérifiée • Transmis à l’équipe EF-23',
                style: TextStyle(
                  color: HorizonColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          if (message.content.isEmpty && message.isStreaming)
            const Text(
              'Recherche dans les fiches vérifiées...',
              style: TextStyle(
                color: HorizonColors.textMuted,
                fontSize: 14,
                height: 1.48,
              ),
            )
          else
            HorizonSimpleMarkdown(
              data: message.content,
              textColor: HorizonColors.textPrimary,
              fontSize: 14.5,
            ),
          if (onOpenCitations != null) ...[
            const SizedBox(height: 12),
            InkWell(
              key: Key('chat_citations_button_${message.id}'),
              borderRadius: BorderRadius.circular(12),
              onTap: onOpenCitations,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: HorizonColors.primaryFixed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      size: 18,
                      color: HorizonColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sources certifiées RAG (${message.citations.length})',
                            style: const TextStyle(
                              color: HorizonColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            message.citations.map((c) => c.title).join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: HorizonColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: HorizonColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: HorizonColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: HorizonColors.cardBorder),
          ),
          child: Image.asset(
            'assets/images/icon_tchadelan.png',
            width: 24,
            height: 24,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: message.isStreaming ? RepaintBoundary(child: bubble) : bubble,
        ),
      ],
    );
  }
}

class _ChatSkeleton extends StatelessWidget {
  const _ChatSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          height: 88,
          decoration: BoxDecoration(
            color: HorizonColors.surfaceLow,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            width: 210,
            height: 48,
            decoration: BoxDecoration(
              color: HorizonColors.surfaceHigh,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ],
    );
  }
}
