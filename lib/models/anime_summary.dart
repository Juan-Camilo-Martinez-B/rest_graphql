class AnimeSummary {
  const AnimeSummary({
    required this.id,
    required this.title,
    required this.imageUrl,
  });

  final int id;
  final String title;
  final String imageUrl;

  factory AnimeSummary.fromJikanJson(Map<String, dynamic> json) {
    final images = (json['images'] as Map<String, dynamic>?);
    final jpg = images?['jpg'] as Map<String, dynamic>?;
    final imageUrl = (jpg?['image_url'] as String?) ?? '';

    return AnimeSummary(
      id: (json['mal_id'] as num).toInt(),
      title: (json['title'] as String?)?.trim().isNotEmpty == true
          ? (json['title'] as String).trim()
          : 'Sin título',
      imageUrl: imageUrl,
    );
  }
}

