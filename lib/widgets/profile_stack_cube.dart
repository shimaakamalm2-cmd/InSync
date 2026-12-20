import 'package:flutter/material.dart';
import 'package:insync/widget_lib/notched_circle.dart';

// Artificially limited to 4 profiles, adding more to the array will display a counter bubble at the end of the stack instead

class ProfileStackCube extends StatelessWidget {

  final List<Widget> children;

  const ProfileStackCube({super.key, required this.children});

  @override
  Widget build(BuildContext context) {

    int mapCounter = -1;

    return SizedBox(
        height: 77,
        width: 77,
        child:
        Stack(
          clipBehavior: .hardEdge,
          children: [
            ...children.sublist(0, 5).map((toElement) {
              mapCounter++;

              switch (mapCounter) {
                case 0:
                  return ConstrainedBox(
                    constraints: .expand(width: 45, height: 45),
                    child: ClipOval(
                      clipBehavior: .hardEdge,
                      child: children[mapCounter],
                    ),
                  );
                case 1:
                  return Positioned.directional(
                    textDirection: .ltr,
                    start: 32.0,
                    child: ConstrainedBox(
                      constraints: .expand(width: 45, height: 45),
                      child: ClipPath(
                        clipper: LeftClipNotchedCircle(),
                        clipBehavior: .hardEdge,
                        child: children[mapCounter],
                      ),
                    ),
                  );
                case 2:
                  return Positioned.directional(
                    textDirection: .ltr,
                    top: 32,
                    child: ConstrainedBox(
                      constraints: .expand(width: 45, height: 45),
                      child: ClipPath(
                        clipper: TopClipNotchedCircle(),
                        clipBehavior: .hardEdge,
                        child: children[mapCounter],
                      ),
                    ),
                  );
                case 3:
                  return Positioned.directional(
                    textDirection: .ltr,
                    start: 32,
                    top: 32,
                    child: ConstrainedBox(
                      constraints: .expand(width: 45, height: 45),
                      child: ClipPath(
                        clipper: TopAndLeftClipNotchedCircle(),
                        clipBehavior: .hardEdge,
                        child: children[mapCounter],
                      ),
                    ),
                  );
                default:
                  return Container();
              }
            })
          ],
        )
    );
  }
}