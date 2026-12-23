import "package:cupertino_native_better/components/popup_menu_button.dart";
import "package:cupertino_native_better/style/sf_symbol.dart";
import "package:cupertino_ui/cupertino_ui.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:insync/model/project.dart";
import "package:insync/model/ticket.dart";
import "package:insync/model/user.dart";
import "package:insync/screens/fallbacks/empty_fallback.dart";
import "package:insync/screens/fallbacks/load_error_fallback.dart";
import "package:insync/services/ticket_service.dart";
import "package:insync/services/user_service.dart";
import "package:insync/widgets/common/app_bar.dart";
import "package:insync/widgets/common/insync_list.dart";
import "package:insync/widgets/common/insync_logo_spinner.dart";
import "package:insync/widgets/tickets/sorting_tickets.dart";
import "package:insync/widgets/tickets/buildSection.dart";
import "package:insync/widgets/calendar_carousel.dart";
import "package:insync/widgets/tickets/ticket_Builder.dart";
import 'package:native_liquid_glass/native_liquid_glass.dart';
import "package:uuid/uuid.dart";

class MyTicketScreen extends StatefulWidget {
  const MyTicketScreen({super.key});

  @override
  State<MyTicketScreen> createState() => _MyTicketScreenState();
}

String sortLabel = 'Alphabetically';
//int _selectedCalIndex = 0;

class _MyTicketScreenState extends State<MyTicketScreen> {
  DateTime? _selectedDate; // null = show all
  int _selectedCalIndex = -1;

  final UserService _userService = UserService();
  final TicketService _ticketService = TicketService();

  late Future<List<Ticket>> _tickets = _load();

  @override
  void initState() {
    super.initState();
    TicketService.ticketsChanged.addListener(_reload);
  }

  @override
  void dispose() {
    TicketService.ticketsChanged.removeListener(_reload);
    super.dispose();
  }

  Future<List<Ticket>> _load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return []; //not logged in yet , nothing to load
    final user = await _userService.getUserbyId(uid);
    return _ticketService.getMyTickets(user.orgId, uid);
  }

  Future<void> _reload() async {
    final next = _load();
    setState(() {
      _tickets = next;
    });
    try {
      await next;
    } catch (_) {
      //the FutureBuilder shows the error
    }
  }

  Widget _buildFilterMenu(BuildContext context) {
    return NativeLiquidGlassUtils.supportsLiquidGlass
        ? CNPopupMenuButton.icon(
            size: 30,
            buttonStyle: .clearGlass,
            buttonIcon: CNSymbol(
              sortLabel == 'Alphabetically'
                  ? 'line.3.horizontal.decrease'
                  : 'line.3.horizontal.decrease.circle.fill',
              size: sortLabel == 'Alphabetically' ? 13 : 15,
              mode: .monochrome,
            ),
            items: [
              CNPopupMenuItem(
                label: 'By priority',
                checked: sortLabel == 'By priority',
              ),
              CNPopupMenuItem(
                label: 'Alphabetically',
                checked: sortLabel == 'Alphabetically',
              ),
              CNPopupMenuItem(
                label: 'By project',
                checked: sortLabel == 'By project',
              ),
            ],
            onSelected: (id) {
              setState(() {
                switch (id) {
                  case 0:
                    sortLabel = 'By priority';
                    break;
                  case 1:
                    sortLabel = 'Alphabetically';
                    break;
                  case 2:
                    sortLabel = 'By project';
                    break;
                }
              });
            },
          )
        //fall back section if not ios
        : PopupMenuButton<String>(
            onSelected: (String value) {
              setState(() {
                sortLabel = value;
              });
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'By priority',
                child: Text('Priority'),
              ),
              const PopupMenuItem<String>(
                value: 'Alphabetically',
                child: Text('Alphabetical'),
              ),
              const PopupMenuItem<String>(
                value: 'By project',
                child: Text('Project'),
              ),
            ],
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: InSyncAppBar(title: 'My Tickets'),
      body: FutureBuilder<List<Ticket>>(
        future: _tickets,
        builder: (context, snapshot) {
          final tickets = snapshot.data;
          if (tickets != null) return _buildTickets(context, tickets);
          if (snapshot.hasError && snapshot.connectionState == .done) {
            debugPrint('Load my tickets failed: ${snapshot.error}');
            return LoadErrorFallback(
              text: "Couldn't load your tickets.",
              onRetry: _reload,
            );
          }
          return const InSyncLogoSpinner();
        },
      ),
    );
  }

  Widget _buildTickets(BuildContext context, List<Ticket> allTickets) {
    final tickets = allTickets.where((ticket) => !ticket.isDone).toList();
    // sorting the tickets
    final visibleTickets = _selectedDate == null
        ? tickets
        : tickets
              .where((t) => DateUtils.isSameDay(t.dueDate, _selectedDate))
              .toList();
    final sortedTickets = TicketSorting.sortTickets(visibleTickets, sortLabel);
    //grouping the sorted tickets by priority ( if priority is selected)
    final groupedTickets = TicketSorting.groupByPriority(sortedTickets);
    final groupedProjectTickets = TicketSorting.groupByProjectName(
      sortedTickets,
    );
    return RefreshIndicator(
      onRefresh: _reload,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        /** Replaced with a SizedBox as adding a padding
         * to the list view causes it to completely
         * ignore the app bar
         * when [extendBodyBehindAppBar] is set to true
        **/
        // padding: .only(top: 10),
        slivers: [
          const SliverToBoxAdapter(
            child: SizedBox(height: 10),
          ),
          SliverToBoxAdapter(
            child: CalendarCarousel(
              selectedIndex: _selectedCalIndex,
              onSelect: (index, date) {
                setState(() {
                  _selectedCalIndex = index;
                  _selectedDate = date;
                });
              },
              onDeselect: (index, date) {
                setState(() {
                  _selectedCalIndex = -1;
                  _selectedDate = null;
                });
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const .symmetric(horizontal: 15),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: .center,
                    children: [
                      Text(
                        'Tickets Due',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: .center,
                        children: [
                          Text(
                            "Sorted ${sortLabel.toLowerCase()}",
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontSize: 13,
                              fontWeight: .bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterMenu(context),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  if (sortLabel == 'By priority')
                  //... refer to the grouped tickets (high, medium, low)
                    ...Priority.values.map((priority) {
                      final priorityTickets = groupedTickets[priority] ?? [];

                      if (priorityTickets.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      //builds each sectu=ion with its level as title
                      return BuildSection(
                        title: priority.priorityText,
                        tickets: TicketListItemBuilder.build(
                          context,
                          priorityTickets,
                        ),
                      );
                    })
                  else if (sortLabel == 'By project')
                      ...groupedProjectTickets.entries.map((entry) {
                        return BuildSection(
                          title: entry.key, //project name
                          tickets: TicketListItemBuilder.build(
                            context,
                            entry.value,
                          ), //entry val is the list of tickets with that name
                        );
                      })
                    else
                    //if not sorted by priority, just display the sorted tickets in a single list bas hatkoon alphabetically
                      InSyncList(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        items: TicketListItemBuilder.build(context, sortedTickets),
                      ),
                ],
              ),
            ),
          ),
          if (visibleTickets.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              fillOverscroll: true,
              child: Padding(
                padding: const .only(bottom: 125),
                child: Center(
                  child: EmptyFallback(
                    spacing: 0,
                    icon: Icon(CupertinoIcons.tickets, size: 76,),
                    child: Text("No tickets due.\n Take a break, you earned it.", style: .new(fontSize: 16, fontWeight: .bold)),
                  ),
                ),
              ),
            ),
          if (visibleTickets.isNotEmpty || tickets.isNotEmpty)
            const SliverToBoxAdapter(
              child: SizedBox(height: 70),
            )
          // To prevent clipping into the navigation bar at the end of the list

        ],
      ),
    );
  }
}

//---------------------example tickets for testing , use it instead of listitem thingy
List<Ticket> getSampleTickets() {
  final now = DateTime.now();
  const uuid = Uuid();

  final projectA = Project(uuid.v4(), 'InSync', '-', 'Summary', now, 3);

  final projectB = Project(uuid.v4(), 'SpendWise', '-', 'Summary', now, 3);

  final projectC = Project(uuid.v4(), 'Elevate', '-', 'Summary', now, 3);

  final userA = UserModel(
    id: uuid.v4(),
    name: 'Shimaa',
    email: 'shimaa@example.com',
    role: UserRole.depHead,
    orgId: 'org1',
  );

  final userB = UserModel(
    id: uuid.v4(),
    name: 'Ahmed',
    email: 'ahmed@example.com',
    role: UserRole.employee,
    orgId: 'org1',
  );

  return [
    Ticket(
      uuid.v4(),
      projectA,
      Priority.high,
      'Fix login authentication',
      'Fix login bug',
      now.add(const Duration(days: 2)),
      now,
      now,
      userA,
      [userB],
      true,
    ),
    Ticket(
      uuid.v4(),
      projectB,
      Priority.medium,
      'Update dashboard UI',
      'Improve dashboard layout',
      now.add(const Duration(days: 5)),
      now,
      now,
      userB,
      [userA],
      false,
    ),
    Ticket(
      uuid.v4(),
      projectC,
      Priority.low,
      'Update documentation',
      'Add project documentation',
      now.add(const Duration(days: 10)),
      now,
      now,
      userA,
      [userB],
      true, // isConfirmed
    ),
    Ticket(
      uuid.v4(),
      projectA,
      Priority.high,
      'Fix database connection',
      'Resolve connection issue',
      now.add(const Duration(days: 1)),
      now,
      now,
      userB,
      [userA],
      false,
    ),
    Ticket(
      uuid.v4(),
      projectB,
      Priority.medium,
      'Add profile settings',
      'Implement profile settings',
      now.add(const Duration(days: 7)),
      now,
      now,
      userA,
      [userB],
      true,
    ),
    Ticket(
      uuid.v4(),
      projectC,
      Priority.undetermined,
      'Review new feature',
      'Review feature proposal',
      now.add(const Duration(days: 14)),
      now,
      now,
      userB,
      [userA],
      false,
    ),
  ];
}
