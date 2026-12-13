import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../theme/app_theme.dart';

class MediaCard extends StatelessWidget {
  const MediaCard({super.key, required this.item, this.onTap, this.width = 132});
  final MediaItem item;
  final VoidCallback? onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(
            aspectRatio: 0.68,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: item.poster.isEmpty
                  ? _placeholder()
                  : CachedNetworkImage(
                      imageUrl: item.poster,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => _placeholder(),
                      errorWidget: (_, __, ___) => _placeholder(),
                    ),
            ),
          ),
          const SizedBox(height: 9),
          Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text([item.year, if (item.rating.isNotEmpty) '★ ${item.rating}'].where((s) => s.isNotEmpty).join('  ·  '), style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
        ]),
      ),
    );
  }

  Widget _placeholder() => Container(
    color: AppTheme.surface2,
    alignment: Alignment.center,
    child: const Icon(Icons.movie_creation_outlined, color: AppTheme.violetBright, size: 34),
  );
}
