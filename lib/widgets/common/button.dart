import 'package:cupertino_native_better/components/button.dart';
import 'package:flutter/material.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

import '../../theme/colors.dart';

enum ActionButtonStyle { primary, secondary }
enum ActionButtonSize { normal, expanded }

class ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ActionButtonStyle style;
  final Color? color;
  final bool disabled;

  /// 60 on the Onboarding screen, 45 everywhere else.
  final ActionButtonSize size;

  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = ActionButtonStyle.primary,
    this.color,
    this.disabled = false,
    this.size = .normal,
  });

  @override
  Widget build(BuildContext context) {

    return NativeLiquidGlassUtils.supportsLiquidGlass ?
    CNButton(
        enabled: !disabled,
        label: label,
        tint: color,
        onPressed: onPressed,
        config:
            .new(
                minHeight: size == .expanded ? 60 : 45,
                style: style == .primary ? .prominentGlass : .clearGlass,
                labelFontWeight: .bold,
                labelFontSize: size == .expanded ? 18 : 16,
                labelColor: style == .secondary ? InSyncColors.white : null
            )
    ) :

    Row(
      children: [
        Expanded(
            child:
              M3EButton(
                enabled: !disabled,
                onPressed: onPressed,
                size: .md,
                decoration:
                M3EButtonDecoration(
                    backgroundColor: style == .primary ? .all(color ?? InSyncColors.primary) : .all(InSyncColors.contenderSecondary)
                ),
                child: Text(label, style: .new(fontSize: size == .expanded ? 18: 16, fontWeight: .bold, fontFamily: "Inter"),),
              )
        )
      ],
    );
  }
}