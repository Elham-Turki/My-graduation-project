import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late Future<List<dynamic>> favoriteMoviesFuture;

  /// Fetches the favorite movies of the user from the Supabase database.
  Future<List<dynamic>> getUserFavoriteMovies() async {
    final userId = Supabase.instance.client.auth.currentUser!.id;

    final response = await Supabase.instance.client
        .from('favorites')
        .select()
        .eq('user_id', userId);

    // Ensure the response is properly typed
    return response;
  }

  @override
  void initState() {
    super.initState();
    favoriteMoviesFuture = getUserFavoriteMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: FutureBuilder<List<dynamic>>(
        future: favoriteMoviesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No favorites found.',
                  style: TextStyle(color: Colors.white)),
            );
          } else {
            final favoriteMovies = snapshot.data!;
            return ListView.builder(
              itemCount: favoriteMovies.length,
              itemBuilder: (context, index) {
                final movie = favoriteMovies[index];

                return ListTile(
                  title: Text(movie['movie_name'] ?? 'No title'),
                  leading: movie['poster_path'] != null
                      ? Image.network(
                          movie['poster_path'],
                          height: 200,
                        )
                      : null,
                );
              },
            );
          }
        },
      ),
    );
  }
}
