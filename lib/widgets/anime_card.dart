import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/anime_summary.dart';
import '../theme/app_theme.dart';

class AnimeCard extends StatefulWidget {
  const AnimeCard({
    super.key,
    required this.anime,
    required this.onTap,
  });

  final AnimeSummary anime;
  final VoidCallback onTap;

  @override
  State<AnimeCard> createState() => _AnimeCardState();
}

class _AnimeCardState extends State<AnimeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(20);

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              color: theme.colorScheme.surface,
              boxShadow: AppTheme.softShadow(AppTheme.violet),
              border: Border.all(
                color: AppTheme.withAlphaFraction(AppTheme.violet, 0.35),
                width: 1.2,
              ),
            ),
            child: ClipRRect(
              borderRadius: borderRadius,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: 'anime_cover_${widget.anime.id}',
                      child: CachedNetworkImage(
                        imageUrl: widget.anime.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppTheme.withAlphaFraction(AppTheme.violet, 0.08),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppTheme.withAlphaFraction(AppTheme.violet, 0.08),
                          child: const Icon(Icons.broken_image_outlined),
                        ),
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
                            AppTheme.withAlphaFraction(Colors.black, 0.08),
                            AppTheme.withAlphaFraction(Colors.black, 0.70),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 12,
                    child: Text(
                      widget.anime.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                        shadows: const [Shadow(color: Colors.black38, blurRadius: 12)],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.withAlphaFraction(Colors.white, 0.92),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppTheme.withAlphaFraction(AppTheme.animePink, 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome, size: 16, color: AppTheme.animePink),
                          const SizedBox(width: 6),
                          Text(
                            'Detalle',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: AppTheme.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
