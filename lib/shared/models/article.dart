class ArticleSummary {
  final String id;
  final String title;
  final String topic;
  final String? imageUrl;
  final DateTime publishedAt;
  final String sourceName;
  final List<String> availableLevels;
  final int readingTimeMin;
  final bool isRead;
  final bool isFavorite;

  const ArticleSummary({
    required this.id,
    required this.title,
    required this.topic,
    required this.imageUrl,
    required this.publishedAt,
    required this.sourceName,
    required this.availableLevels,
    required this.readingTimeMin,
    required this.isRead,
    required this.isFavorite,
  });

  factory ArticleSummary.fromJson(Map<String, dynamic> json) {
    return ArticleSummary(
      id: json['id'] as String,
      title: json['title'] as String,
      topic: json['topic'] as String,
      imageUrl: json['image_url'] as String?,
      publishedAt: DateTime.parse(json['published_at'] as String),
      sourceName: json['source_name'] as String,
      availableLevels: List<String>.from(json['available_levels'] as List),
      readingTimeMin: json['reading_time_min'] as int? ?? 3,
      isRead: json['is_read'] as bool? ?? false,
      isFavorite: json['is_favorite'] as bool? ?? false,
    );
  }
}

class ArticleContent {
  final String level;
  final String title;
  final String body;
  final int wordCount;

  const ArticleContent({
    required this.level,
    required this.title,
    required this.body,
    required this.wordCount,
  });

  factory ArticleContent.fromJson(Map<String, dynamic> json) {
    return ArticleContent(
      level: json['level'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      wordCount: json['word_count'] as int? ?? 0,
    );
  }
}

class ArticleDetail {
  final String id;
  final ArticleContent content;
  final String topic;
  final String? imageUrl;
  final String sourceUrl;
  final String sourceName;
  final DateTime publishedAt;
  final List<String> availableLevels;
  final int readingTimeMin;

  const ArticleDetail({
    required this.id,
    required this.content,
    required this.topic,
    required this.imageUrl,
    required this.sourceUrl,
    required this.sourceName,
    required this.publishedAt,
    required this.availableLevels,
    required this.readingTimeMin,
  });

  factory ArticleDetail.fromJson(Map<String, dynamic> json) {
    return ArticleDetail(
      id: json['id'] as String,
      content: ArticleContent.fromJson(json['content'] as Map<String, dynamic>),
      topic: json['topic'] as String,
      imageUrl: json['image_url'] as String?,
      sourceUrl: json['source_url'] as String,
      sourceName: json['source_name'] as String,
      publishedAt: DateTime.parse(json['published_at'] as String),
      availableLevels: List<String>.from(json['available_levels'] as List),
      readingTimeMin: json['reading_time_min'] as int? ?? 3,
    );
  }
}
