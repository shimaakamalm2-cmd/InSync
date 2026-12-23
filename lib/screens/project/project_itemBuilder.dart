import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/screens/project/project_detail.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/placeholder_icon.dart';

class ProjectListItemBuilder {

  static List<InSyncListItem> build(
    BuildContext context,
    List<Project> projects,
  ) {
    return projects.map((project) {
      return InSyncListItem(
        title: project.name,
        subtext: project.description,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ProjectDetail(project: project,))
          );
        },
        trailingAccessory: ListChevronAccessory(),
        spacing: 12,
        leadingAccessory: Container(
          padding: const EdgeInsets.all(2),
          child: ClipOval(
          child: project.imageUrl != null
              ? Image.network(
                  project.imageUrl!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                )
              : PlaceholderIcon(
                width: 37,
                height: 37,
                strokeWidth: 8,
              )
        ),
        )
        );
    }).toList();
  }
}
