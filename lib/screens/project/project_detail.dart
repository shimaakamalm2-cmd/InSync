import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/screens/project/test_tickets.dart';
import 'package:insync/services/user_service.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';
import 'package:insync/widgets/profile_stack_cube.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';
import 'package:insync/services/ticket_service.dart';

class ProjectDetail extends StatefulWidget {
  final Project project;

  const ProjectDetail({super.key, required this.project});

  @override
  State<StatefulWidget> createState() => _ProjectDetailState();
}

class _ProjectDetailState extends State<ProjectDetail> {
  TicketService ticketService = TicketService();
  UserService userService = UserService();
  double opacity = 0;

  late Future<List<Ticket>> fetchable;
  late final Future<ColorScheme> _backgroundColors =
      ColorScheme.fromImageProvider(
        provider: const AssetImage('assets/images/logo.png'),
        brightness: .dark,
      );

  @override
  void initState() {
    super.initState();

    fetchable = userService
        .getUserbyId(FirebaseAuth.instance.currentUser!.uid)
        .then(
          (user) => ticketService.getUnconfirmedTickets(
            user.orgId,
            widget.project.projId,
          ),
        );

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

                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              TestTicketsScreen(project: widget.project),
                        ),
                      ),
                      child: const Text('Test tickets'),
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
                onRefresh: () {
                  return fetchable = userService
                      .getUserbyId(FirebaseAuth.instance.currentUser!.uid)
                      .then(
                        (user) => ticketService.getUnconfirmedTickets(
                          user.orgId,
                          widget.project.projId,
                        ),
                      );
                },
                child: FutureBuilder<List<Ticket>>(
                  future: fetchable,
                  builder: (context, snapshot) {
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
                                            Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                              size: 16,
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
                                                    (snapshot.data?.length ??
                                                            0) >
                                                        10
                                                    ? 36
                                                    : 48,
                                                top:
                                                    (snapshot.data?.length ??
                                                            0) >
                                                        10
                                                    ? 34
                                                    : 32,
                                                textDirection: .rtl,
                                                child: ScreenFilter(
                                                  child: Column(
                                                    children: [
                                                      SizedBox(
                                                        height: 40,
                                                        child: Text(
                                                          snapshot.data?.length
                                                                  .toString() ??
                                                              "Unkown",
                                                          style: .new(
                                                            fontFamily: "SF-Pro-Rounded",
                                                            color:
                                                                Color.fromARGB(
                                                                  100,
                                                                  255,
                                                                  255,
                                                                  255,
                                                                ),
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
                                                          color: Color.fromARGB(
                                                            100,
                                                            255,
                                                            255,
                                                            255,
                                                          ),
                                                          fontWeight: .bold,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    height: 178,
                                    decoration: BoxDecoration(
                                      borderRadius: .all(.circular(32)),
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer,
                                    ),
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
                                            child: ProfileStackCube(
                                              children: [
                                                Image.asset(
                                                  "assets/images/placeholder_narcissist_2.png",
                                                ),
                                                Image.asset(
                                                  "assets/images/placeholder_narcissist_2.png",
                                                ),
                                                Image.asset(
                                                  "assets/images/placeholder_narcissist_3.png",
                                                ),
                                                Image.asset(
                                                  "assets/images/placeholder_narcissist_4.png",
                                                ),
                                                Image.asset(
                                                  "assets/images/logo.png",
                                                ),
                                                Image.asset(
                                                  "assets/images/logo.png",
                                                ),
                                                Image.asset(
                                                  "assets/images/logo.png",
                                                ),
                                                Image.asset(
                                                  "assets/images/logo.png",
                                                ),
                                                Image.asset(
                                                  "assets/images/logo.png",
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "00 Members",
                                          style: .new(
                                            fontWeight: .w500,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              InSyncList(
                                padding: .zero,
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                items: snapshot.data!.map((ticket) {
                                  return InSyncListItem(title: ticket.title);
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
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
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
