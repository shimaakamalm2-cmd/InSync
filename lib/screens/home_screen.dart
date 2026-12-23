import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/screens/fallbacks/load_error_fallback.dart';
import 'package:insync/screens/project/project_detail.dart';
import 'package:insync/services/project_service.dart';
import 'package:insync/services/ticket_service.dart';
import 'package:insync/services/user_service.dart';
import 'package:insync/widgets/common/app_bar.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';
import 'package:insync/widgets/common/placeholder_icon.dart';
import 'package:insync/widgets/contribution_card.dart';
import 'package:insync/widgets/tickets/sorting_tickets.dart';
import 'package:insync/widgets/tickets/ticket_Builder.dart';

//how many rows each home section shows
const int _sectionLength = 3;
const int _contributionDays = 7;

//everything the home tab shows , loaded together
typedef _HomeData = ({
  List<Ticket> tickets, // every ticket assigned to the user
  List<({Project project, int ticketCount})> projects, // newest first
});

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final UserService _userService = UserService();
  final ProjectService _projectService = ProjectService();
  final TicketService _ticketService = TicketService();

  final Listenable _changes = Listenable.merge([
    ProjectService.projectsChanged,
    TicketService.ticketsChanged,
  ]);

  late Future<_HomeData> _data = _load();

  @override
  void initState() {
    super.initState();
    _changes.addListener(_reload);
  }

  @override
  void dispose() {
    _changes.removeListener(_reload);
    super.dispose();
  }

  Future<_HomeData> _load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    //not logged in yet , nothing to load
    if (uid == null) {
      return (
        tickets: <Ticket>[],
        projects: <({Project project, int ticketCount})>[],
      );
    }

    final user = await _userService.getUserbyId(uid);
    final (tickets, projects) = await (
      _ticketService.getMyTickets(user.orgId, uid),
      _projectService.getProjectsForUser(user),
    ).wait;

    projects.sort((a, b) => b.creationDate.compareTo(a.creationDate));
    final counted = await Future.wait(
      projects.take(_sectionLength).map((project) async {
        final count = await _ticketService.countProjectTickets(
          user.orgId,
          project.projId,
        );
        return (project: project, ticketCount: count);
      }),
    );

    return (tickets: tickets, projects: counted);
  }

  Future<void> _reload() async {
    final next = _load();
    setState(() {
      _data = next;
    });
    try {
      await next;
    } catch (_) {
      //the FutureBuilder shows the error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: InSyncAppBar(title: 'Home'),
      body: FutureBuilder<_HomeData>(
        future: _data,
        builder: (context, snapshot) {
          final data = snapshot.data;
          if (data != null) return _buildContent(context, data);
          if (snapshot.hasError && snapshot.connectionState == .done) {
            debugPrint('Load home failed: ${snapshot.error}');
            return LoadErrorFallback(
              text: "Couldn't load your home page.",
              onRetry: _reload,
            );
          }
          return const InSyncLogoSpinner();
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, _HomeData data) {
    final priorityTickets = TicketSorting.mostUrgent(
      data.tickets,
    ).take(_sectionLength).toList();
    final closedTickets = TicketSorting.closedSince(
      data.tickets,
      DateTime.now().subtract(const Duration(days: _contributionDays)),
    );

    return RefreshIndicator(
      //the body is behind the app bar , so the spinner starts below it
      edgeOffset: MediaQuery.paddingOf(context).top,
      onRefresh: _reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const .symmetric(horizontal: 15),
            child: ContributionCard(
              closedTickets: closedTickets.length,
              dayOfWeek: _contributionDays,
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const .symmetric(horizontal: 15),
            child: InSyncList(
              title: "Priority Tickets",
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              items: priorityTickets.isEmpty
                  ? const [InSyncListItem(subtext: "No open tickets")]
                  : TicketListItemBuilder.build(context, priorityTickets),
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const .symmetric(horizontal: 15),
            child: InSyncList(
              title: "My Projects",
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              items: data.projects.isEmpty
                  ? const [InSyncListItem(subtext: "No projects yet")]
                  : [
                      for (final (:project, :ticketCount) in data.projects)
                        _buildProject(context, project, ticketCount),
                    ],
            ),
          ),
        ],
      ),
    );
  }

  InSyncListItem _buildProject(
    BuildContext context,
    Project project,
    int ticketCount,
  ) {
    return InSyncListItem(
      spacing: 8,
      title: project.name,
      leadingAccessory: Container(
        padding: .all(2),
        child: project.imageUrl != null ? ClipOval(
          child: Image.network(
            project.imageUrl!,
            width: 45,
            height: 45,
            fit: .cover,
          ),
        ) : PlaceholderIcon(width: 22, height: 22,),
      ),
      trailingAccessory: ListChevronAccessory(),
      bottomAccessory: Text(
        ticketCount == 1 ? "1 ticket" : "$ticketCount tickets",
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ProjectDetail(project: project)),
      ),
    );
  }
}
