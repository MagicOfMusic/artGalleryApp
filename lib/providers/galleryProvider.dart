import 'package:flutter/material.dart';
import '../models/galleryItemModel.dart';
import '../storageService.dart';

enum GalleryStatus { idle, loading, loaded, error }

class GalleryProvider extends ChangeNotifier {
  final FirebaseStorageService _storageService = FirebaseStorageService();

  List<GalleryItem> _allItems = [];
  List<GalleryItem> _items = [];

  GalleryStatus status = GalleryStatus.idle;
  String? error;

  List<GalleryItem> get items => _items;

  Future<void> refreshGallery(String userId) async {
    status = GalleryStatus.loading;
    notifyListeners();


    try {
      _allItems = await _storageService.getUserArtworks(userId);
      _items = List.from(_allItems);
      status = GalleryStatus.loaded;
    } catch (e) {
      status = GalleryStatus.error;
      error = e.toString();
    }


    notifyListeners();
  }

  void search(String query) {
    if (query.isEmpty) {
      _items = List.from(_allItems);
    } else {
      _items = _allItems.where((item) {
        final titleMatch = item.title.toLowerCase().contains(query.toLowerCase());
        final authorMatch = item.author.toLowerCase().contains(query.toLowerCase());
        final tagsMatch = item.tags.any(
              (tag) => tag.toLowerCase().contains(query.toLowerCase()),
        );
        return titleMatch || authorMatch || tagsMatch;
      }).toList();
    }
    notifyListeners();
  }

  Future<bool> updateItem({
    required GalleryItem item,
    required String title,
    required String author,
    required String description,
    required List<String> tags,
    String? newImageUrl,
  }) async {
    try {
      final success = await _storageService.updateArtwork(
        artworkId: item.id!,
        title: title,
        author: author,
        description: description,
        tags: tags,
        newImageUrl: newImageUrl,
      );

      if (success) {
        final index = _items.indexWhere((i) => i.id == item.id);
        if (index != -1) {
          _items[index] = item.copyWith(
            title: title,
            author: author,
            description: description,
            tags: tags,
            imagePath: newImageUrl ?? item.imagePath,
          );

          final allIndex = _allItems.indexWhere((i) => i.id == item.id);
          if (allIndex != -1) {
            _allItems[allIndex] = _items[index];
          }
          notifyListeners();
        }
      }

      return success;
    } catch (e) {
      error = e.toString();
      return false;
    }
  }

  Future<bool> addItem({
    required String userId,
    required String imageUrl,
    required String title,
    required String author,
    required String description,
    required List<String> tags,
  }) async {
    try {
      final artworkId = await _storageService.addArtwork(
        userId: userId,
        imageUrl: imageUrl,
        title: title,
        author: author,
        description: description,
        tags: tags,
      );

      if (artworkId != null) {
        final newItem = GalleryItem(
          id: artworkId,
          imagePath: imageUrl,
          title: title,
          author: author,
          description: description,
          tags: tags,
        );

        _allItems.insert(0, newItem);
        _items.insert(0, newItem);
        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      error = e.toString();
      return false;
    }
  }

  Future<bool> deleteItem(GalleryItem item) async {
    try {
      final success = await _storageService.deleteArtwork(
        item.id!,
        item.imagePath,
      );

      if (success) {
        _allItems.removeWhere((i) => i.id == item.id);
        _items.removeWhere((i) => i.id == item.id);
        notifyListeners();
      }

      return success;
    } catch (e) {
      error = e.toString();
      return false;
    }
  }

  void clearGallery() {
    _allItems.clear();
    _items.clear();
    status = GalleryStatus.idle;
    error = null;
    notifyListeners();
  }
}