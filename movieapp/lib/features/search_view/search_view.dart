import 'package:flutter/material.dart';
import 'package:movieapp/features/home/movie_details.dart';
import 'package:movieapp/service/database_api.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  late Future<List<MovieModel>> movies;
  List<MovieModel> searchResults = [];

  @override
  void initState() {
    super.initState();
    movies = ApiService().fetchMovies();
  }

  void _searchMovies(String query) {
    setState(() {
      searchResults = [];
      movies.then((movieList) {
        searchResults = movieList
            .where((movie) =>
                movie.movie_title.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Movies'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Search...',
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
              onChanged: _searchMovies,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<MovieModel>>(
              future: movies,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(child: Text('Error fetching movies'));
                } else {
                  return ListView.builder(
                      itemCount: searchResults.length,
                      itemBuilder: (context, index) {
                        final movie = searchResults[index];
                        return InkWell(
                          onTap: () {
                            Navigator.of(context).push(MaterialPageRoute(
                                builder: (context) => MoviesDetailsView(
                                      image: movie.poster_path,
                                      title: movie.movie_title,
                                      rating: movie.movie_rating,
                                      movieOverview: movie.movie_overview,
                                      releaseDate: movie.release_date,
                                      language: movie.language,
                                      movieId: movie.id,
                                      movies: movies,
                                      genre: movie.movie_genre,
                                    )));
                          },
                          child: Column(
                            spacing: 10,
                            children: [
                              Image.network(
                                movie.poster_path,
                                height: 200,
                              ),
                              Text(movie.movie_title,
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                              const SizedBox(
                                height: 20,
                              ),
                            ],
                          ),
                        );
                      }
                      // title: Text(movie.movie_title),
                      // onTap: () {

                      // }
                      );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
