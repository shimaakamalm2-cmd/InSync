import 'dart:io';

import 'package:cupertino_native_better/components/button.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';


class ImageEditor extends StatefulWidget {

  final ValueChanged<File?>? onPicked;
  final VoidCallback? onRemove;
  final File? imageFile;
  final bool showRemoveButton;
  final double? width;
  final double? height;

  const ImageEditor({super.key, this.onPicked, this.onRemove, this.imageFile, this.showRemoveButton = true, this.width, this.height});

  @override
  State<ImageEditor> createState() => _ImageEditorState();
}

class _ImageEditorState extends State<ImageEditor> {
  File? _projectImage;

  String? get SFSymbolName => null;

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
  void initState() {
    _projectImage = widget.imageFile;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    const double size = 90;
    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return GestureDetector(
      onTap: _pickImage,
      child: _projectImage != null
          ? Column(
              spacing: 13,
              children: [
                DottedBorder(
                    options: CircularDottedBorderOptions(
                      color: color,
                      strokeWidth: 3,
                      dashPattern: const [10, 13],
                      padding: EdgeInsets.zero,
                    ),
                    child: Padding(
                      padding: .all(8),
                      child: ClipOval(
                        child: Image.file(_projectImage!, width: widget.width ?? size, height: widget.height ?? size, fit: BoxFit.cover),
                      ),
                    )
                ),
                NativeLiquidGlassUtils.supportsLiquidGlass && widget.showRemoveButton
                    ? CNButton(
                        label: "Remove",
                        config: .new(
                            shrinkWrap: true,
                        ),
                        onPressed: () {
                          setState(() {
                            _projectImage = null;
                            widget.onRemove?.call();
                          });
                        },
                      )
                    : widget.showRemoveButton ? FilledButton.icon(
                  // onPressed: onPressed,
                  onPressed: null,
                  label: Text("Dismiss"),
                  icon: Icon(Icons.add),
                ) : Container()
              ],
            )
          : DottedBorder(
              options: CircularDottedBorderOptions(
                color: color,
                strokeWidth: 3,
                dashPattern: const [10, 13],
                padding: EdgeInsets.zero,
              ),
              child: SizedBox(
                width: size,
                height: size,
                child: Icon(CupertinoIcons.add, size: 42, color: color),
              ),
            ),
    );
}
}