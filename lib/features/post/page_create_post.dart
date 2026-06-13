import 'dart:io';
import 'package:cluemap/features/post/class_post.dart';
import 'package:cluemap/features/post/page_preview_post.dart';
import 'package:flutter/material.dart';
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:cluemap/shared/image/image_picker_operations.dart';
import 'package:material_symbols_icons/symbols.dart';

class PageCreatePost extends StatefulWidget {
  final List<String>? placeIds;

  const PageCreatePost({
    super.key,
    this.placeIds,
  });

  @override
  State<PageCreatePost> createState() => _PageCreatePostState();
}

class _PageCreatePostState extends State<PageCreatePost> {
  final TextEditingController _contentController = TextEditingController();
  final List<MultiImageFile> _images = [];

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromCamera() async {
    await pickImageFromCamera(context, onPicked: (file) {
      setState(() => _images.add(file));
    });
  }

  Future<void> _pickImageFromGallery() async {
    await pickImageFromGallery(onPicked: (files) {
      setState(() => _images.addAll(files));
    });
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Symbols.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(Symbols.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromGallery();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        title: const Text(
          'New Post',
          style: TextStyle(
            color: black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Symbols.close, color: black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image list
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _images.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _images.length) {
                          return GestureDetector(
                            onTap: _showImagePicker,
                            child: Container(
                              width: 100,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: lightGray,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: gray.op30),
                              ),
                              child: const Icon(
                                Symbols.add_photo_alternate,
                                color: gray,
                                size: 32,
                              ),
                            ),
                          );
                        }

                        return Stack(
                          children: [
                            Container(
                              width: 100,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                image: DecorationImage(
                                  image: FileImage(File(_images[index].path)),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 12,
                              child: GestureDetector(
                                onTap: () => _removeImage(index),
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: black,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Symbols.close,
                                    color: white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Text input
                  TextField(
                    controller: _contentController,
                    maxLines: null,
                    decoration: const InputDecoration(
                      hintText: 'What\'s happening?',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),
            ),
          ),
          // Submit button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  final post = Post(
                    id: '',
                    userId: '',
                    postAt: DateTime.now(),
                    updateAt: DateTime.now(),
                    postType: _images.isNotEmpty ? 'image' : 'text',
                    placeIds: (widget.placeIds == null || widget.placeIds!.isEmpty) ? null : widget.placeIds,
                    ratedStar: null,
                    images: _images,
                    title: 'New Post',
                    content: _contentController.text,
                    tags: [],
                  );
                  // Android/iOS のみのため、GoRouter の `extra` シリアライズ警告を避けて route を使わずに開きます。
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => PagePreviewPost(post: post),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5DC1B9),
                  foregroundColor: white,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: const Text(
                  'NEXT',
                  style: TextStyle(
                    fontSize: 18,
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
}
