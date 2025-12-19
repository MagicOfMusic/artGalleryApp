import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'models/galleryItemModel.dart';

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      return null;
    }
  }

  Future<XFile?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      return null;
    }
  }

  Future<String?> uploadImage(File imageFile, String userId) async {
    try {
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${userId}.jpg';
      final Reference storageRef = _storage
          .ref()
          .child('artworks')
          .child(userId)
          .child(fileName);

      final UploadTask uploadTask = storageRef.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;

      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      return null;
    }
  }

  Future<bool> deleteImage(String imageUrl) async {
    try {
      final Reference storageRef = _storage.refFromURL(imageUrl);
      await storageRef.delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<String?> addArtwork({
    required String userId,
    required String imageUrl,
    required String title,
    required String author,
    required String description,
    required List<String> tags,
  }) async {
    try {
      final docRef = await _firestore.collection('artworks').add({
        'userId': userId,
        'title': title,
        'author': author,
        'description': description,
        'imageUrl': imageUrl,
        'tags': tags,
      });
      return docRef.id;
    } catch (e) {
      return null;
    }
  }

  Future<List<GalleryItem>> getUserArtworks(String userId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('artworks')
          .where('userId', isEqualTo: userId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return GalleryItem.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> updateArtwork({
    required String artworkId,
    required String title,
    required String author,
    required String description,
    required List<String> tags,
    String? newImageUrl,
  }) async {
    try {
      final Map<String, dynamic> updates = {
        'title': title,
        'author': author,
        'description': description,
        'tags': tags,
      };

      if (newImageUrl != null) {
        updates['imageUrl'] = newImageUrl;
      }

      await _firestore.collection('artworks').doc(artworkId).update(updates);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteArtwork(String artworkId, String imageUrl) async {
    try {
      await deleteImage(imageUrl);
      await _firestore.collection('artworks').doc(artworkId).delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  Stream<List<GalleryItem>> streamUserArtworks(String userId) {
    return _firestore
        .collection('artworks')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return GalleryItem.fromMap(data, doc.id);
      }).toList();
    });
  }
}
