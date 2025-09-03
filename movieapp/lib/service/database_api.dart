import 'package:supabase_flutter/supabase_flutter.dart';

class ApiService {
  final supa = Supabase.instance.client;

  // Fetch movies by genre
  Future<List<MovieModel>> fetchMoviesByGenre(String genre) async {
    final response = await Supabase.instance.client
        .from('movies')
        .select()
        .eq('movie_genre', genre);

    final List data = response;
    return data.map((movie) => MovieModel.fromJson(movie)).toList();
  }

  Future<List<MovieModel>> fetchMovies() async {
    final supa = Supabase.instance.client;

    try {
      final response = await supa.from('movies').select();

      final data = response as List<dynamic>;
      print('Movies fetched successfully.');
      return MovieModel.fromJsonList(data);
    } catch (e) {
      print('Error: $e');
      return [];
    }
  }
}

//
class MovieModel {
  final int id;
  final String movie_title;
  final String movie_genre;
  final String release_date;
  final String movie_overview;
  final String poster_path;
  final String language;
  final dynamic movie_rating;

  MovieModel(
      {required this.movie_title,
      required this.id,
      required this.movie_genre,
      required this.release_date,
      required this.movie_overview,
      required this.poster_path,
      required this.language,
      required this.movie_rating});

  factory MovieModel.fromJson(dynamic json2) {
    return MovieModel(
      id: json2['movie_id'] ?? 0,
      movie_title: json2["movie_title"] ?? "",
      movie_genre: json2["movie_genre"] ?? "",
      release_date: json2['release_date'] ?? "DateTime.now()",
      movie_overview: json2['movie_overview'] ?? '',
      poster_path: json2['poster_path'] ?? "",
      language: json2['language'] ?? "",
      movie_rating: json2['movie_rating'] ?? 0.0,
    );
  }
  static List<MovieModel> fromJsonList(List<dynamic> jsonList) {
    print(jsonList);
    return jsonList.map((json) => MovieModel.fromJson(json)).toList();
  }
}
