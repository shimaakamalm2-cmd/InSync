import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:insync/colors.dart';
import 'package:insync/model/project.dart';
import 'package:insync/screens/fallbacks/empty_fallback.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';
import 'package:insync/widgets/profile_stack_cube.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';
import 'package:insync/services/ticket_service.dart';

class ProjectDetail extends StatefulWidget {
  final Project project;

  const ProjectDetail({super.key, required this.project});

  @override
  State<StatefulWidget> createState() => ProjectDetailState();
}

class ProjectDetailState extends State<ProjectDetail> {
  TicketService service = TicketService();
  double opacity = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 300), () {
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
          FutureBuilder(
            future: ColorScheme.fromImageProvider(
              provider: Image.asset('assets/images/logo.png').image,
              brightness: .dark,
            ),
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
                            alpha: 255,
                            red: snapshot.data!.primary.r - 0.15,
                            green: snapshot.data!.primary.g - 0.15,
                            blue: snapshot.data!.primary.b - 0.15,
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
                            if (Navigator.canPop(context))
                              Navigator.pop(context);
                          },
                          icon: NativeLiquidGlassIcon.sfSymbol("chevron.left"),
                        )
                      : IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: Icon(Icons.arrow_back_ios_new),
                        ),

                  actions: [],

                  leadingWidth: 45,
                  titleSpacing: 13,
                ),
              ),
            ),
            body: Container(
              padding: .symmetric(horizontal: 15),
              child: ListView(
                children: [
                  Column(
                    spacing: 20,
                    children: [
                      InSyncList(
                        padding: .zero,
                        shrinkWrap: true,
                        items: [
                          InSyncListItem(subtext: widget.project.description),
                        ],
                      ),
                      GridView.count(
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        crossAxisCount: 2,
                        crossAxisSpacing: 15,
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
                                        end: 36,
                                        top: 34,
                                        textDirection: .rtl,
                                        child: ScreenFilter(
                                          child: Column(
                                            children: [
                                              SizedBox(
                                                height: 40,
                                                child: Text(
                                                  "124",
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
                                                    fontSize: 36,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                "Remain",
                                                style: .new(
                                                  fontFamily: "SF-Pro-Rounded",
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
                                          Icons.arrow_forward_ios_rounded,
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
                                          Image.asset("assets/images/logo.png"),
                                          Image.asset("assets/images/logo.png"),
                                          Image.asset("assets/images/logo.png"),
                                          Image.asset("assets/images/logo.png"),
                                          Image.asset("assets/images/logo.png"),
                                        ],
                                      ),
                                    )
                                ),
                                Text("XXX Members",
                                    style: .new(fontWeight: .w500, fontSize: 13),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                      FutureBuilder(
                        future: service.getUnconfirmedTickets(
                          widget.project.projId,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == .waiting) {
                            return InSyncLogoSpinner();
                          } else {
                            if (snapshot.hasError) {
                              // return Text(snapshot.error.toString());
                              if (kDebugMode) {
                                print(snapshot.error.toString());
                              }
                              return Container(
                                padding: .directional(top: 30),
                                child: EmptyFallback(
                                  child: Text(
                                    snapshot.error.toString(),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.withAlpha(150),
                                    ),
                                  ),
                                ),
                              );
                            } else {
                              return InSyncList(
                                padding: .zero,
                                shrinkWrap: true,
                                items: snapshot.data?.map((ticket) {
                                  return InSyncListItem(title: ticket.title);
                                }).toList(),
                              );
                            }
                          }
                        },
                      ),
                    ],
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
