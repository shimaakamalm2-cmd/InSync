import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:insync/theme/colors.dart';

final String _defaultPlaceHolderText = "Nothing to show";
final int _defaultAlpha = 150;

class EmptyFallback extends StatelessWidget {

  late Widget? child;
  late Icon? icon;
  final double spacing;

  EmptyFallback({super.key, this.child, this.icon, this.spacing = 20}) {
    if (icon != null) icon = Icon(icon?.icon, color: Colors.grey.withAlpha(_defaultAlpha), size: icon?.size,);
    if (child is Text) {
      child = Text((child as Text).data ?? _defaultPlaceHolderText, style: TextStyle(color: Colors.grey.withAlpha(_defaultAlpha)).merge((child as Text).style), textAlign: .center);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Column(
        spacing: spacing,
        mainAxisAlignment: .center,
        children: [
          Center(
            child: ExclusionFilter(
                child: icon ?? Icon(CupertinoIcons.collections, size: 76, color: Colors.grey.withAlpha(_defaultAlpha),)
            ),
          ),
          child ?? Text(_defaultPlaceHolderText, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.withAlpha(150)))
        ],
    );
  }
}