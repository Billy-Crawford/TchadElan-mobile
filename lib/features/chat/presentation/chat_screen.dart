import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/utils/horizon_formatters.dart';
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
  String? _lastFailedQuestion;
  String? _lastFailedUserMsgId;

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
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _sendQuestion([String? preset]) => _submitQuestion(preset);

  Future<void> _submitQuestion(String? preset, {bool isRetry = false}) async {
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

    final prevFailedId = isRetry ? _lastFailedUserMsgId : null;
    setState(() {
      _sending = true;
      _sendError = null;
      _lastFailedQuestion = null;
      _lastFailedUserMsgId = null;
      final base = prevFailedId == null
          ? _messages
          : _messages.where((m) => m.id != prevFailedId);
      _messages = [...base, userMsg, placeholder];
    });
    _scrollToBottom();

    final repo = ref.read(chatRepositoryProvider);
    var receivedContent = false;
    var streamExplicitError = false;
    String? streamErrorDetail;

    try {
      await for (final event in repo.askStream(
        conversationId: _conversationId!,
        question: raw,
      )) {
        if (!mounted) return;
        if (event.type == ChatStreamEventType.delta) {
          final delta = event.data['text']?.toString() ?? '';
          if (delta.isNotEmpty) receivedContent = true;
        } else if (event.type == ChatStreamEventType.error) {
          streamExplicitError = true;
          streamErrorDetail = event.data['detail']?.toString();
        }
        _applyStreamEvent(assistantId, event);
      }

      if (!mounted) return;
      if (!receivedContent && !streamExplicitError) {
        final syncRes = await repo.askSync(
          conversationId: _conversationId!,
          question: raw,
        );
        if (!mounted) return;
        setState(() {
          _remainingQuota = syncRes.remainingQuota;
          _lastFailedUserMsgId = null;
          _messages = _messages
              .map((m) => m.id == assistantId ? syncRes.message : m)
              .toList();
        });
      } else if (streamExplicitError) {
        setState(() {
          _sendError = streamErrorDetail ?? 'Service IA momentanément indisponible.';
          _lastFailedQuestion = raw;
          _lastFailedUserMsgId = userMsg.id;
        });
      }
    } on ApiException catch (e) {
      if (e.statusCode == 429 || e.statusCode == 400) {
        HapticFeedback.heavyImpact();
        if (!mounted) return;
        setState(() {
          _sendError = e.message;
          _lastFailedQuestion = e.statusCode == 429 ? null : raw;
          _lastFailedUserMsgId = e.statusCode == 429 ? null : userMsg.id;
          _messages = _messages.where((m) => m.id != assistantId).toList();
        });
      } else {
        await _fallbackSyncAfterStreamError(
          repo: repo,
          userMsgId: userMsg.id,
          assistantId: assistantId,
          rawQuestion: raw,
          fallbackMessage: e.message,
        );
      }
    } catch (_) {
      await _fallbackSyncAfterStreamError(
        repo: repo,
        userMsgId: userMsg.id,
        assistantId: assistantId,
        rawQuestion: raw,
        fallbackMessage: 'Connexion interrompue pendant la réponse IA.',
      );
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

  Future<void> _fallbackSyncAfterStreamError({
    required ChatRepository repo,
    required String userMsgId,
    required String assistantId,
    required String rawQuestion,
    required String fallbackMessage,
  }) async {
    try {
      final syncRes = await repo.askSync(
        conversationId: _conversationId!,
        question: rawQuestion,
      );
      if (!mounted) return;
      setState(() {
        _remainingQuota = syncRes.remainingQuota;
        _sendError = null;
        _lastFailedQuestion = null;
        _lastFailedUserMsgId = null;
        _messages = _messages
            .map((m) => m.id == assistantId ? syncRes.message : m)
            .toList();
      });
    } on ApiException catch (syncErr) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() {
        _sendError = syncErr.message;
        _lastFailedQuestion = rawQuestion;
        _lastFailedUserMsgId = userMsgId;
        _messages = _messages.where((m) => m.id != assistantId).toList();
      });
    } catch (_) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() {
        _sendError = fallbackMessage;
        _lastFailedQuestion = rawQuestion;
        _lastFailedUserMsgId = userMsgId;
        _messages = _messages.where((m) => m.id != assistantId).toList();
      });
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
        final replaceContent = event.data['replace_content']?.toString();
        setState(() {
          if (quota is num) {
            _remainingQuota = quota.toInt();
          }
          _messages = _messages.map((m) {
            if (m.id != assistantId) return m;
            return m.copyWith(
              id: event.data['message_id']?.toString() ?? m.id,
              content: (replaceContent != null && replaceContent.isNotEmpty)
                  ? replaceContent
                  : m.content,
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HorizonSheetHeader(
                title: 'Sources vérifiées',
                subtitle: 'Chaque réponse s’appuie uniquement sur ces fiches vérifiées.',
              ),
              const SizedBox(height: 14),
              HorizonGroupedSection(
                children: [
                  for (var i = 0; i < citations.length; i++)
                    HorizonGroupedRow(
                      title: citations[i].title,
                      subtitle: () {
                        final fmtDate = formatFrenchDate(citations[i].verifiedAt);
                        final dateStr =
                            fmtDate.isNotEmpty ? fmtDate : citations[i].verifiedAt;
                        return '${citations[i].sourceLabel} · Vérifiée le $dateStr';
                      }(),
                      trailing: Text(
                        formatZone(citations[i].zone),
                        style: const TextStyle(
                          color: HorizonColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      showDivider: i < citations.length - 1,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HorizonColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Minimal iOS Top Navigation Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
              decoration: const BoxDecoration(
                color: HorizonColors.surface,
                border: Border(
                  bottom: BorderSide(color: HorizonColors.cardBorder, width: 0.5),
                ),
              ),
              child: Row(
                children: [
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
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'Sources vérifiées · Échanges anonymes',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: HorizonColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_remainingQuota != null) ...[
                    Text(
                      '$_remainingQuota/20',
                      style: const TextStyle(
                        color: HorizonColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  IconButton(
                    key: const Key('chat_new_conversation_button'),
                    tooltip: 'Nouvelle discussion',
                    onPressed: _sending ? null : () => _bootstrapConversation(forceNew: true),
                    icon: const Icon(
                      CupertinoIcons.square_pencil,
                      color: HorizonColors.primary,
                      size: 22,
                    ),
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
                                    CupertinoIcons.wifi_slash,
                                    size: 36,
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
                      : Container(
                          color: _messages.isEmpty
                              ? HorizonColors.canvas
                              : HorizonColors.surface,
                          child: ListView(
                            controller: _scrollCtrl,
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
                                const SizedBox(height: 10),
                              ],
                            ],
                          ),
                        ),
            ),

            if (_sendError != null)
              Container(
                width: double.infinity,
                color: HorizonColors.errorBg,
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _sendError!,
                        style: const TextStyle(
                          color: HorizonColors.errorFg,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (_lastFailedQuestion != null) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        key: const Key('chat_retry_send_button'),
                        onPressed: _sending
                            ? null
                            : () => _submitQuestion(_lastFailedQuestion, isRetry: true),
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ],
                ),
              ),

            // Clean iMessage Composer Bar
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: const BoxDecoration(
                color: HorizonColors.surface,
                border: Border(
                  top: BorderSide(color: HorizonColors.cardBorder, width: 0.5),
                ),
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
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: const BorderSide(
                            color: HorizonColors.primary,
                            width: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: IconButton(
                      key: const Key('chat_send_button'),
                      onPressed: _sending || _loadError != null
                          ? null
                          : () => _sendQuestion(),
                      style: IconButton.styleFrom(
                        backgroundColor: HorizonColors.primary,
                        disabledBackgroundColor: HorizonColors.surfaceContainer,
                        foregroundColor: Colors.white,
                        shape: const CircleBorder(),
                      ),
                      icon: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(CupertinoIcons.arrow_up, size: 20),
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
        const SizedBox(height: 12),
        Center(
          child: Image.asset(
            'assets/images/icon_tchadelan.png',
            width: 36,
            height: 36,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Salam ! Comment puis-je t’aider ?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: HorizonColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Réponses fondées uniquement sur nos fiches vérifiées (Tchad, Afrique et Europe).',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: HorizonColors.textSecondary,
            fontSize: 13.5,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),
        HorizonGroupedSection(
          title: 'Exemples de questions',
          children: [
            for (var i = 0; i < _quickPrompts.length; i++)
              HorizonGroupedRow(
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
          constraints: const BoxConstraints(maxWidth: 290),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: HorizonColors.primary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(
            message.content,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              height: 1.42,
            ),
          ),
        ),
      );
    }

    final bubble = Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: const BoxDecoration(
          color: HorizonColors.surfaceLow,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.flaggedDistress)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'Soutien prioritaire · Parle à un adulte de confiance',
                  style: TextStyle(
                    color: HorizonColors.warningFg,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (message.isRefusal)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'Hors base vérifiée · Transmis à l’équipe EF-23',
                  style: TextStyle(
                    color: HorizonColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (message.content.isEmpty && message.isStreaming)
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CupertinoActivityIndicator(radius: 8),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Consultation des fiches vérifiées...',
                      style: TextStyle(
                        color: HorizonColors.textMuted,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              )
            else
              HorizonSimpleMarkdown(
                data: message.content,
                textColor: HorizonColors.textPrimary,
                fontSize: 14.5,
              ),
            if (onOpenCitations != null) ...[
              const SizedBox(height: 10),
              const Divider(height: 0.5, thickness: 0.5, color: HorizonColors.neutralBorder),
              const SizedBox(height: 8),
              InkWell(
                key: Key('chat_citations_button_${message.id}'),
                onTap: onOpenCitations,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Sources vérifiées (${message.citations.length})',
                        style: const TextStyle(
                          color: HorizonColors.primary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Icon(
                      CupertinoIcons.chevron_right,
                      size: 14,
                      color: HorizonColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return message.isStreaming ? RepaintBoundary(child: bubble) : bubble;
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
          height: 68,
          decoration: BoxDecoration(
            color: HorizonColors.surfaceLow,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            width: 190,
            height: 44,
            decoration: BoxDecoration(
              color: HorizonColors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ],
    );
  }
}
