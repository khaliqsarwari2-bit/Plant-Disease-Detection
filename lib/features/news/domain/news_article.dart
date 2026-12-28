class NewsArticle {
  final String title;
  final String description;
  final String? image;
  final String? url;
  final String? source;
  final DateTime? publishedAt;

  const NewsArticle({
    required this.title,
    required this.description,
    this.image,
    this.url,
    this.source,
    this.publishedAt,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      title: json['title']?.toString() ?? 'Untitled',
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString(),
      url: json['url']?.toString(),
      source: json['source']?.toString(),
      publishedAt: DateTime.tryParse(
        json['publishedAt']?.toString() ?? '',
      ),
    );
  }
}
