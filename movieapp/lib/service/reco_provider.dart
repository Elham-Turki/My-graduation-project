import 'package:flutter/material.dart';

class MovieProvider extends ChangeNotifier {
  String _selectedMovie = '';
  String _selectedGenre = '';

  String get selectedMovie => _selectedMovie;
  String get selectedGenre => _selectedGenre;

  void setSelectedMovie(String movie) {
    _selectedMovie = movie;
    notifyListeners();
  }

  void setSelectedGenre(String genre) {
    _selectedGenre = genre;
    notifyListeners();
  }

  bool get hasMovieSelected => _selectedMovie.isNotEmpty;
}
