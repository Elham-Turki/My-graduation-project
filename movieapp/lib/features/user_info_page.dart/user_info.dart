import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/core/asset_manager.dart';
import 'package:movieapp/features/auth/button.dart';
import 'package:movieapp/features/auth/signup.dart';
import 'package:movieapp/features/home/home.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserInfoView extends StatefulWidget {
  const UserInfoView({super.key});

  @override
  State<UserInfoView> createState() => _UserInfoViewState();
}

class _UserInfoViewState extends State<UserInfoView> {
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  bool isLoading = false;
  final GlobalKey<FormState> key = GlobalKey<FormState>();
  @override
  void dispose() {
    _userNameController.dispose();
    _lastNameController.dispose();
    _firstNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: ModalProgressHUD(
        inAsyncCall: isLoading,
        child: Stack(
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
                ),
              ),
            ),
            Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: size.height * 0.7,
                  width: size.width,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.1),
                          Colors.black.withOpacity(0.4),
                          Colors.black.withOpacity(0.6),
                          Colors.black38,
                          Colors.black38,
                          const Color(0xff6C47DB),
                        ]),
                  ),
                  child: Form(
                    key: key,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        //logo here
                        Image.asset(
                          AppAssets.movieLogo,
                          height: 300,
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 150,
                              child: TextFields(
                                hint: "FirstName",
                                controller: _firstNameController,
                              ),
                            ),
                            SizedBox(
                              width: 150,
                              child: TextFields(
                                hint: "LastName",
                                controller: _lastNameController,
                              ),
                            ),
                          ],
                        ),

                        TextFields(
                          hint: "username",
                          controller: _userNameController,
                          isObsucre: false,
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Buttonss(
                          size: size,
                          title: 'Complete',
                          ontap: () async {
                            if (key.currentState?.validate() ?? false) {
                              setState(() {
                                isLoading = true;
                              });
                              try {
                                await Supabase.instance.client
                                    .from('users')
                                    .insert({
                                  'user_id': Supabase
                                      .instance.client.auth.currentUser!.id,
                                  'first_name': _firstNameController.text,
                                  'last_name': _lastNameController.text,
                                  'user_name': _userNameController.text,
                                });

                                Navigator.of(context).pushReplacement(
                                    CupertinoPageRoute(
                                        builder: (context) =>
                                            const HomeView()));
                              } catch (e) {
                                setState(() {
                                  isLoading = false;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        "could not sign up, error:${e.toString()} try again later"),
                                  ),
                                );
                                setState(() {
                                  isLoading = false;
                                });
                              }
                            }
                          },
                        )
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
