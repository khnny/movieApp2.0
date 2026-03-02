import 'package:flutter/material.dart';
import '../api/api_constants.dart';

class MovieCard extends StatelessWidget {
  final dynamic movie;
  final VoidCallback onTap;
  const MovieCard({super.key, required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: movie['poster_path'] != null
            ? Image.network(
                '${ApiConstants.imageBaseUrl}${movie['poster_path']}',
                width: 50,
                fit: BoxFit.cover,
              )
            : const Icon(Icons.movie, size: 50),
        title: Text(movie['title'] ?? ''),
        subtitle: Text('Rating: ${movie['vote_average'] ?? 'N/A'}'),
        onTap: onTap,
      ),
    );
  }
}
