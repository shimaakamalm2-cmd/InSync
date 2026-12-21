import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';


class DashedCircle extends StatefulWidget{
  final ValueChanged <File?>? onPicked;
  const DashedCircle({super.key, this.onPicked});

  @override
  State<DashedCircle> createState() => _DashedCircleState();
}

class _DashedCircleState extends State<DashedCircle> {
  File? _projectImage;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    final file = File(picked.path);
    setState(() {
      _projectImage = file;
    });
    widget.onPicked?.call(file);
  }
  @override
  Widget build(BuildContext context) {
    const double size = 90;
    final color = Colors.white.withValues(alpha: 0.25);

    return GestureDetector(
      onTap: _pickImage,
      child: _projectImage != null
          ? ClipOval(
              child: Image.file(_projectImage!, width: size, height: size, fit: BoxFit.cover),
            )
          : DottedBorder(
              options: CircularDottedBorderOptions(
                color: color,
                strokeWidth: 2,
                dashPattern: const [10, 13],
                padding: EdgeInsets.zero,
              ),
              child: SizedBox(
                width: size,
                height: size,
                child: Icon(Icons.add, size: 42, color: color),
              ),
            ),
    );
}
}