import 'package:material_ui/material_ui.dart';

class LeftClipNotchedCircle extends CustomClipper<Path> {

  @override
  Path getClip(Size size) {

    Path path1 = Path();
    Path path2 = Path();
    // path.fillType = .evenOdd;
    // path.arcToPoint(.new(0, size.height), radius: .circular(10), largeArc: true);
    // path.addArc(.fromCircle(center: .new(size.width / 2, size.height / 2), radius: size.width / 2), - 3 * pi / 4, - pi);
    path1.addOval(.fromCircle(center: .new(size.width / 2, size.height / 2), radius: size.width / 2));
    path2.addOval(.fromCircle(center: .new(0 - size.width / 6, size.height / 2), radius: size.width / 1.8));

    // path.addOval(.fromLTRB(0, 0, size.width, size.height));

    return Path.combine(.difference, path1, path2);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    // TODO: implement shouldReclip
    return false;
  }
}


class TopClipNotchedCircle extends CustomClipper<Path> {

  @override
  Path getClip(Size size) {

    Path path1 = Path();
    Path path2 = Path();
    // path.fillType = .evenOdd;
    // path.arcToPoint(.new(0, size.height), radius: .circular(10), largeArc: true);
    // path.addArc(.fromCircle(center: .new(size.width / 2, size.height / 2), radius: size.width / 2), - 3 * pi / 4, - pi);
    path1.addOval(.fromCircle(center: .new(size.width / 2, size.height / 2), radius: size.width / 2));
    path2.addOval(.fromCircle(center: .new(size.width / 2, 0 - size.height / 6), radius: size.width / 1.8));

    // path.addOval(.fromLTRB(0, 0, size.width, size.height));

    return Path.combine(.difference, path1, path2);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    // TODO: implement shouldReclip
    return false;
  }
}

class TopAndLeftClipNotchedCircle extends CustomClipper<Path> {

  @override
  Path getClip(Size size) {

    Path path1 = Path();
    Path path12 = Path();
    Path path2 = Path();
    // path.fillType = .evenOdd;
    // path.arcToPoint(.new(0, size.height), radius: .circular(10), largeArc: true);
    // path.addArc(.fromCircle(center: .new(size.width / 2, size.height / 2), radius: size.width / 2), - 3 * pi / 4, - pi);
    path1.addOval(.fromCircle(center: .new(size.width / 2, size.height / 2), radius: size.width / 2));
    path12.addOval(.fromCircle(center: .new(0 - size.width / 6, size.height / 2), radius: size.width / 1.8));
    path2.addOval(.fromCircle(center: .new(size.width / 2, 0 - size.height / 6), radius: size.width / 1.8));

    // path.addOval(.fromLTRB(0, 0, size.width, size.height));

    return Path.combine(.difference, Path.combine(.difference, path1, path2), path12);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    // TODO: implement shouldReclip
    return false;
  }
}
