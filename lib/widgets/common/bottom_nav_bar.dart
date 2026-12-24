import 'package:cupertino_native_better/components/popup_menu_button.dart';
import 'package:cupertino_native_better/components/tab_bar.dart';
import 'package:cupertino_native_better/style/sf_symbol.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/services/project_service.dart';
import 'package:insync/services/user_service.dart';
import 'package:intelligence/intelligence.dart';
import 'package:intelligence/model/representable.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

//GENERATED
// used as fallback if liquidglassbar is not supported (if not ios 27+)
// update: now automatically adjusts between tab bars according to the OS and version
class AppNavBar extends StatefulWidget {

  int selectedIndex;
  Function(int index) onTabChange;
  final VoidCallback? onCreateProject;
  final Function(Project)? onAddTicket;

  AppNavBar({
    super.key,
    this.selectedIndex = 0,
    required this.onTabChange,
    this.onCreateProject,
    this.onAddTicket
  });

  @override
  State<AppNavBar> createState() => _AppNavBarState();
}

class _AppNavBarState extends State<AppNavBar> {

  final _intelligencePlugin = Intelligence();

  late final List<CNPopupMenuItem> projectEntries = [];
  late List<Project> projects = [];

  ProjectService projectService = ProjectService();
  UserService userService = UserService();
  bool createTicketEnabled = false;

  @override
  void dispose() {
    super.dispose();
    ProjectService.projectsChanged.removeListener(_loadProjects);
  }

  @override
  void initState() {
    super.initState();
    _loadProjects();
    ProjectService.projectsChanged.addListener(_loadProjects);
  }

  void _loadProjects() {
    userService.getUserbyId(FirebaseAuth.instance.currentUser!.uid).then((user) {

      // projectService.getProjectsListener(user.orgId).then((stream) {
      //   stream.listen((event) {
      //
      //     for (var document in event.docChanges) {
      //
      //       DocumentSnapshot<Map<String, dynamic>> data = document.doc;
      //
      //       if (document.type == .added) {
      //
      //         projects.add(Project.fromMap(data.data()!, data.id));
      //         projectEntries.add(
      //           CNPopupMenuItem(label: document.doc.get('name')),
      //         );
      //       } else if (document.type == .removed) {
      //         projectEntries.removeWhere((item) => item.label == document.doc.get('name'));
      //         projects.removeWhere((project) => project.projId == document.doc.id);
      //       }
      //     }
      //     setState(() {});
      //   });
      // });

      projectService.getProjectsForUser(user).then((projects) async {

        await _intelligencePlugin.populate(projects.map((project) => Representable(representation: project.name, id: project.projId)).toList());

        this.projects = projects;
        projectEntries.clear();
        for (var project in projects) {
          if (kDebugMode) print(project.name);
          projectEntries.add(CNPopupMenuItem(
              label: project.name
          ));
          setState(() {
            createTicketEnabled = true;
          });
        }
      }).onError((error, stackTrace) {
        print(error);
        print(stackTrace);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // LiquidGlassTabBar(
    //   items: const [
    //     LiquidGlassTabItem(
    //       label: 'Home',
    //       icon: NativeLiquidGlassIcon.sfSymbol('house'),
    //     ),
    //     LiquidGlassTabItem(
    //       label: 'Ticket',
    //       icon: NativeLiquidGlassIcon.sfSymbol('ticket'),
    //     ),
    //     LiquidGlassTabItem(
    //       label: 'Projects',
    //       icon: NativeLiquidGlassIcon.sfSymbol('app.shadow'),
    //     ),
    //   ],
    //   currentIndex: widget.selectedIndex,
    //   onTabSelected: (int index) {
    //
    //     widget.onTabChange(index);
    //   },
    //   iosActionButton: .new(
    //     label: 'New',
    //     icon: NativeLiquidGlassIcon.sfSymbol('plus'),
    //     iconSize: 19,
    //     selectedItemColor:
    //     Theme.of(context).colorScheme.primary,
    //   ),
    //   selectedItemColor:
    //   Theme.of(context).colorScheme.primary,
    // );

    return NativeLiquidGlassUtils.supportsLiquidGlass
        ? CNTabBar(
          items: [
            CNTabBarItem(label: 'Home',
              icon: CNSymbol('house.fill'),
              // imageAsset: CNImageAsset('assets/images/logo_mono.svg', size: 10)
            ),
            CNTabBarItem(
              label: 'Ticket',
              icon: CNSymbol('ticket.perforated.fill'),
              // imageAsset: CNImageAsset('assets/images/ticket.svg')
            ),
            CNTabBarItem(label: 'Projects', icon: CNSymbol('app.shadow')),
            CNTabBarItem(
              icon: CNSymbol('plus'),
              menuItems: [
                // CNPopupMenuItem(
                //   label: 'Create Ticket',
                //   icon: CNSymbol('ticket.perforated.fill', size: 18),
                //   // customIcon: TicketIcon.ticket,
                // ),
                CNPopupMenuSubmenu(
                    label: 'Create Ticket',
                    icon: CNSymbol('ticket.perforated.fill', size: 18),
                    enabled: projectEntries.isNotEmpty,
                    items: projectEntries
                ),
                CNPopupMenuItem(
                  label: 'Create Project',
                  icon: CNSymbol('app.shadow', size: 18),
                ),
              ],

            ),
          ],
          currentIndex: widget.selectedIndex,
          onTap: (index) {
            widget.onTabChange(index);
          },
          onMenuSelected: (index, path) {
            if (path.isEmpty) return;
            switch (path.first) {
              case 0:
                widget.onAddTicket?.call(projects[projectEntries.length - index]);
              case 1:
                widget.onCreateProject?.call();
            }
          },
          autoHideOnPageTransition: false,
          autoHideOnModal: true,
          splitSpacing: 25,
          iconSize: 16,
          split: true,
        )
        : NavigationBar(
            selectedIndex: widget.selectedIndex,
            onDestinationSelected: (int index) {
              widget.onTabChange(index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.airplane_ticket_rounded),
                label: 'My Tickets',
              ),
              NavigationDestination(
                icon: Icon(Icons.search_rounded),
                label: 'Projects',
              ),
            ],
          );
  }
}
