import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/features/auth/starter_page.dart';
import 'package:movieapp/features/home/home.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  Timer? _timer;

  @override
  void initState() {
    startTimer();
    super.initState();
  }

  startTimer() {
    _timer = Timer(const Duration(seconds: 2), _goNext);
  }

  _goNext() {
    final auth = Supabase.instance.client.auth.currentUser;

    if (auth != null) {
      Navigator.of(context).pushReplacement(
          CupertinoPageRoute(builder: (context) => const HomeView()));
    } else {
      Navigator.of(context).pushReplacement(
          CupertinoPageRoute(builder: (context) => const StarterPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Image.asset('assets/app_logo.png')),
    );
  }
}
