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
      onTap: showTrailingAccessory ? () => onToggle?.call(user.id) :  () => onUserTap?.call(user),
      trailingAccessory: showTrailingAccessory
          ? InSyncCheckbox(
              color: InSyncColors.primary,
              value: selectedIds.contains(user.id),
              onChanged: (_) => onToggle?.call(user.id),
            )
          : null,
      leadingAccessory: Container(
        padding: const EdgeInsets.all(2),
        child: Image.asset("assets/images/logo.png", width: 46, height: 46),
      ),
    );
  }).toList();
}
}

List<UserModel> usersSample = [
  UserModel(
    id: 'user001',
    name: 'Ahmed Mohamed',
    email: 'ahmed@company.com',
    role: UserRole.orgAdmin,
    orgId: 'org001',
    depId: null,
    profileImageUrl: 'assets/images/logo.png',
  ),
  UserModel(
    id: 'user002',
    name: 'Sara Ali',
    email: 'sara@company.com',
    role: UserRole.depHead,
    orgId: 'org001',
    depId: 'dep001',
    profileImageUrl: 'assets/images/logo.png',
  ),
  UserModel(
    id: 'user003',
    name: 'Omar Hassan',
    email: 'omar@company.com',
    role: UserRole.employee,
    orgId: 'org001',
    depId: 'dep001',
    profileImageUrl: 'assets/images/logo.png',
  ),
  UserModel(
    id: 'user004',
    name: 'Mona Khaled',
    email: 'mona@company.com',
    role: UserRole.depHead,
    orgId: 'org001',
    depId: 'dep002',
    profileImageUrl: 'assets/images/logo.png',
  ),
  UserModel(
    id: 'user005',
    name: 'Shimaa Kamal',
    email: 'shimaa@company.com',
    role: UserRole.depHead,
    orgId: 'org001',
    depId: 'dep002',
    profileImageUrl: null
  ),

];
