class ChatConversationModel {
  const ChatConversationModel({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    return ChatConversationModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  final String id;
  final String title;
  final String createdAt;
  final String updatedAt;
}

class ChatCitation {
  const ChatCitation({
    required this.entityType,
    required this.entitySlug,
    required this.title,
    required this.sourceLabel,
    required this.zone,
    required this.confidenceLevel,
    required this.verifiedAt,
    required this.similarity,
  });

  factory ChatCitation.fromJson(Map<String, dynamic> json) {
    return ChatCitation(
      entityType: json['entity_type']?.toString() ?? 'program',
      entitySlug: json['entity_slug']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Source vérifiée',
      sourceLabel: json['source_label']?.toString() ?? '',
      zone: json['zone']?.toString() ?? 'all',
      confidenceLevel: json['confidence_level']?.toString() ?? 'medium',
      verifiedAt: json['verified_at']?.toString() ?? '',
      similarity: (json['similarity'] as num?)?.toDouble() ?? 0.0,
    );
  }

  final String entityType;
  final String entitySlug;
  final String title;
  final String sourceLabel;
  final String zone;
  final String confidenceLevel;
  final String verifiedAt;
  final double similarity;
}

class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.role,
    required this.content,
    this.citations = const <ChatCitation>[],
    this.isRefusal = false,
    this.flaggedDistress = false,
    this.maxSimilarity,
    this.latencyMs,
    this.createdAt = '',
    this.isStreaming = false,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final rawCitations = json['citations'];
    final citations = rawCitations is List
        ? rawCitations
            .whereType<Map<String, dynamic>>()
            .map(ChatCitation.fromJson)
            .toList(growable: false)
        : const <ChatCitation>[];

    return ChatMessageModel(
      id: json['id']?.toString() ?? '',
      role: json['role']?.toString() ?? 'assistant',
      content: json['content']?.toString() ?? '',
      citations: citations,
      isRefusal: json['is_refusal'] == true,
      flaggedDistress: json['flagged_distress'] == true,
      maxSimilarity: (json['max_similarity'] as num?)?.toDouble(),
      latencyMs: (json['latency_ms'] as num?)?.toInt(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  final String id;
  final String role;
  final String content;
  final List<ChatCitation> citations;
  final bool isRefusal;
  final bool flaggedDistress;
  final double? maxSimilarity;
  final int? latencyMs;
  final String createdAt;
  final bool isStreaming;

  bool get isUser => role == 'user';

  ChatMessageModel copyWith({
    String? id,
    String? content,
    List<ChatCitation>? citations,
    bool? isRefusal,
    bool? flaggedDistress,
    bool? isStreaming,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      role: role,
      content: content ?? this.content,
      citations: citations ?? this.citations,
      isRefusal: isRefusal ?? this.isRefusal,
      flaggedDistress: flaggedDistress ?? this.flaggedDistress,
      maxSimilarity: maxSimilarity,
      latencyMs: latencyMs,
      createdAt: createdAt,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}

enum ChatStreamEventType { delta, citations, done, error }

class ChatStreamEvent {
  const ChatStreamEvent({required this.type, required this.data});

  final ChatStreamEventType type;
  final Map<String, dynamic> data;
}
