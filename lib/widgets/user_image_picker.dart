import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class UserImagePicker extends StatefulWidget {
  const UserImagePicker({
    super.key,
    required this.onPickImage,
  });
  final void Function(File pickedImage) onPickImage;

  @override
  State<UserImagePicker> createState() =>
      _UserImagePickerState();
}

class _UserImagePickerState extends State<UserImagePicker> {
  File? imagePath;

  void _pickedImage() async {
    final picker = ImagePicker();
    final imagePicker = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
      maxHeight: 50,
    );
    if (imagePicker != null) {
      setState(() {
        imagePath = File(imagePicker.path);
      });
      widget.onPickImage(imagePath!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: Colors.grey,
          foregroundImage: imagePath != null
              ? FileImage(imagePath!)
              : null,
        ),
        TextButton.icon(
          onPressed: () {
            _pickedImage();
          },
          icon: Icon(Icons.image),
          label: Text(
            'Add Image',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
