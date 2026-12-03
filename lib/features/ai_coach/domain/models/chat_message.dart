enum MessageSender { user, ai }

class ChatSource {
  final String source;
  final String? category;
  final int? page;

  const ChatSource({required this.source, this.category, this.page});

  factory ChatSource.fromJson(Map<String, dynamic> json) {
    final source = json['source'];
    final category = json['category'];
    final page = json['page'];
    if (source is! String ||
        (category != null && category is! String) ||
        (page != null && page is! num)) {
      throw const FormatException('Invalid chat source metadata');
    }
    return ChatSource(
      source: source,
      category: category as String?,
      page: (page as num?)?.toInt(),
    );
  }
}

class ChatMessage {
  final String id;
  final String content;
  final MessageSender sender;
  final DateTime timestamp;
  final List<ChatSource> sources;
  final bool hasSourceMetadata;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.sender,
    required this.timestamp,
    this.sources = const [],
    this.hasSourceMetadata = false,
  });
}
