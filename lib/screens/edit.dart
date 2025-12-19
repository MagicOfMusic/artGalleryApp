import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/galleryItemModel.dart';
import '../providers/galleryProvider.dart';
import '../providers/userProvider.dart';
import '../storageService.dart';

class EditArtworkScreen extends StatefulWidget {
  final GalleryItem item;

  const EditArtworkScreen({super.key, required this.item});

  @override
  State<EditArtworkScreen> createState() => _EditArtworkScreenState();
}

class _EditArtworkScreenState extends State<EditArtworkScreen> {
  late TextEditingController _titleController;
  late TextEditingController _artistController;
  late TextEditingController _descriptionController;
  late TextEditingController _tagController;
  final FirebaseStorageService _storageService = FirebaseStorageService();

  late List<String> _tags;
  XFile? _newImage;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item.title);
    _artistController = TextEditingController(text: widget.item.author);
    _descriptionController = TextEditingController(text: widget.item.description);
    _tagController = TextEditingController();
    _tags = List.from(widget.item.tags);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _descriptionController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _removeTag(int index) {
    setState(() {
      _tags.removeAt(index);
    });
  }

  void _addTag(String tag) {
    if (tag.trim().isNotEmpty) {
      setState(() {
        _tags.add(tag.trim());
        _tagController.clear();
      });
    }
  }

  Future<void> _pickImageFromGallery() async {
    final image = await _storageService.pickImageFromGallery();
    if (image != null) {
      setState(() {
        _newImage = image;
      });
    }
  }

  Future<void> _pickImageFromCamera() async {
    final image = await _storageService.pickImageFromCamera();
    if (image != null) {
      setState(() {
        _newImage = image;
      });
    }
  }

  Future<void> _saveArtwork() async {
    if (_titleController.text.trim().isEmpty) {
      _showError('Please enter a title');
      return;
    }

    if (_artistController.text.trim().isEmpty) {
      _showError('Please enter an artist name');
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      String? newImageUrl;

      // Якщо вибрано нове зображення, завантажуємо його
      if (_newImage != null) {
        final userId = context.read<UserProvider>().email ?? 'anonymous';
        newImageUrl = await _storageService.uploadImage(
          File(_newImage!.path),
          userId,
        );

        if (newImageUrl == null) {
          _showError('Failed to upload new image');
          setState(() {
            _isUploading = false;
          });
          return;
        }

        // Видаляємо старе зображення
        await _storageService.deleteImage(widget.item.imagePath);
      }

      // Оновлюємо твір
      final provider = context.read<GalleryProvider>();
      final success = await provider.updateItem(
        item: widget.item,
        title: _titleController.text.trim(),
        author: _artistController.text.trim(),
        description: _descriptionController.text.trim(),
        tags: _tags,
        newImageUrl: newImageUrl,
      );

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Artwork updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        _showError('Failed to update artwork');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _deleteArtwork() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1c1f26),
          title: const Text(
            'Delete Artwork',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to delete this artwork? This action cannot be undone.',
            style: TextStyle(color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() {
        _isUploading = true;
      });

      final provider = context.read<GalleryProvider>();
      final success = await provider.deleteItem(widget.item);

      if (mounted) {
        setState(() {
          _isUploading = false;
        });

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Artwork deleted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          _showError('Failed to delete artwork');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111318),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111318).withOpacity(0.8),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFE0E0E0)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Artwork',
          style: TextStyle(
            color: Color(0xFFE0E0E0),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _isUploading ? null : _deleteArtwork,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFF3c4453),
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 90),
            child: Column(
              children: [
                // Image Preview Section
                GestureDetector(
                  onTap: _pickImageFromGallery,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF3c4453),
                        width: 2,
                        style: BorderStyle.solid,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: _newImage != null
                                  ? FileImage(File(_newImage!.path))
                                  : NetworkImage(widget.item.imagePath) as ImageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          _newImage != null ? 'New image selected' : 'Current artwork image',
                          style: TextStyle(
                            color: _newImage != null ? Colors.green : Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap buttons below to change the image',
                          style: TextStyle(
                            color: const Color(0xFFE0E0E0).withOpacity(0.7),
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _pickImageFromGallery,
                              icon: const Icon(Icons.photo_library, size: 18),
                              label: const Text('Gallery'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: const Color(0xFF1c1f26),
                                side: const BorderSide(color: Color(0xFF3c4453)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            OutlinedButton.icon(
                              onPressed: _pickImageFromCamera,
                              icon: const Icon(Icons.photo_camera, size: 18),
                              label: const Text('Camera'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: const Color(0xFF1c1f26),
                                side: const BorderSide(color: Color(0xFF3c4453)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Title Field
                _buildTextField(
                  label: 'Title',
                  controller: _titleController,
                  placeholder: 'Enter the artwork title',
                ),
                const SizedBox(height: 20),

                // Artist Field
                _buildTextField(
                  label: 'Artist / Author',
                  controller: _artistController,
                  placeholder: "Enter the artist's name",
                ),
                const SizedBox(height: 20),

                // Description Field
                _buildTextField(
                  label: 'Description',
                  controller: _descriptionController,
                  placeholder: 'Add a description for the artwork',
                  maxLines: 5,
                ),
                const SizedBox(height: 20),

                // Tags Field
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Tags',
                        style: TextStyle(
                          color: Color(0xFFE0E0E0),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1c1f26),
                        border: Border.all(color: const Color(0xFF3c4453)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ..._tags.asMap().entries.map((entry) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A237E).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    entry.value,
                                    style: const TextStyle(
                                      color: Color(0xFF1A237E),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => _removeTag(entry.key),
                                    child: const Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Color(0xFF1A237E),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          SizedBox(
                            width: 160,
                            child: TextField(
                              controller: _tagController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText: 'Add a tag...',
                                hintStyle: TextStyle(color: Color(0xFF9da6b8)),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onSubmitted: _addTag,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Press Enter to add a tag',
                        style: TextStyle(
                          color: const Color(0xFFE0E0E0).withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bottom Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF111318).withOpacity(0.8),
                border: const Border(
                  top: BorderSide(color: Color(0xFF3c4453)),
                ),
              ),
              child: ElevatedButton(
                onPressed: _isUploading ? null : _saveArtwork,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: const Color(0xFF1A237E).withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isUploading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Text(
                  'Save Changes',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFFE0E0E0),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: const TextStyle(color: Color(0xFF9da6b8)),
            filled: true,
            fillColor: const Color(0xFF1c1f26),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3c4453)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3c4453)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1A237E), width: 2),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }
}