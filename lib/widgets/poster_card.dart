import 'package:flutter/material.dart';
import 'package:popcornhub/api/api_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PosterCard extends StatelessWidget {
  final dynamic movie;
  final VoidCallback onTap;
  final double width;

  const PosterCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.width = 120,
  });

  @override
  Widget build(BuildContext context) {
    final posterPath = movie['poster_path'] as String?;
    final title = movie['title'] as String? ?? '';
    final subtitle = movie['vote_average'] != null
        ? (movie['vote_average'] as num).toStringAsFixed(1)
        : null;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: posterPath != null
                    ? CachedNetworkImage(
                        imageUrl: '${ApiConstants.imageBaseUrl}$posterPath',
                        width: width,
                        height: width * 1.5,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          width: width,
                          height: width * 1.5,
                          color: Colors.grey.shade800,
                          child: const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          width: width,
                          height: width * 1.5,
                          color: Colors.grey.shade800,
                          child: const Icon(Icons.movie, size: 48),
                        ),
                      )
                    : Container(
                        width: width,
                        height: width * 1.5,
                        color: Colors.grey.shade800,
                        child: const Icon(Icons.movie, size: 48),
                      ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
