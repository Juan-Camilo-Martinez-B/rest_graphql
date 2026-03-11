import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import '../models/anime_detail.dart';
import '../models/anime_summary.dart';
import '../services/graphql_service.dart';
import '../theme/app_theme.dart';
import '../widgets/character_card.dart';

class AnimeDetailScreen extends StatefulWidget {
  const AnimeDetailScreen({super.key, required this.anime});

  final AnimeSummary anime;

  @override
  State<AnimeDetailScreen> createState() => _AnimeDetailScreenState();
}

class _AnimeDetailScreenState extends State<AnimeDetailScreen> {
  Future<AnimeDetail>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pantalla 2: consulta GraphQL (AniList) usando el título que llega desde REST.
    _future ??= GraphqlService(GraphQLProvider.of(context).value)
        .fetchAnimeDetailByTitle(widget.anime.title);
  }

  Future<void> _retry() async {
    setState(() {
      _future = GraphqlService(GraphQLProvider.of(context).value)
          .fetchAnimeDetailByTitle(widget.anime.title);
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Detalle'),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient()),
        child: SafeArea(
          child: FutureBuilder<AnimeDetail>(
            future: _future,
            builder: (context, snapshot) {
              final detail = snapshot.data;
              final coverUrl = (detail?.coverUrl.isNotEmpty == true)
                  ? detail!.coverUrl
                  : widget.anime.imageUrl;

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: _CoverPanel(
                        heroTag: 'anime_cover_${widget.anime.id}',
                        coverUrl: coverUrl,
                        title: detail?.title ?? widget.anime.title,
                        episodes: detail?.episodes,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: () {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: Padding(
                            padding: EdgeInsets.only(top: 18),
                            child: CircularProgressIndicator(),
                          ));
                        }

                        if (snapshot.hasError) {
                          return _DetailError(
                            message: snapshot.error.toString(),
                            onRetry: _retry,
                          );
                        }

                        if (detail == null) {
                          return _DetailError(
                            message: 'No se pudo cargar el detalle.',
                            onRetry: _retry,
                          );
                        }

                        return _DetailBody(detail: detail);
                      }(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CoverPanel extends StatelessWidget {
  const _CoverPanel({
    required this.heroTag,
    required this.coverUrl,
    required this.title,
    required this.episodes,
  });

  final String heroTag;
  final String coverUrl;
  final String title;
  final int? episodes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(22);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: borderRadius,
        border: Border.all(
          color: AppTheme.withAlphaFraction(AppTheme.animePink, 0.28),
          width: 1.2,
        ),
        boxShadow: AppTheme.softShadow(AppTheme.animePink),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: heroTag,
                    child: CachedNetworkImage(
                      imageUrl: coverUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppTheme.withAlphaFraction(AppTheme.animePink, 0.08),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppTheme.withAlphaFraction(AppTheme.animePink, 0.08),
                        child: const Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppTheme.withAlphaFraction(Colors.black, 0.18),
                            AppTheme.withAlphaFraction(Colors.black, 0.72),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 14,
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        shadows: const [Shadow(color: Colors.black38, blurRadius: 12)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _Badge(
                    icon: Icons.movie_filter_rounded,
                    label: episodes == null ? 'Episodios: —' : 'Episodios: $episodes',
                    color: AppTheme.skyBlue,
                  ),
                  _Badge(
                    icon: Icons.graphic_eq_rounded,
                    label: 'GraphQL',
                    color: AppTheme.violet,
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

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.withAlphaFraction(color, 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.withAlphaFraction(color, 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail});

  final AnimeDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.withAlphaFraction(AppTheme.violet, 0.22),
              width: 1.2,
            ),
            boxShadow: AppTheme.softShadow(AppTheme.violet),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.menu_book_rounded, color: AppTheme.violet),
                  const SizedBox(width: 10),
                  Text(
                    'Sinopsis',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(detail.description, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(Icons.groups_rounded, color: AppTheme.skyBlue),
            const SizedBox(width: 10),
            Text(
              'Personajes principales',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (detail.characters.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.withAlphaFraction(AppTheme.skyBlue, 0.22)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppTheme.skyBlue),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('No hay personajes disponibles para este anime.'),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: 178,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: detail.characters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return CharacterCard(character: detail.characters[index]);
              },
            ),
          ),
      ],
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.withAlphaFraction(AppTheme.animePink, 0.22)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(Icons.warning_amber_rounded, color: theme.colorScheme.primary, size: 38),
          const SizedBox(height: 10),
          Text('Error al cargar', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => onRetry(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}
