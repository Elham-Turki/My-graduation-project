import 'package:flutter/material.dart';
import 'package:flutter_rating_stars/flutter_rating_stars.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddReviewPage extends StatefulWidget {
  const AddReviewPage({super.key, required this.movieName});
  final String movieName;
  @override
  State<AddReviewPage> createState() => _AddReviewPageState();
}

class _AddReviewPageState extends State<AddReviewPage> {
  final TextEditingController _reviewText = TextEditingController();
  bool isLoading = false;

  addReview() async {
    setState(() {
      isLoading = true;
    });

    try {
      await Supabase.instance.client.from('reviews').insert({
        'movie_name': widget.movieName,
        'user_id': Supabase.instance.client.auth.currentUser!.id,
        'review_text': _reviewText.text,
        'date_posted': "DateTime.now()",
        'rating': value,
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("$e")));
      });
    }

    setState(() {
      isLoading = false;
    });

    _reviewText.clear();
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  double value = 0.0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ModalProgressHUD(
        inAsyncCall: isLoading,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 50,
              children: [
                Row(
                  children: [
                    Text(
                      "Add rating: ",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(
                      height: 60,
                      width: 250,
                      child: RatingStars(
                        value: value,
                        onValueChanged: (v) {
                          setState(() {
                            value = v;
                          });
                        },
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
                        animationDuration: const Duration(milliseconds: 1000),
                        valueLabelPadding: const EdgeInsets.symmetric(
                            vertical: 1, horizontal: 8),
                        valueLabelMargin: const EdgeInsets.only(right: 8),
                        starOffColor: const Color(0xffe7e8ea),
                        starColor: Colors.yellow,
                      ),
                    ),
                  ],
                ),
                TextField(
                  style: const TextStyle(color: Colors.white),
                  controller: _reviewText,
                  decoration: const InputDecoration(
                    hintText: "Review text here",
                    border: OutlineInputBorder(),
                  ),
                ),
                ElevatedButton(
                    onPressed: addReview, child: const Text("post review"))
              ],
            ),
          ),
        ),
      ),
    );
  }
}
