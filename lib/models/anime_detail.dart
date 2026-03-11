import 'character.dart';

class AnimeDetail {
  const AnimeDetail({
    required this.title,
    required this.description,
    required this.episodes,
    required this.coverUrl,
    required this.characters,
  });

  final String title;
  final String description;
  final int? episodes;
  final String coverUrl;
  final List<Character> characters;
}

