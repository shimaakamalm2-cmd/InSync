import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:insync/colors.dart';
import 'package:insync/model/project.dart';
import 'package:insync/screens/fallbacks/empty_fallback.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';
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
          FutureBuilder(future: ColorScheme.fromImageProvider(provider: Image.asset('assets/images/logo.png').image, brightness: .dark),
              builder: (context, snapshot) {
                if (snapshot.hasData) {

                  return AnimatedOpacity(opacity: opacity, duration: const Duration(milliseconds: 300), child:
                  Container(
                    // width: 800,
                    // height: 800,
                    decoration: BoxDecoration(borderRadius: .all(.circular(80)), gradient: RadialGradient(colors: [?snapshot.data?.primary.withValues(
                        alpha: 255,
                        red: snapshot.data!.primary.r - 0.15,
                        green: snapshot.data!.primary.g - 0.15,
                        blue: snapshot.data!.primary.b - 0.15
                    ), Theme.of(context).scaffoldBackgroundColor], center: .center, radius: 0.8)),
                    clipBehavior: .hardEdge,
                  )
                  );
                } else if (snapshot.hasError) {
                  return Text(snapshot.error.toString());
                } else {
                  return InSyncLogoSpinner();
                }
              }
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
              appBar: PreferredSize(
                  preferredSize: .fromHeight(70),
                  child: Container(
                    padding: .symmetric(horizontal: 15),
                    child: AppBar(
                      automaticallyImplyLeading: NativeLiquidGlassUtils.supportsLiquidGlass ? false : true,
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
                      leading: NativeLiquidGlassUtils.supportsLiquidGlass ? LiquidGlassButton.icon(onPressed: () { Navigator.pop(context); }, icon: NativeLiquidGlassIcon.sfSymbol("chevron.left")) : IconButton(onPressed: () { Navigator.pop(context); }, icon: Icon(Icons.arrow_back_ios_new),),

                      actions: [],

                      leadingWidth: 45,
                      titleSpacing: 13,
                    ),
                  )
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
                              InSyncListItem(
                                subtext: widget.project.description,
                              )
                            ]
                        ),
                        GridView.count(
                          physics: NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          crossAxisCount: 2,
                          crossAxisSpacing: 15,
                          children: [
                            Container(
                              width: 178,
                              height: 178,
                              padding: .all(12),
                              child: Column(
                                    mainAxisAlignment: .spaceBetween,
                                    children: [
                                      Row(
                                            mainAxisAlignment: .spaceBetween,
                                            children: [
                                              Text("Tickets", style: .new(
                                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                                fontWeight: .w500
                                              ),),
                                              Icon(Icons.arrow_forward_ios_rounded,
                                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                                size: 16,
                                              )
                                            ],
                                          ),
                                          // ExclusionFilter(
                                          //   child: Divider(
                                          //       height: 0,
                                          //       thickness: 0.5,
                                          //       color: Color.fromARGB(180, 94, 94, 94)
                                          //   ),
                                          // )
                                      Stack(
                                        children: [
                                          SvgPicture.asset(
                                            'assets/images/simple_ticket.svg',
                                            colorFilter: .mode(Theme.of(context).colorScheme.tertiaryContainer, .srcIn),
                                          ),
                                          Positioned.directional(
                                              end: 36,
                                              top: 21,
                                              textDirection: .rtl,
                                              child: Column(
                                                children: [
                                                  SizedBox(
                                                    height: 40,
                                                    child: Text("124",
                                                        style: .new(
                                                            fontFamily: "SF-Pro-Rounded",
                                                            color: Color.fromARGB(100, 255, 255, 255),
                                                            fontWeight: .bold,
                                                            fontSize: 36
                                                        )
                                                    )
                                                  ),
                                                  Text("Remain",
                                                      style: .new(
                                                          fontFamily: "SF-Pro-Rounded",
                                                          color: Color.fromARGB(100, 255, 255, 255),
                                                          fontWeight: .bold,
                                                          fontSize: 12
                                                      )
                                                  )
                                                ],
                                              )
                                          ),
                                        ]
                                      )
                                    ],
                                  )
                            ),
                            Container(
                              width: 178,
                              height: 178,
                              decoration: BoxDecoration(borderRadius: .all(.circular(32)), color: Theme.of(context).colorScheme.secondaryContainer),
                              padding: .all(12),
                              child: Column(
                                mainAxisAlignment: .spaceBetween,
                                children: [
                                  Column(
                                    spacing: 5,
                                    children: [
                                      Row(
                                        mainAxisAlignment: .spaceBetween,
                                        children: [
                                          Text("Members", style: .new(
                                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                                              fontWeight: .w500
                                          ),),
                                          Icon(Icons.arrow_forward_ios_rounded,
                                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                                            size: 16,
                                          )
                                        ],
                                      ),
                                      ExclusionFilter(
                                        child: Divider(
                                            height: 1,
                                            thickness: 0.5,
                                            color: Theme.of(context).colorScheme.secondaryContainer
                                        ),
                                      )
                                    ],
                                  ),
                                ],
                              ),
                            ),

                          ],
                        ),
                        FutureBuilder(
                            future: service.getUnconfirmedTickets(widget.project.projId),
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
                                          child: Text(snapshot.error.toString(), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.withAlpha(150))),
                                    ),
                                  );
                                } else {
                                  return InSyncList(
                                      padding: .zero,
                                      shrinkWrap: true,
                                      items: snapshot.data?.map((ticket) {
                                        return InSyncListItem(
                                          title: ticket.title,
                                        );
                                      }).toList()
                                  );
                                }
                              }
                            }
                        )
                      ],
                    ),
                  ]
                ),
              )
          )
        ],
      ),
    );
  }
}