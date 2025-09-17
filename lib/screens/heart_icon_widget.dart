import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'favProvider.dart';

class HeartIconWidget extends StatelessWidget {
  final Map<String, dynamic> book;
  final double size;
  final Color? likedColor;
  final Color? unlikedColor;

  const HeartIconWidget({
    Key? key,
    required this.book,
    this.size = 24.0,
    this.likedColor = Colors.red,
    this.unlikedColor = Colors.white,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<FavProvider>(
      builder: (context, favProvider, child) {
        final isLiked = favProvider.isBookLiked(book);

        return GestureDetector(
          onTap: () {
            favProvider.toggleBookLike(book);
          },
          child: Container(
            padding: EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isLiked ? Icons.favorite : Icons.favorite_border,
              color: isLiked ? likedColor : unlikedColor,
              size: size,
            ),
          ),
        );
      },
    );
  }
}
