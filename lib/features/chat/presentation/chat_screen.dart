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
    final p = context.palette;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        final mp = ctx.palette;
        return SafeArea(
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
                          style: TextStyle(
                            color: mp.muted,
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // En-tête Atelier Serif
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
              decoration: BoxDecoration(
                color: p.bg,
                border: Border(bottom: BorderSide(color: p.line, width: 1)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Conseiller IA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: atelierSerif(
                            color: p.ink,
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'Sources vérifiées · Échanges anonymes',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (_remainingQuota != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.line, width: 1),
                      ),
                      child: Text(
                        '$_remainingQuota/20',
                        style: TextStyle(
                          color: p.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: IconButton(
                      key: const Key('chat_new_conversation_button'),
                      tooltip: 'Nouvelle discussion',
                      onPressed:
                          _sending ? null : () => _bootstrapConversation(forceNew: true),
                      style: IconButton.styleFrom(
                        backgroundColor: p.surface,
                        foregroundColor: p.ink,
                        side: BorderSide(color: p.lineStrong, width: 1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(CupertinoIcons.square_pencil, size: 18),
                    ),
                  ),
                ],
              ),
            ),

            // Fil éditorial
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
                                  Icon(
                                    CupertinoIcons.wifi_slash,
                                    size: 32,
                                    color: p.errorFg,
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
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          children: [
                            if (_messages.isEmpty)
                              _AiWelcomeView(
                                sending: _sending,
                                onSelectPrompt: _sendQuestion,
                              ),
                            for (final msg in _messages) ...[
                              _AtelierTurn(
                                message: msg,
                                onOpenCitations: msg.citations.isNotEmpty
                                    ? () => _openCitationsSheet(msg.citations)
                                    : null,
                              ),
                              const SizedBox(height: 16),
                            ],
                          ],
                        ),
            ),

            if (_sendError != null)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: p.errorBg,
                  border: Border(top: BorderSide(color: p.errorBorder, width: 1)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _sendError!,
                        style: TextStyle(
                          color: p.errorFg,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (_lastFailedQuestion != null) ...[
                      const SizedBox(width: 8),
                      OutlinedButton(
                        key: const Key('chat_retry_send_button'),
                        onPressed: _sending
                            ? null
                            : () => _submitQuestion(_lastFailedQuestion, isRetry: true),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(44, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          backgroundColor: p.surface,
                          foregroundColor: p.errorFg,
                          side: BorderSide(color: p.errorFg, width: 1),
                        ),
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ],
                ),
              ),

            // Compositeur Atelier
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              decoration: BoxDecoration(
                color: p.bg,
                border: Border(top: BorderSide(color: p.line, width: 1)),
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
                        hintText: 'Poser une question…',
                        filled: true,
                        fillColor: p.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: p.line, width: 1),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: p.line, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: p.cobalt, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      key: const Key('chat_send_button'),
                      onPressed: _sending || _loadError != null
                          ? null
                          : () => _sendQuestion(),
                      style: IconButton.styleFrom(
                        backgroundColor: p.cobalt,
                        disabledBackgroundColor: p.surfaceSubtle,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                          : const Icon(Icons.arrow_upward_rounded, size: 19),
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
    final p = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Row(
          children: [
            Image.asset(
              'assets/images/icon_tchadelan.png',
              width: 28,
              height: 28,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: HorizonIndexTag(
                index: 'RAG',
                label: 'BASE VÉRIFIÉE',
                accentDot: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Salam ! Comment puis-je t’aider ?',
          style: atelierSerif(
            color: p.ink,
            fontSize: 23,
            fontWeight: FontWeight.w700,
            height: 1.22,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Chaque réponse cite les fiches vérifiées (Tchad, Afrique et Europe). Si l’information manque, la question est transmise à l’équipe.',
          style: TextStyle(color: p.muted, fontSize: 13.5, height: 1.44),
        ),
        const SizedBox(height: 20),
        Text(
          'QUESTIONS FRÉQUENTES',
          style: TextStyle(
            color: p.muted,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _quickPrompts.length; i++)
          InkWell(
            onTap: sending ? null : () => onSelectPrompt(_quickPrompts[i]),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: p.line, width: 1)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _quickPrompts[i],
                      style: atelierSerif(
                        color: p.ink,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.north_east_rounded, size: 15, color: p.cobalt),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _AtelierTurn extends StatelessWidget {
  const _AtelierTurn({
    required this.message,
    this.onOpenCitations,
  });

  final ChatMessageModel message;
  final VoidCallback? onOpenCitations;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    if (message.isUser) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TOI',
            style: TextStyle(
              color: p.muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message.content,
            style: atelierSerif(
              color: p.ink,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.28,
            ),
          ),
        ],
      );
    }

    final headerColor = (message.flaggedDistress || message.isRefusal)
        ? p.ochre
        : p.sage;

    final card = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                message.flaggedDistress
                    ? 'SOUTIEN PRIORITAIRE'
                    : message.isRefusal
                        ? 'HORS BASE VÉRIFIÉE'
                        : 'RÉPONSE VÉRIFIÉE',
                style: TextStyle(
                  color: headerColor,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
              ),
              if (message.isRefusal) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '· Transmis à l’équipe EF-23',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.warningFg,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (message.flaggedDistress) ...[
            const SizedBox(height: 6),
            Text(
              'Parle à un adulte de confiance ou un proche dès maintenant.',
              style: TextStyle(
                color: p.warningFg,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 8),
          if (message.content.isEmpty && message.isStreaming)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CupertinoActivityIndicator(radius: 8),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Consultation des fiches vérifiées...',
                    style: TextStyle(
                      color: p.muted,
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
              textColor: p.ink,
              fontSize: 14.5,
            ),
          if (onOpenCitations != null) ...[
            const SizedBox(height: 12),
            Divider(height: 1, thickness: 1, color: p.line),
            const SizedBox(height: 10),
            InkWell(
              key: Key('chat_citations_button_${message.id}'),
              onTap: onOpenCitations,
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Voir les ${message.citations.length} fiches sources',
                      style: TextStyle(
                        color: p.cobalt,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Icons.north_east_rounded, size: 14, color: p.cobalt),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    return message.isStreaming ? RepaintBoundary(child: card) : card;
  }
}

class _ChatSkeleton extends StatelessWidget {
  const _ChatSkeleton();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          height: 24,
          width: 200,
          decoration: BoxDecoration(
            color: p.surfaceSubtle,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          height: 110,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.line),
          ),
        ),
      ],
    );
  }
}
