import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/core/asset_manager.dart';
import 'package:movieapp/features/auth/button.dart';
import 'package:movieapp/features/auth/sign_in_page.dart';
import 'package:movieapp/features/auth/signup.dart';

class StarterPage extends StatelessWidget {
  const StarterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          Container(
            height: size.height,
            width: size.width,
            decoration: const BoxDecoration(
                image: DecorationImage(
                    image: AssetImage(AppAssets.splashback),
                    fit: BoxFit.cover)),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 5,
                sigmaY: 5,
              ),
              child: Container(
                color: Colors.black.withOpacity(0.2),
                child: const Text(""),
              ),
            ),
          ),
          Positioned(
              top: 150,
              left: 0,
              right: 0,
              child: Image.asset(
                'assets/app_logo.png',
                height: 350,
              )),
          Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: size.height * 0.4,
                width: size.width,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.1),
                        Colors.black.withOpacity(0.4),
                        Colors.black.withOpacity(0.6),
                        Colors.black,
                        Colors.black
                      ]),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Buttonss(
                      size: size,
                      title: 'Sign in',
                      ontap: () {
                        Navigator.of(context).push(CupertinoPageRoute(
                            builder: (context) => SignInView()));
                      },
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 10,
                      children: [
                        SizedBox(
                          width: 150,
                          child: Divider(
                            color: Colors.grey.shade300,
                          ),
                        ),
                        Text(
                          "OR",
                          style: TextStyle(color: Colors.grey.shade300),
                        ),
                        SizedBox(
                          width: 150,
                          child: Divider(
                            color: Colors.grey.shade300,
                          ),
                        )
                      ],
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Buttonss(
                      size: size,
                      title: 'Sign up',
                      ontap: () {
                        Navigator.of(context).push(CupertinoPageRoute(
                            builder: (context) => const SignupView()));
                      },
                    )
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
