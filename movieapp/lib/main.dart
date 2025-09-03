import 'package:flutter/material.dart';
import 'package:movieapp/features/splash.dart';
import 'package:movieapp/service/reco_provider.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
      url: "https://glidnfwugffgxqxhhnck.supabase.co",
      anonKey:
          "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdsaWRuZnd1Z2ZmZ3hxeGhobmNrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MzQ0NTY4NjgsImV4cCI6MjA1MDAzMjg2OH0.ajNIj96G8QjRUy3iJblp5k_7hh6LqDokOS1dl-1W7LI");
  runApp(
    ChangeNotifierProvider(
      create: (context) => MovieProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark().copyWith(
          textTheme: GoogleFonts.poppinsTextTheme(),
          scaffoldBackgroundColor: Color(0xff45407a)),
      debugShowCheckedModeBanner: false,
      home: const SplashView(),
    );
  }
}

class Movie {
  final String title;
  final String genres;
  final String imageUrl;

  Movie({required this.title, required this.genres, required this.imageUrl});
}
