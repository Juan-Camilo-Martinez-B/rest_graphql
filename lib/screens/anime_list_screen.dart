import 'package:flutter/material.dart';

import '../models/anime_summary.dart';
import '../services/rest_service.dart';
import '../theme/app_theme.dart';
import '../widgets/anime_card.dart';
import 'anime_detail_screen.dart';

class AnimeListScreen extends StatefulWidget {
  const AnimeListScreen({super.key});

  @override
  State<AnimeListScreen> createState() => _AnimeListScreenState();
}

class _AnimeListScreenState extends State<AnimeListScreen> {
  final RestService _restService = RestService();

  late Future<List<AnimeSummary>> _future;

  @override
  void initState() {
    super.initState();
    // Pantalla 1: consume REST (Jikan) para construir el directorio.
    _future = _restService.fetchAnimeDirectory(total: 50);
  }

  Future<void> _reload() async {
    setState(() {
      _future = _restService.fetchAnimeDirectory(total: 50);
    });
    await _future;
  }

  void _openDetail(AnimeSummary anime) {
    Navigator.of(context).push(_mangaRoute(AnimeDetailScreen(anime: anime)));
  }

  PageRouteBuilder<void> _mangaRoute(Widget page) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('AnimeDex'),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient()),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _reload,
            color: theme.colorScheme.primary,
            child: FutureBuilder<List<AnimeSummary>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return _ErrorState(
                    message: snapshot.error.toString(),
                    onRetry: _reload,
                  );
                }

                final animes = snapshot.data ?? const <AnimeSummary>[];
                if (animes.isEmpty) {
                  return _ErrorState(
                    message: 'No se encontraron animes en este momento.',
                    onRetry: _reload,
                  );
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: animes.length,
                    itemBuilder: (context, index) {
                      final anime = animes[index];
                      return AnimeCard(
                        anime: anime,
                        onTap: () => _openDetail(anime),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      children: [
        const SizedBox(height: 24),
        Icon(Icons.wifi_off_rounded, size: 64, color: theme.colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          'Ups…',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        Center(
          child: FilledButton.icon(
            onPressed: () => onRetry(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reintentar'),
          ),
        ),
      ],
    );
  }
}
