import 'package:flutter/material.dart';

class Buttonss extends StatelessWidget {
  const Buttonss({
    super.key,
    required this.size,
    required this.title,
    required this.ontap,
  });

  final Size size;
  final String title;
  final void Function() ontap;
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: Size(size.width * 0.8, 60),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: Color(0xffb8b8b8),
        ),
        onPressed: ontap,
        child: Text(
          title,
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
        ));
  }
}
