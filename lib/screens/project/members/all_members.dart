import 'package:flutter/material.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/model/user.dart';
import 'package:insync/widgets/common/checkbox.dart';
import 'package:insync/widgets/common/insync_list.dart';

class AllMembersContainer {
  static List<InSyncListItem> build(
    BuildContext context,
    List<UserModel> users, {
    bool showTrailingAccessory = false,
    Set<String> selectedIds = const {},
    ValueChanged<String>? onToggle,
    ValueChanged<UserModel>? onUserTap,
  }) {
    return users.map((user) {
      return InSyncListItem(
        title: user.name,
        subtext: user.email,
        spacing: 10,
        onTap: showTrailingAccessory
            ? () => onToggle?.call(user.id)
            : () => onUserTap?.call(user),
        trailingAccessory: showTrailingAccessory
            ? InSyncCheckbox(
                color: InSyncColors.primary,
                value: selectedIds.contains(user.id),
                onChanged: (_) => onToggle?.call(user.id),
              )
            : null,
        leadingAccessory: Container(
          padding: const EdgeInsets.all(2),
          child: Image.asset("assets/images/logo.png", width: 28, height: 28),
        ),
      );
    }).toList();
  }
}
