import 'package:flutter/material.dart';
import 'package:movieapp/features/home/movie_details.dart';
import 'package:movieapp/service/database_api.dart';

class SeeAllMovies extends StatelessWidget {
  const SeeAllMovies({super.key, required this.movies});
  final List<MovieModel> movies;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: GridView.builder(
          itemCount: movies.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, childAspectRatio: 0.8),
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => MoviesDetailsView(
                            image: movies[index].poster_path,
                            title: movies[index].movie_title,
                            rating: movies[index].movie_rating,
                            movieOverview: movies[index].movie_overview,
                            releaseDate: movies[index].release_date,
                            language: movies[index].language,
                            movieId: movies[index].id,
                            movies: movies,
                            genre: movies[index].movie_genre,
                          )));
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(movies[index].poster_path),
                ),
              ),
            );
          }),
    );
  }
}
