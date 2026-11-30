import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/widgets/common/InSync_list.dart';

class ProjectListItemBuilder {
  static List<InSyncListItem> build(
    BuildContext context,
    List<Project> projects,
  ) {
    return projects.map((project) {
      return InSyncListItem(
        title: project.name,
        subtext: project.description,
        // trailingAccessory: ListChevronAccessory(),
        trailingAccessory: Container(
          width: 2,
        ),
        spacing: 12,
        leadingAccessory: Container(
          padding: const EdgeInsets.all(2),
          child: Image.asset(
            "assets/images/logo.png",
            width: 46,
            height: 46,
          ),
        ),
      );
    }).toList();
  }
}
