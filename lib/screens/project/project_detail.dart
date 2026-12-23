import 'dart:async';

import 'package:cupertino_native_better/components/alert.dart';
import 'package:cupertino_native_better/cupertino_native.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:insync/screens/invite/invite_sheet.dart';
import 'package:insync/screens/project/project_edit.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/model/meeting.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/project/members/member_preview.dart';
import 'package:insync/screens/project/members/members_screen.dart';
import 'package:insync/screens/project/test_tickets.dart';
import 'package:insync/screens/ticket/edit_ticket.dart';
import 'package:insync/screens/ticket/ticket_creation.dart';
import 'package:insync/services/meeting_service.dart';
import 'package:insync/services/project_service.dart';
import 'package:insync/services/user_service.dart';
import 'package:insync/widgets/common/modal.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';
import 'package:insync/widgets/profile_stack_cube.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';
import 'package:insync/services/ticket_service.dart';

class ProjectDetail extends StatefulWidget {
  Project project;

  ProjectDetail({super.key, required this.project});

  @override
  State<StatefulWidget> createState() => _ProjectDetailState();
}

//everything the dashboard shows , loaded together
typedef _DashboardData = ({
  List<Ticket> tickets, // all tickets of the project
  List<UserModel> members,
  List<Meeting>? meetings, // newest first , null when they could not be read
});

class _ProjectDetailState extends State<ProjectDetail> with TickerProviderStateMixin {
  TicketService ticketService = TicketService();
  UserService userService = UserService();
  ProjectService projectService = ProjectService();
  MeetingService meetingService = MeetingService();
  double opacity = 0;

  late ColorScheme colorScheme;

  late Future<_DashboardData> fetchable;

  //the org of the signed in user , loaded once
  //cached after the first success , a failed lookup is retried on the next refresh
  Future<String>? _orgIdFuture;
  Future<String> get _orgId => _orgIdFuture ??= userService
      .getUserbyId(FirebaseAuth.instance.currentUser!.uid)
      .then((user) => user.orgId)
      .catchError((Object e) {
        _orgIdFuture = null;
        throw e;
      });

  Future<_DashboardData> _load() async {
    final orgId = await _orgId;
    final projId = widget.project.projId;

    //meetings are optional , if they fail only the meetings tile shows it
    final meetingsFuture = meetingService
        .getMeetings(orgId, projId)
        .then<List<Meeting>?>((meetings) => meetings)
        .catchError((Object e) {
          debugPrint('Load meetings failed: $e');
          return null;
        });

    final (tickets, members, meetings) = await (
      ticketService.getProjectTickets(orgId, projId),
      projectService
          .getMemberIds(orgId, projId)
          .then(userService.getUsersByIds),
      meetingsFuture,
    ).wait;

    return (tickets: tickets, members: members, meetings: meetings);
  }

  Future<void> _reload()  {
    final next = _load();
    _orgId.then((id) {
      projectService.getProjectById(id, widget.project.projId).then((project) {
        setState(() {
          widget.project = project!;
          _backgroundColors = ColorScheme.fromImageProvider(
            provider: project.imageUrl != null ? Image.network(project!.imageUrl!).image : Image.asset('assets/images/placeholder_narcissist_2.png').image,
            brightness: .dark,
          );
        });
      });
    });

    //block body : setState must not return the future
    setState(() {
      fetchable = next;
    });
    return next;
  }

  Future<void> _openMembers() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MembersScreen(project: widget.project),
      ),
    );
    if (mounted) _reload(); // members may have been added or removed
  }

  Future<void> _openMeeting() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TestTicketsScreen(project: widget.project),
      ),
    );
    if (saved == true && mounted) _reload();
  }

  Future<void> _openTicketCreation() async {
    await showAdaptiveModalSheet(
      context,
      (_) => TicketCreationSheet(project: widget.project),
      enableDrag: false,
    );
    if (mounted) _reload();
  }

  Future<void> _editProject(Project project) async {
    await showAdaptiveModalSheet(
      context,
          (_) => ProjectEditSheet(project: widget.project),
      enableDrag: false,
    );
    if (mounted) _reload();
  }

  //edits / removes a ticket that is already saved in the project
  Future<void> _editTicket(Ticket ticket) async {
    final ticketId = ticket.ticketId;
    if (ticketId == null) return;
    final orgId = await _orgId;
    if (!mounted) return;

    await showAdaptiveModalSheet(
      context,
      (_) => EditTicketSheet(
        ticket: ticket,
        onSave: (edited) async {
          await ticketService.updateTicket(
            orgId,
            widget.project.projId,
            ticketId,
            edited.title,
            edited.description,
            edited.priority,
            edited.dueDate,
          );
          await ticketService.reassign(orgId, widget.project.projId, ticketId, [
            for (final user in edited.assignedTo) user.id,
          ]);
        },
        onRemove: () =>
            ticketService.deleteTicket(orgId, widget.project.projId, ticketId),
      ),
    );

    if (mounted) _reload();
  }

  late Future<ColorScheme> _backgroundColors =
      ColorScheme.fromImageProvider(
        provider: widget.project.imageUrl != null ? Image.network(widget.project.imageUrl!).image : Image.asset('assets/images/placeholder_narcissist_2.png').image,
        brightness: .dark,
      );

  @override
    void dispose() {
      super.dispose();
      TicketService.ticketsChanged.removeListener(_reload);
      ProjectService.projectsChanged.removeListener(_reload);
    }

  @override
  void initState() {
    TicketService.ticketsChanged.addListener(_reload);
    ProjectService.projectsChanged.addListener(_reload);
    super.initState();

    fetchable = _load();

    Future.delayed(Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        opacity = 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          FutureBuilder<ColorScheme>(
            future: _backgroundColors,
            builder: (context, snapshot) {
              if (snapshot.hasData) {

                colorScheme = snapshot.data!;

                return AnimatedOpacity(
                  opacity: opacity,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    // width: 800,
                    // height: 800,
                    decoration: BoxDecoration(
                      borderRadius: .all(.circular(80)),
                      gradient: RadialGradient(
                        colors: [
                          ?snapshot.data?.primary.withValues(
                            alpha: 1,
                            red: (snapshot.data!.primary.r - 0.15),
                            green: (snapshot.data!.primary.g - 0.15),
                            blue: (snapshot.data!.primary.b - 0.15),
                          ),
                          Theme.of(context).scaffoldBackgroundColor,
                        ],
                        center: .center,
                        radius: 0.8,
                      ),
                    ),
                    clipBehavior: .hardEdge,
                  ),
                );
              } else if (snapshot.hasError) {
                return Text(snapshot.error.toString());
              } else {
                return InSyncLogoSpinner();
              }
            },
          ),
          Scaffold(
            backgroundColor: Colors.transparent,

            appBar: PreferredSize(
              preferredSize: .fromHeight(70),
              child: Container(
                padding: .symmetric(horizontal: 15),
                child: AppBar(
                  systemOverlayStyle:
                      MediaQuery.of(context).platformBrightness == .light
                      ? .dark
                      : .light,
                  automaticallyImplyLeading:
                      NativeLiquidGlassUtils.supportsLiquidGlass ? false : true,
                  centerTitle: false,
                  toolbarHeight: 65,
                  title: Text(
                    widget.project.name,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  backgroundColor: Colors.transparent,
                  leading: NativeLiquidGlassUtils.supportsLiquidGlass
                      ? LiquidGlassButton.icon(
                          onPressed: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                          },
                          icon: NativeLiquidGlassIcon.sfSymbol("chevron.left"),
                        )
                      : IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: Icon(Icons.arrow_back_ios_new),
                        ),

                  //ios creates tickets from the tab bar menu , the android
                  //navigation bar has no menu so the project gets a button
                  actions: [
                    CNPopupMenuButton.icon(
                      buttonIcon: CNSymbol('ellipsis', size: 18),
                      items: [
                        CNPopupMenuItem(
                          label: "Create Ticket",
                          icon: CNSymbol('ticket.perforated.fill', size: 18),
                        ),
                        CNPopupMenuItem(
                            label: "Delete",
                            icon: CNSymbol('trash.fill', size: 18),
                            isDestructive: true
                        ),
                      ],
                      onSelected: (selection) {
                        if (selection == 1) {
                          CNAlert.show<String>(
                              context: context,
                              title: 'Delete "${widget.project.name}?"',
                              message: 'Are you sure you want to this project? This action cannot be undone and the project cannot be recovered.',
                              actions: [
                                CNAlertAction(label: 'Cancel'),
                                CNAlertAction(label: 'Delete', value: 'confirm', isDestructive: true),
                              ]
                          ).then((result) async {
                            if (result?.value == 'confirm') {
                              projectService.deleteProject(await _orgId, widget.project.projId).then((_) {
                                if (context.mounted) Navigator.pop(context);
                              });
                            }
                          });
                        } else {
                          showAdaptiveModalSheet(context, (_) => TicketCreationSheet(project: widget.project));
                        }
                      },
                    ),
                    SizedBox(width: 6),
                    if (!NativeLiquidGlassUtils.supportsLiquidGlass)
                      IconButton(
                        tooltip: 'New ticket',
                        icon: const Icon(Icons.add_task_rounded),
                        onPressed: _openTicketCreation,
                      ),
                    GlassButton(
                      SFSymbolName: "pencil",
                      onPressed: () => _editProject(widget.project),
                    ),
                  ],

                  leadingWidth: 45,
                  titleSpacing: 13,
                ),
              ),
            ),
            body: Container(
              padding: .symmetric(horizontal: 15),
              child: RefreshIndicator(
                backgroundColor: Colors.transparent,
                strokeWidth: 2,
                elevation: 0.5,
                onRefresh: _reload,
                child: FutureBuilder<_DashboardData>(
                  future: fetchable,
                  builder: (context, snapshot) {
                    final tickets = snapshot.data?.tickets;
                    final members = snapshot.data?.members ?? const [];
                    final meetings = snapshot.data?.meetings;

                    Widget buildContent() {
                      if (snapshot.connectionState == .waiting &&
                          !snapshot.hasData) {
                        return ListView(
                          children: [
                            SizedBox(
                              height:
                                  MediaQuery.orientationOf(context) == .portrait
                                  ? MediaQuery.of(context).size.height / 1.5
                                  : MediaQuery.of(context).size.width / 4.25,
                              child: InSyncLogoSpinner(color: Colors.white),
                            ),
                          ],
                        );
                      }
                      if (snapshot.hasError) {
                        if (kDebugMode) print(snapshot.error);
                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            Container(
                              padding: .directional(top: 30),
                              child: SizedBox(
                                height:
                                    MediaQuery.orientationOf(context) ==
                                        .portrait
                                    ? MediaQuery.of(context).size.height / 1.65
                                    : MediaQuery.of(context).size.width / 4.25,
                                child: Column(
                                  spacing: 20,
                                  mainAxisAlignment: .center,
                                  children: [
                                    Center(
                                      child: Icon(
                                        CupertinoIcons.xmark_circle,
                                        size: 76,
                                      ),
                                    ),
                                    Text(
                                      snapshot.error.toString(),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: .center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      }
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          Column(
                            spacing: 20,
                            children: [
                              if (widget.project.description.isNotEmpty)
                                InSyncList(
                                  physics: NeverScrollableScrollPhysics(),
                                  padding: .zero,
                                  shrinkWrap: true,
                                  items: [
                                    InSyncListItem(
                                      subtext: widget.project.description,
                                    ),
                                  ],
                                ),
                              GridView.count(
                                physics: NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                crossAxisCount: 2,
                                crossAxisSpacing: 15,
                                mainAxisExtent: 178,
                                children: [
                                  Container(
                                    height: 178,
                                    padding: .all(12),
                                    child: Column(
                                      mainAxisAlignment: .spaceBetween,
                                      children: [
                                        Row(
                                          mainAxisAlignment: .spaceBetween,
                                          children: [
                                            Text(
                                              "Tickets",
                                              style: .new(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                                fontWeight: .w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                        // ExclusionFilter(
                                        //   child: Divider(
                                        //       height: 0,
                                        //       thickness: 0.5,
                                        //       color: Color.fromARGB(180, 94, 94, 94)
                                        //   ),
                                        // )
                                        Expanded(
                                          child: Stack(
                                            alignment: .center,
                                            children: [
                                              SvgPicture.asset(
                                                fit: .fill,
                                                'assets/images/simple_ticket.svg',
                                                colorFilter: .mode(
                                                  Theme.of(context)
                                                      .colorScheme
                                                      .tertiaryContainer
                                                      .withAlpha(150),
                                                  .srcIn,
                                                ),
                                              ),
                                              Positioned.directional(
                                                end:
                                                (tickets?.length ?? 0) >= 100 ? 36 : (tickets?.length ?? 0) > 10 ? 46 : 48,
                                                top:
                                                    (tickets?.length ?? 0) > 10 ? 34 : 32,
                                                textDirection: .rtl,
                                                child: ScreenFilter(
                                                  child: Column(
                                                    children: [
                                                      SizedBox(
                                                        height: 40,
                                                        child: Text(
                                                          tickets?.length
                                                                  .toString() ??
                                                              "Unkown",
                                                          style: .new(
                                                            fontFamily: "SF-Pro-Rounded",
                                                            color:
                                                                Color.fromARGB(100, 255, 255, 255,),
                                                            fontWeight: .bold,
                                                            fontSize: 36,
                                                          ),
                                                        ),
                                                      ),
                                                      Text(
                                                        "Remain",
                                                        style: .new(
                                                          fontFamily:
                                                              "SF-Pro-Rounded",
                                                          color: Color.fromARGB(100, 255, 255, 255,),
                                                          fontWeight: .bold,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ).animate(
                                                    effects: [.new(
                                                      duration: Duration(milliseconds: 300),
                                                    )],
                                                    controller: .new(vsync: this)
                                                  ).fade(),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _TappableTile(
                                    onTap: _openMembers,
                                    padding: .fromLTRB(12, 12, 12, 15),
                                    child: Column(
                                      children: [
                                        Column(
                                          mainAxisAlignment: .spaceBetween,
                                          children: [
                                            Row(
                                              mainAxisAlignment: .spaceBetween,
                                              children: [
                                                Text(
                                                  "Members",
                                                  style: .new(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                    fontWeight: .w500,
                                                  ),
                                                ),
                                                Icon(
                                                  Icons
                                                      .arrow_forward_ios_rounded,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                  size: 16,
                                                ),
                                              ],
                                            ),
                                            ExclusionFilter(
                                              child: Divider(
                                                height: 1,
                                                thickness: 0.5,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondaryContainer,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: members.isEmpty
                                                ? Icon(
                                                    CupertinoIcons.person_2,
                                                    size: 50,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  )
                                                : ProfileStackCube(
                                                    children: [
                                                      for (final member
                                                          in members)
                                                        Image(
                                                          image: profileImageProvider(
                                                            member
                                                                .profileImageUrl,
                                                          ),
                                                          fit: BoxFit.cover,
                                                        ),
                                                    ],
                                                  ),
                                          ),
                                        ),
                                        Text(
                                          "${members.isEmpty ? 'No' : members.length} Member${members.length == 1 ? '' : 's'}",
                                          style: .new(
                                            fontWeight: .w500,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              _MeetingsTile(
                                meetings: meetings,
                                onTap: _openMeeting,
                                colorScheme: colorScheme,
                              ),
                              InSyncList(
                                padding: .zero,
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                items: (tickets ?? const <Ticket>[]).map((
                                  ticket,
                                ) {
                                  return InSyncListItem(
                                    title: ticket.title,
                                    onTap: () => _editTicket(ticket),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ],
                      );
                    }

                    final stateKey = snapshot.hasError
                        ? 'error'
                        : snapshot.hasData
                        ? 'data'
                        : 'loading';
                    return AnimatedSwitcher(
                      switchInCurve: Curves.easeInOutExpo,
                      switchOutCurve: Curves.easeInOut,
                      duration: const Duration(milliseconds: 500),
                      reverseDuration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: KeyedSubtree(
                        key: ValueKey(stateKey),
                        child: buildContent(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//the rounded container used by the dashboard tiles , tappable as a whole
class _TappableTile extends StatelessWidget {
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;
  final double? height;
  final Widget child;

  const _TappableTile({
    required this.onTap,
    required this.padding,
    required this.child,
    this.height = 178,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: .all(.circular(32)),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(height: height, padding: padding, child: child),
      ),
    );
  }
}

//shows how many meetings the project had and the latest summary ,
//tapping it opens the meeting screen to add a new one
class _MeetingsTile extends StatelessWidget {
  final List<Meeting>? meetings; // null when they could not be loaded
  final VoidCallback onTap;
  final ColorScheme colorScheme;

  const _MeetingsTile({required this.meetings, required this.onTap, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final meetings = this.meetings;
    final latest = meetings?.firstOrNull;

    return _TappableTile(
      onTap: onTap,
      height: null,
      padding: .fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 8,
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                "Meetings",
                style: .new(color: colors.onSurfaceVariant, fontWeight: .w500),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: colors.onSurfaceVariant,
                size: 16,
              ),
            ],
          ),
          ExclusionFilter(
            child: Divider(
              height: 1,
              thickness: 0.5,
              color: Theme.of(context).colorScheme.secondaryContainer,
            ),
          ),
          Row(
            spacing: 12,
            children: [
              Icon(CupertinoIcons.mic_circle_fill, size: 40, color: colorScheme.primary),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      meetings == null
                          ? "Couldn't load meetings"
                          : meetings.isEmpty
                          ? "No meetings yet"
                          : "${meetings.length} Meeting${meetings.length == 1 ? '' : 's'}",
                      style: .new(fontWeight: .bold, fontSize: 16),
                    ),
                    Text(
                      meetings == null
                          ? "Pull to retry , or tap to add a meeting."
                          : latest == null
                          ? "Tap to add a meeting transcript."
                          : latest.summary.isEmpty
                          ? "Latest meeting has no summary."
                          : latest.summary,
                      maxLines: 2,
                      overflow: .ellipsis,
                      style: .new(color: colors.onSurfaceVariant, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
