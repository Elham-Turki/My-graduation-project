import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/features/home/movie_details.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MoviesByLanguage extends StatefulWidget {
  const MoviesByLanguage({super.key});

  @override
  State<MoviesByLanguage> createState() => _MoviesByLanguageState();
}

class _MoviesByLanguageState extends State<MoviesByLanguage> {
  List<String> languages = [];
  List movies = [];
  String? selectedLanguage;

  @override
  void initState() {
    super.initState();
    fetchLanguages();
  }

  // Fetch all unique languages from the 'language' column in the 'movies' table
  Future<void> fetchLanguages() async {
    try {
      final response =
          await Supabase.instance.client.from('movies').select('language');
      setState(() {
        languages = response
            .map<String>((lang) => lang['language'] as String)
            .toSet()
            .toList(); // Use Set to ensure unique languages
      });
    } catch (e) {
      debugPrint('Error fetching languages: $e');
    }
  }

  // Fetch all movies for the selected language
  Future<void> fetchMovies(String language) async {
    try {
      final response = await Supabase.instance.client
          .from('movies')
          .select()
          .eq('language', language);
      setState(() {
        movies = response;
      });
    } catch (e) {
      debugPrint('Error fetching movies: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Movies by Language'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<String>(
              style: TextStyle(color: Colors.white),
              value: selectedLanguage,
              hint: const Text('Select a language'),
              isExpanded: true,
              items: languages
                  .map((lang) => DropdownMenuItem(
                        value: lang,
                        child: Text(lang),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedLanguage = value;
                  movies.clear();
                });
                if (value != null) fetchMovies(value);
              },
            ),
            const SizedBox(height: 16),
            // Display movies in a list
            Expanded(
              child: movies.isEmpty
                  ? const Center(
                      child: Text(''),
                    )
                  : ListView.builder(
                      itemCount: movies.length,
                      itemBuilder: (context, index) {
                        final movie = movies[index];
                        return InkWell(
                          onTap: () {
                            Navigator.of(context).pushReplacement(
                              CupertinoPageRoute(
                                builder: (context) => MoviesDetailsView(
                                  image: movie['poster_path'],
                                  title: movie['movie_title'],
                                  rating: movie['movie_rating'],
                                  movieOverview: movie['movie_overview'],
                                  releaseDate: movie['release_date'],
                                  language: movie['langauge'],
                                  movieId: movie['movie_id'],
                                  movies: movies,
                                  genre: movie['movie_genre'],
                                ),
                              ),
                            );
                          },
                          child: Card(
                            margin: const EdgeInsets.symmetric(vertical: 8.0),
                            child: ListTile(
                              leading: movie['poster_path'] != null
                                  ? Image.network(movie['poster_path'])
                                  : const Icon(Icons.movie),
                              title: Text(movie['movie_title'] ?? 'No Title'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      'Genre: ${movie['movie_genre'] ?? 'N/A'}'),
                                  Text(
                                      'Rating: ${movie['movie_rating'] ?? 'N/A'}'),
                                  Text(
                                      'Release Date: ${movie['release_date'] ?? 'N/A'}'),
                                ],
                              ),
                              trailing:
                                  Text('${movie['duration'] ?? 'N/A'} min'),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
