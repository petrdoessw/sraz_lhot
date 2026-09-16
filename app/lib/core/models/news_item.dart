import 'event_time.dart';

/// Aktualita z `GET /api/v1/news` – čte se živě, není v bundlu.
class NewsItem {
  const NewsItem({
    required this.id,
    required this.title,
    required this.body,
    required this.publishedAt,
  });

  final int id;
  final String title;

  /// Markdown.
  final String body;
  final EventTime publishedAt;

  factory NewsItem.fromJson(Map<String, dynamic> json) => NewsItem(
        id: json['id'] as int,
        title: json['title'] as String,
        body: json['body'] as String? ?? '',
        publishedAt: EventTime.parse(json['publishedAt'] as String),
      );

  static List<NewsItem> listFromJson(List<dynamic> json) =>
      json.map((e) => NewsItem.fromJson(e as Map<String, dynamic>)).toList();
}
