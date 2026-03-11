import 'package:flutter_test/flutter_test.dart';
import 'package:rest_graph_qr/models/anime_summary.dart';

void main() {
  test('AnimeSummary parsea JSON de Jikan', () {
    final parsed = AnimeSummary.fromJikanJson({
      'mal_id': 20,
      'title': 'Naruto',
      'images': {
        'jpg': {'image_url': 'https://cdn.myanimelist.net/images/anime/13/17405.jpg'},
      },
    });

    expect(parsed.id, 20);
    expect(parsed.title, 'Naruto');
    expect(parsed.imageUrl, contains('myanimelist'));
  });
}
