import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_constants.dart';

class MovieApi with ChangeNotifier {
  Future<List<dynamic>> fetchPopularMovies() async {
    final response = await http.get(Uri.parse(
        '${ApiConstants.baseUrl}/movie/popular?api_key=${ApiConstants.apiKey}'));
    if (response.statusCode == 200) {
      return json.decode(response.body)['results'];
    } else {
      throw Exception('Failed to load movies');
    }
  }

  Future<List<dynamic>> fetchTrendingMovies() async {
    final response = await http.get(Uri.parse(
        '${ApiConstants.baseUrl}/trending/movie/week?api_key=${ApiConstants.apiKey}'));
    if (response.statusCode == 200) {
      return json.decode(response.body)['results'];
    }
    return [];
  }

  Future<List<dynamic>> fetchUpcomingMovies() async {
    final response = await http.get(Uri.parse(
        '${ApiConstants.baseUrl}/movie/upcoming?api_key=${ApiConstants.apiKey}'));
    if (response.statusCode == 200) {
      return json.decode(response.body)['results'];
    }
    return [];
  }

  Future<List<dynamic>> fetchMoviesByGenre(int genreId) async {
    final response = await http.get(Uri.parse(
        '${ApiConstants.baseUrl}/discover/movie?api_key=${ApiConstants.apiKey}&with_genres=$genreId'));
    if (response.statusCode == 200) {
      return json.decode(response.body)['results'];
    }
    return [];
  }

  Future<List<dynamic>> searchMovies(String query) async {
    final response = await http.get(Uri.parse(
        '${ApiConstants.baseUrl}/search/movie?api_key=${ApiConstants.apiKey}&query=$query'));
    if (response.statusCode == 200) {
      return json.decode(response.body)['results'];
    } else {
      throw Exception('Failed to search movies');
    }
  }

  Future<dynamic> fetchMovieDetails(int movieId) async {
    final response = await http.get(Uri.parse(
        '${ApiConstants.baseUrl}/movie/$movieId?api_key=${ApiConstants.apiKey}'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load movie details');
    }
  }

  Future<List<dynamic>> fetchMovieVideos(int movieId) async {
    final response = await http.get(Uri.parse(
        '${ApiConstants.baseUrl}/movie/$movieId/videos?api_key=${ApiConstants.apiKey}'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['results'] as List<dynamic>? ?? [];
    }
    return [];
  }

  Future<List<dynamic>> fetchMovieCredits(int movieId) async {
    final response = await http.get(Uri.parse(
        '${ApiConstants.baseUrl}/movie/$movieId/credits?api_key=${ApiConstants.apiKey}'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['cast'] as List<dynamic>? ?? [];
    }
    return [];
  }

  Future<dynamic> fetchMovieWatchProviders(int movieId) async {
    final response = await http.get(Uri.parse(
        '${ApiConstants.baseUrl}/movie/$movieId/watch/providers?api_key=${ApiConstants.apiKey}'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['results'] ?? {};
    }
    return {};
  }
}
