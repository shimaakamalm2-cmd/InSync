import 'dart:io';

import 'package:cupertino_native_better/components/button.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';


class DashedCircle extends StatefulWidget {

  final ValueChanged<File?>? onPicked;
  final VoidCallback? onRemove;
  const DashedCircle({super.key, this.onPicked, this.onRemove});

  @override
  State<DashedCircle> createState() => _DashedCircleState();
}

class _DashedCircleState extends State<DashedCircle> {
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
                        child: Image.file(_projectImage!, width: size, height: size, fit: BoxFit.cover),
                      ),
                    )
                ),
                NativeLiquidGlassUtils.supportsLiquidGlass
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
                    : FilledButton.icon(
                  // onPressed: onPressed,
                  onPressed: null,
                  label: Text("Dismiss"),
                  icon: Icon(Icons.add),
                )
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