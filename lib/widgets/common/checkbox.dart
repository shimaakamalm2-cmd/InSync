import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../theme/colors.dart';

class InSyncCheckbox extends StatefulWidget {

  final bool value;
  final Function(bool value)? onChanged;
  final Color color;

  const InSyncCheckbox({super.key, required this.value, this.onChanged, this.color = InSyncColors.primary});

  @override
  State<StatefulWidget> createState() => _CheckBoxState();
}

class _CheckBoxState extends State<InSyncCheckbox> {

  late bool setValue = widget.value;

  @override
  Widget build(BuildContext context) {

    return
      InkWell(
        splashFactory: NoSplash.splashFactory,
          borderRadius: .all(.circular(80)),
          onTap: () {
            setValue = !widget.value;
            widget.onChanged?.call(setValue);
            setState(() {});
          },
          child:
          Padding(
            padding: const EdgeInsets.all(2.0),
            child: AnimatedContainer(
              // curve: Curves.easeInToLinear,
              width: 25,
              height: 25,
              decoration: BoxDecoration(
                borderRadius: .all(.circular(80)),
                border: !widget.value ? BoxBorder.all(color: Colors.grey, width: 1.4) : null,
                color: widget.value ? widget.color : null
              ),
              duration: Duration(milliseconds: 150),
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 150),
                child: widget.value ? Icon(
                  CupertinoIcons.check_mark,
                  fontWeight: .w500,
                  size: 16,
                ) : null,
              ),
            ),
          )
    );
  }
}