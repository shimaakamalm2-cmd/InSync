import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class InSyncLogoSpinner extends StatefulWidget {

  final Color? color;

  const InSyncLogoSpinner({super.key, this.color});

  @override
  State<StatefulWidget> createState() => _InSyncLogoSpinnerState();
}

class _InSyncLogoSpinnerState extends State<InSyncLogoSpinner> with SingleTickerProviderStateMixin {

  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat(reverse: false);

  late final Animation<double> _turns = Tween<double>(begin: 0, end: 1)
      .animate(CurvedAnimation(
    parent: _spin,
    curve: const Interval(0, 1, curve: Curves.linear),
  ));

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Center(
      child: RotationTransition(
        turns: _turns,
        child: SvgPicture.asset("assets/images/logo_mono.svg", width: 50, height: 50, colorFilter: .mode(widget.color ?? Colors.grey.withAlpha(150), .srcIn), ),
      ),
    );
  }
}