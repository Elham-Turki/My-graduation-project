import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/features/auth/starter_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  // TODO: implement preferredSize
  Size get preferredSize => const Size.fromHeight(56);
}

class _CustomAppBarState extends State<CustomAppBar> {
  Future<dynamic> getUserInfo() async {
    return await Supabase.instance.client
        .from('users')
        .select('user_name')
        .eq('user_id', Supabase.instance.client.auth.currentUser!.id)
        .single();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SafeArea(
            child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  const Text("Hello ",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: Colors.white)),
                  FutureBuilder<dynamic>(
                      future: getUserInfo(),
                      builder: (context, snapshot) {
                        return Text(
                            snapshot.data != null
                                ? snapshot.data['user_name'].toString()
                                : "error",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                                color: Colors.white));
                      }),
                ],
              ),
              const Text(
                "Check for latest additions",
                style: TextStyle(color: Colors.white),
              )
            ],
          ),
        )),
        SafeArea(
            child: Padding(
          padding: EdgeInsets.only(right: 8.0),
          child: InkWell(
              onTap: () {
                Navigator.of(context).pushReplacement(
                    CupertinoPageRoute(builder: (context) => StarterPage()));
              },
              child: Icon(Icons.logout)),
        ))
      ],
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => const Size.fromHeight(56.0);
}
