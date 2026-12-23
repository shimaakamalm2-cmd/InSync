import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';

class PlaceholderIcon extends StatelessWidget {
  final double width;
  final double height;
  final double strokeWidth;

  const PlaceholderIcon({super.key, this.width = 28, this.height = 28, this.strokeWidth = 3});

  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      options: CircularDottedBorderOptions(
        color: Theme.of(context).colorScheme.onSurface,
        strokeWidth: strokeWidth,
        dashPattern: [13, 11],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: SizedBox(width: width, height: height),
      ),
    );
  }
}
