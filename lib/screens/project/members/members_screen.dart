import 'package:cupertino_native_better/components/popup_menu_button.dart';
import 'package:cupertino_native_better/style/sf_symbol.dart';
import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/screens/project/members/add_member.dart';
import 'package:insync/screens/project/members/all_members.dart';
import 'package:insync/screens/project/members/member_preview.dart';
import 'package:insync/screens/project/members/top_contributors.dart';
import 'package:insync/screens/ticket/edit_ticket.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/modal.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          // light background ting
          Positioned.fill(
            child: FutureBuilder(
              future: ColorScheme.fromImageProvider(
                provider: Image.asset('assets/images/logo.png').image,
                brightness: .dark,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          snapshot.data!.primary,
                          Theme.of(context).scaffoldBackgroundColor,
                        ],
                        center: .center,
                        radius: 0.8,
                      ),
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              centerTitle: false,
              backgroundColor: Colors.transparent,
              title: Text(
                "Members",
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              actions: [_openEditList(context), const SizedBox(width: 15)],
            ),
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TopContributors(users: usersSample),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      "All Members",
                      style: .new(
                        fontWeight: .bold,
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),

                  InSyncList(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    items: AllMembersContainer.build(
                      context,
                      usersSample,
                      onUserTap: (user) {
                        showAdaptiveModalSheet(
                          context,
                          (context) => MemberPreviewSheet(user: user),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final debugProject = Project(
  'proj001',
  'self love',
  'A personal project ',
  'i have no idea but u can say but all i can say is that i want this to end soon and luckly this is the closing project phase , i cant wait to be done and see my sister and my family and have fun ',
  DateTime.now(),
  40,
);

final debugTicket = Ticket(
  'debug001',
  debugProject, // replace with any Project you can construct
  Priority.high,
  'Feed the cats and find the food they like ',
  'i have no idea but u can say but all i can say is that i want this to end soon and luckly this is the closing project phase , i cant wait to be done and see my sister and my family and have fun ',
  DateTime.now().add(const Duration(days: 7)),
  DateTime.now(),
  DateTime.now(),
  usersSample[0],
  [usersSample[1]],
  false,
);

Widget _openEditList(BuildContext context) {
  const items = ['Debug button', 'Add member'];

  if (NativeLiquidGlassUtils.supportsLiquidGlass) {
    return CNPopupMenuButton.icon(
      size: 40,
      buttonStyle: .clearGlass,
      buttonIcon: CNSymbol('pencil', size: 13),
      items: [for (final label in items) CNPopupMenuItem(label: label)],
      onSelected: (index) {
        switch (items[index]) {
          case 'Add member':
            debugPrint('Navigating to Add Member screen');
            showAdaptiveModalSheet(
              context,
              (context) => const AddMemberSheet(),
            );
          case 'Debug button':
            showAdaptiveModalSheet(
              context,
              (context) => EditTicketSheet(
                ticket: debugTicket,
                onSave: (t) =>
                    debugPrint('Saved: ${t.title} / ${t.priorityText}'),
                onRemove: () => debugPrint('Removed'),
              ),
            );
            break;
        }
      },
    );
  }

  return PopupMenuButton<String>(
    icon: const Icon(Icons.edit_outlined),
    color: const Color(0xFF1C1C1E),

    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
    ),
    onSelected: (value) {
      if (value == 'Add member') {
        debugPrint('Navigating to Add Member screen');
        showAdaptiveModalSheet(context, (context) => const AddMemberSheet());
      } else if (value == 'Edit members') {
        // Navigate to Edit Members screen
      }
    },

    itemBuilder: (context) => [
      for (final label in items)
        PopupMenuItem<String>(
          value: label,
          child: Text(label, style: const TextStyle(color: Colors.white)),
        ),
    ],
  );
}
