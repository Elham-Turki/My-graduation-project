import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/core/asset_manager.dart';
import 'package:movieapp/features/add%20review_page.dart/add_review_page.dart';
import 'package:flutter_rating_stars/flutter_rating_stars.dart';
import 'package:movieapp/features/see_on_map.dart/see_on_map_view.dart';
import 'package:movieapp/service/reco_provider.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MoviesDetailsView extends StatefulWidget {
  const MoviesDetailsView(
      {super.key,
      required this.image,
      required this.title,
      required this.rating,
      required this.movieOverview,
      required this.releaseDate,
      required this.language,
      required this.movieId,
      required this.movies,
      required this.genre});
  final String image;
  final String title;
  final double rating;
  final String movieOverview;
  final String releaseDate;
  final String language;
  final int movieId;
  final String genre;
  final dynamic movies;

  @override
  State<MoviesDetailsView> createState() => _MoviesDetailsViewState();
}

class _MoviesDetailsViewState extends State<MoviesDetailsView> {
  List reviews = [];
  double avarageRating = 0;
  fetchReviews() async {
    final supa = Supabase.instance.client;
    double sum = 0;

    try {
      final reviewsResponse =
          await supa.from('reviews').select().eq('movie_name', widget.title);

      final reviewsData = reviewsResponse as List<dynamic>;

      for (var review in reviewsData) {
        final userId = review['user_id'];

        final userResponse = await supa
            .from('users')
            .select('first_name, last_name')
            .eq('user_id', userId)
            .single();

        final userData = userResponse;
        final fullName = '${userData['first_name']} ${userData['last_name']}';

        sum += review['rating'];
        review['user_name'] = fullName;
      }

      if (reviewsData.isNotEmpty) {
        avarageRating = sum / reviewsData.length;
      } else {
        avarageRating = 0.0;
      }

      setState(() {
        reviews = reviewsData;
      });
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  void initState() {
    fetchReviews();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<MovieProvider>(context, listen: false)
        .setSelectedGenre(widget.genre);
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Image.network(
                widget.image,
                height: 470,
                scale: 0.9,
                fit: BoxFit.fill,
              )),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: MediaQuery.sizeOf(context).height * 0.7,
              decoration: const BoxDecoration(
                color: Colors.black,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                      top: -30,
                      left: 0,
                      right: 0,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => SeeOnMapView(
                                movie_id: widget.movieId,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          height: 80,
                          width: 80,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xff7e4c7c),
                          ),
                          child: Center(
                            child: Image.asset("assets/cinema_logo.png"),
                          ),
                        ),
                      )),
                  Positioned(
                    top: 70,
                    left: 0,
                    right: 0,
                    child: SizedBox(
                      height: 500,
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Text(
                              widget.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(
                              height: 60,
                              width: 250,
                              child: RatingStars(
                                value: avarageRating,
                                onValueChanged: (v) {},
                                starBuilder: (index, color) => Icon(
                                  Icons.star,
                                  color: color,
                                ),
                                starCount: 5,
                                starSize: 20,
                                valueLabelColor: const Color(0xff9b9b9b),
                                valueLabelTextStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w400,
                                    fontStyle: FontStyle.normal,
                                    fontSize: 12.0),
                                valueLabelRadius: 10,
                                maxValue: 5,
                                starSpacing: 2,
                                maxValueVisibility: true,
                                valueLabelVisibility: true,
                                animationDuration:
                                    const Duration(milliseconds: 1000),
                                valueLabelPadding: const EdgeInsets.symmetric(
                                    vertical: 1, horizontal: 8),
                                valueLabelMargin:
                                    const EdgeInsets.only(right: 8),
                                starOffColor: const Color(0xffe7e8ea),
                                starColor: Colors.yellow,
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  "release date: ",
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  widget.releaseDate,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                const Text(
                                  "  Lang: ",
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  widget.language,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 40,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Overview",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                InkWell(
                                  onTap: () async {
                                    final userId = Supabase
                                        .instance.client.auth.currentUser!.id;
                                    final movieName = widget.title;

                                    // Check if the movie is already favorited by this user
                                    final existingFavoriteResponse =
                                        await Supabase.instance.client
                                            .from('favorites')
                                            .select()
                                            .eq('user_id', userId)
                                            .eq('movie_name', movieName);

                                    if (existingFavoriteResponse.isEmpty) {
                                      // Movie is not yet favorited, so we insert it
                                      try {
                                        await Supabase.instance.client
                                            .from('favorites')
                                            .insert({
                                          'user_id': userId,
                                          'movie_name': movieName,
                                          'poster_path': widget.image,
                                        });
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Movie added to favorites!')),
                                        );
                                      } catch (e) {
                                        // Handle error if the insertion fails
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Failed to add movie to favorites!')),
                                        );
                                      }
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'This movie is already in your favorites.')),
                                      );
                                    }
                                  },
                                  child: Icon(
                                    Icons.favorite_border_outlined,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Text(
                              widget.movieOverview,
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(
                              height: 70,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Review",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                          CupertinoPageRoute(
                                              builder: (context) =>
                                                  AddReviewPage(
                                                      movieName:
                                                          widget.title)));
                                    },
                                    icon: const Icon(Icons.add))
                              ],
                            ),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: reviews.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(children: [
                                    const CircleAvatar(
                                      backgroundImage: AssetImage(
                                        AppAssets.movieLogo,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 20,
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          reviews[index]['user_name'],
                                          style: TextStyle(
                                              color: Colors.grey.shade200),
                                        ),
                                        SizedBox(
                                          height: 50,
                                          child: RatingStars(
                                            value: reviews[index]['rating'],
                                            onValueChanged: (v) {},
                                            starBuilder: (index, color) => Icon(
                                              Icons.star,
                                              color: color,
                                            ),
                                            maxValueVisibility: false,
                                            valueLabelVisibility: false,
                                            starCount: 5,
                                            starOffColor:
                                                const Color(0xffe7e8ea),
                                            starColor: Colors.yellow,
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 5,
                                        ),
                                        Text(
                                          reviews[index]['review_text'],
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ]),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
