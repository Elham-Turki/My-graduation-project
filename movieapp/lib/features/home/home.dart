import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/core/asset_manager.dart';
import 'package:movieapp/features/favorites/favorites_page.dart';
import 'package:movieapp/features/home/movie_details.dart';
import 'package:movieapp/features/home/widgets/cats_view.dart';
import 'package:movieapp/features/home/widgets/custom_app_bar.dart';
import 'package:movieapp/features/home/widgets/search_text_field.dart';
import 'package:movieapp/features/movies/movies_page.dart';
import 'package:movieapp/features/movies_by_langauge/movies_by_langauge.dart';
import 'package:movieapp/features/search_view/search_view.dart';
import 'package:movieapp/service/reco_provider.dart';
import 'package:movieapp/service/database_api.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late PageController _pageController;
  late Future<List<MovieModel>> m1;
  late Future<List<MovieModel>> recommendedMovies;
  List<MovieModel> moviesdata = [];

  @override
  void initState() {
    super.initState();
    m1 = ApiService().fetchMovies();
    _pageController = PageController(viewportFraction: 0.7, initialPage: 1);
  }

  Future<List<MovieModel>> fetchRecommendedMovies(String genre) async {
    if (genre.isEmpty) return [];

    final response = await Supabase.instance.client
        .from('movies')
        .select()
        .eq('movie_genre', genre);

    final List data = response;
    return data.map((movie) => MovieModel.fromJson(movie)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context);
    final Size size = MediaQuery.sizeOf(context);

    return Scaffold(
      appBar: const CustomAppBar(),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (context) => const SearchView()),
                    );
                  },
                  child: const SearcTextField(),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Filters",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {});
                      },
                      icon: Icon(
                        Icons.refresh,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  InkWell(
                    onTap: () => movieProvider.setSelectedGenre("Action"),
                    child: CatsVoew(image: AppAssets.logo1, title: "genre"),
                  ),
                  CatsVoew(image: AppAssets.logo2, title: "top TDMB"),
                  InkWell(
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => MoviesByLanguage()));
                      },
                      child:
                          CatsVoew(image: AppAssets.logo3, title: "languages")),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => FavoritesPage()));
                    },
                    child: CatsVoew(image: "", title: "Favorites"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (movieProvider.selectedGenre.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text.rich(TextSpan(children: [
                        TextSpan(
                            text: movieProvider.selectedGenre,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.white)),
                        TextSpan(
                            text: " movies",
                            style: TextStyle(
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                                fontSize: 18))
                      ])),
                    ],
                  ),
                ),
              FutureBuilder<List<MovieModel>>(
                  future: fetchRecommendedMovies(movieProvider.selectedGenre),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      );
                    }

                    final recommendedMovies = snapshot.data;
                    if (recommendedMovies!.isNotEmpty) {
                      return SizedBox(
                        height: size.height * 0.39,
                        child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: recommendedMovies.length ?? 0,
                            itemBuilder: (context, index) {
                              return Padding(
                                  padding: const EdgeInsets.all(9.0),
                                  child: ClipRRect(
                                      borderRadius: BorderRadius.circular(15),
                                      child: GestureDetector(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            CupertinoPageRoute(
                                              builder: (context) =>
                                                  MoviesDetailsView(
                                                image: recommendedMovies[index]
                                                    .poster_path,
                                                title: recommendedMovies[index]
                                                    .movie_title,
                                                rating: recommendedMovies[index]
                                                    .movie_rating,
                                                movieOverview:
                                                    recommendedMovies[index]
                                                        .movie_overview,
                                                language:
                                                    recommendedMovies[index]
                                                        .language,
                                                releaseDate:
                                                    recommendedMovies[index]
                                                        .release_date,
                                                movieId:
                                                    recommendedMovies[index].id,
                                                movies: recommendedMovies,
                                                genre: recommendedMovies[index]
                                                    .movie_genre,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Image.network(
                                          recommendedMovies[index].poster_path,
                                          fit: BoxFit.fill,
                                        ),
                                      )));
                            }),
                      );
                    }
                    return SizedBox.shrink();
                  }),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text.rich(TextSpan(children: [
                      TextSpan(
                          text: "Featured",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.white)),
                      TextSpan(
                          text: " movies",
                          style: TextStyle(
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                              fontSize: 18))
                    ])),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => SeeAllMovies(
                                  movies: moviesdata,
                                )));
                      },
                      child: const Text(
                        "see all",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              FutureBuilder<List<MovieModel>>(
                future: m1,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final data = snapshot.data;
                  moviesdata = data!;
                  return SizedBox(
                    height: size.height * 0.39,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: data.length,
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.all(9.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  CupertinoPageRoute(
                                    builder: (context) => MoviesDetailsView(
                                      image: data[index].poster_path,
                                      title: data[index].movie_title,
                                      rating: data[index].movie_rating,
                                      movieOverview: data[index].movie_overview,
                                      language: data[index].language,
                                      releaseDate: data[index].release_date,
                                      movieId: data[index].id,
                                      movies: data,
                                      genre: data[index].movie_genre,
                                    ),
                                  ),
                                );
                              },
                              child: Image.network(
                                data[index].poster_path,
                                fit: BoxFit.fill,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
