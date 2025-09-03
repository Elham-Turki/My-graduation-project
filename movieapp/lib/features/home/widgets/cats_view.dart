import 'package:flutter/material.dart';

class CatsVoew extends StatelessWidget {
  const CatsVoew({
    super.key,
    required this.image,
    required this.title,
    this.icon = Icons.favorite,
  });
  final String image;
  final String title;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.grey,
            ),
            height: 60,
            width: 60,
            child: image.isNotEmpty ? Image.asset(image) : Icon(icon)),
        Text(
          title,
          style: const TextStyle(color: Colors.white),
        )
      ],
    );
  }
}

class CatModel {
  final String image;
  final String title;

  CatModel({required this.image, required this.title});
}
