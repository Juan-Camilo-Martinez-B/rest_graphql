import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/character.dart';
import '../theme/app_theme.dart';

class CharacterCard extends StatelessWidget {
  const CharacterCard({super.key, required this.character});

  final Character character;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 132,
      height: 178,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.withAlphaFraction(AppTheme.skyBlue, 0.35)),
        boxShadow: AppTheme.softShadow(AppTheme.skyBlue),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CachedNetworkImage(
                imageUrl: character.imageUrl,
                width: 108,
                height: 108,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 108,
                  height: 108,
                  color: AppTheme.withAlphaFraction(AppTheme.skyBlue, 0.10),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 108,
                  height: 108,
                  color: AppTheme.withAlphaFraction(AppTheme.skyBlue, 0.10),
                  child: const Icon(Icons.person_off_outlined),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: Text(
                  character.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
