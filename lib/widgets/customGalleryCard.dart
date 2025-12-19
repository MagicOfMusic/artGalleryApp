import 'package:flutter/material.dart';
import '../models/galleryItemModel.dart';

class GalleryCard extends StatelessWidget {
  final GalleryItem item;

  const GalleryCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              item.imagePath,
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          item.title,
          style: const TextStyle(color: Colors.white),
        ),
        Text(
          item.author,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
}
