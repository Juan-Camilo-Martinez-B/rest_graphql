import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import 'screens/anime_list_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initHiveForFlutter();

  // Cliente GraphQL global para consumir AniList, compartido por toda la app.
  final link = HttpLink('https://graphql.anilist.co');
  final client = GraphQLClient(
    link: link,
    cache: GraphQLCache(store: HiveStore()),
  );

  runApp(MyApp(graphQLClient: ValueNotifier(client)));
}

class MyApp extends StatelessWidget {
  MyApp({super.key, ValueNotifier<GraphQLClient>? graphQLClient})
    : graphQLClient =
          graphQLClient ??
          ValueNotifier(
            GraphQLClient(
              link: HttpLink('https://graphql.anilist.co'),
              cache: GraphQLCache(),
            ),
          );

  final ValueNotifier<GraphQLClient> graphQLClient;

  @override
  Widget build(BuildContext context) {
    return GraphQLProvider(
      client: graphQLClient,
      child: MaterialApp(
        title: 'AnimeDex',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const AnimeListScreen(),
      ),
    );
  }
}
