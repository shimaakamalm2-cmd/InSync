import 'package:flutter/material.dart';
import 'package:insync/screens/home_screen.dart';
import 'package:insync/screens/invite/invite_sheet.dart';
import 'package:insync/screens/project/project_creation.dart';
import 'package:insync/screens/project/project_list.dart';
import 'package:insync/screens/ticket/my_ticket_screen.dart';
import 'package:insync/screens/ticket/ticket_creation.dart';
import 'package:insync/widgets/common/bottom_nav_bar.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/common/modal.dart';

int _selectedIndex = 0;

class StartPage extends StatefulWidget {

  final Future<SharedPreferences> prefs = SharedPreferences.getInstance();
  final List<Widget> tabs = [HomeScreen(), MyTicketScreen(), MyProjectsScreen()];

  StartPage({super.key}) {
    prefs.then((value) {
      _selectedIndex = value.getInt("tab_index") ?? _selectedIndex;
    });
  }

  @override
  State<StatefulWidget> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {

  final _navigatorKeys = List.generate(3,
        (_) => GlobalKey<NavigatorState>(),
  );

  @override
  void initState() {
    super.initState();

    widget.prefs.then((value) {
      setState(() {
        _selectedIndex = value.getInt("tab_index") ?? _selectedIndex;
      });
    });
  }

  @override
  Widget build(BuildContext context) {

    const quickActions = QuickActions();
    quickActions.initialize((String shortcutType) {
      if (shortcutType == 'invite') {
        showAdaptiveModalSheet(context, (_) => InvitePage());
      } else if (shortcutType == 'projects') {
        setState(() {
          _selectedIndex = 2;
        });
      } else if (shortcutType == 'tickets') {
        setState(() {
          _selectedIndex = 1;
        });
      }
    });

    quickActions.setShortcutItems(<ShortcutItem>[
      const ShortcutItem(
          type: 'invite',
          localizedTitle: 'Invite',
          icon: 'person_plus'
      ),
      const ShortcutItem(
        type: 'projects',
        localizedTitle: 'Projects',
        icon: 'projects',
      ),
      const ShortcutItem(
        type: 'tickets',
        localizedTitle: 'My Tickets',
        icon: 'ticket.perforated.fill',
      ),
    ]);

    void openCreateProject() {
      showAdaptiveModalSheet(context, (_) => ProjectCreationSheet());
    }

    return Scaffold(
      extendBody: true,
      //the liquid glass tab bar (ios 26+) has its own "+" menu ,
      //the fallback NavigationBar (android) does not , so the projects tab gets a button
      floatingActionButton:
          !NativeLiquidGlassUtils.supportsLiquidGlass && _selectedIndex == 2
          ? FloatingActionButton(
              onPressed: openCreateProject,
              tooltip: 'Create Project',
              child: const Icon(Icons.add),
            )
          : null,
      // TODO: Resolve Navigator issue
      // body: Navigator(
      //   pages: [
      //
      //   ],
      //   onGenerateRoute: (page) {
      //     Widget assignedPage = widget.tabs[_selectedIndex];
      //     if (page.name == 'ticket_detail') assignedPage = TicketDetailPage();
      //     return MaterialPageRoute(builder: (context) {
      //       return assignedPage;
      //     });
      //   },
      // ),
      body: IndexedStack(
        index: _selectedIndex,
        children: List.generate(3, (index) {
          return NavigatorPopHandler(
            enabled: index == _selectedIndex,
            onPopWithResult: (result) {
              _navigatorKeys[index].currentState?.pop(result);
            },
            child: Navigator(
              key: _navigatorKeys[index],
              onGenerateRoute: (settings) {
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => widget.tabs[index],
                );
              },
            ),
          );
        }),
      ),
      bottomNavigationBar: AppNavBar(
          selectedIndex: _selectedIndex,
          onTabChange: (index) {
            if (_selectedIndex == index && Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              setState(() {
                _selectedIndex = index;
              });
            }
          },
          onCreateProject: openCreateProject,
          onAddTicket: (project) {
            showAdaptiveModalSheet(
              context,
                  (_) => TicketCreationSheet(project: project),
              enableDrag: false,
            );
          }
      ),
    );
  }
}
