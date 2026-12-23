import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:insync/screens/project/members/member_preview.dart';
import 'package:insync/screens/project/project_detail.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/widgets/common/placeholder_icon.dart';
import 'package:insync/widgets/profile_stack.dart';
import 'package:intl/intl.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

class TicketDetailPage extends StatefulWidget {
  final Ticket ticket;
  const TicketDetailPage({super.key, required this.ticket});

  @override
  State<StatefulWidget> createState() => TicketDetailPageState();
}

class TicketDetailPageState extends State<TicketDetailPage> {
  final DraggableScrollableController _drawerController =
      DraggableScrollableController();
  bool _drawerVisible = true;

  double radius = 0;
  RadialGradient backgroundRadialGradient = RadialGradient(
    colors: [Colors.transparent, Colors.transparent],
  );
  double opacity = 0;

  @override
  void initState() {
    super.initState();
    _drawerController.addListener(_handleDrawerExtentChange);
    Future.delayed(Duration(microseconds: 1), () {
      setState(() {
        opacity = 1;
      });
    });
  }

  void _handleDrawerExtentChange() {
    if (_drawerController.isAttached &&
        _drawerController.size <= 0.081 &&
        _drawerVisible) {
      setState(() => _drawerVisible = false);
    }
  }

  @override
  void dispose() {
    _drawerController.removeListener(_handleDrawerExtentChange);
    _drawerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dueDate = widget.ticket.dueDate;
    computeDisplayBorderRadius();

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          AnimatedOpacity(
            opacity: opacity,
            duration: Duration(milliseconds: 1200),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: .all(.circular(radius)),
                gradient: RadialGradient(
                  colors: [
                    widget.ticket.priority.getPriorityColor(),
                    Theme.of(context).scaffoldBackgroundColor,
                  ],
                  center: .topLeft,
                  radius: MediaQuery.heightOf(context) * 0.0009,
                ),
              ),
              clipBehavior: .hardEdge,
            ),
          ),
          Scaffold(
            extendBody: true,
            extendBodyBehindAppBar: true,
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
                    widget.ticket.title,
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

                  actions: [
                    // NativeLiquidGlassUtils.supportsLiquidGlass ?
                    // LiquidGlassButton.icon(onPressed: (){}, icon: NativeLiquidGlassIcon.sfSymbol("ellipsis")) :
                    // IconButton(
                    //   onPressed: () {},
                    //   icon: const Icon(CupertinoIcons.ellipsis),
                    // ),
                  ],

                  leadingWidth: 45,
                  titleSpacing: 13,
                ),
              ),
            ),

            body: Container(
              padding: .directional(start: 15, end: 15, top: 20),
              decoration: BoxDecoration(
                borderRadius: .vertical(top: .circular(80)),
              ),
              child: ListView(
                children: [
                  Column(
                    spacing: 20,
                    children: [
                      InSyncList(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        items: [
                          InSyncListItem(
                            boldTitle: true,
                            spacing: 10,
                            title: widget.ticket.belongingProject.name,
                            subtext: widget.ticket.belongingProject.description,
                            leadingAccessory: Container(
                              padding: .all(2),
                              child: widget.ticket.belongingProject.imageUrl != null ? ClipOval(
                                child: Image.network(
                                  widget.ticket.belongingProject.imageUrl!,
                                  width: 46,
                                  height: 46,
                                  fit: .cover,
                                ),
                              ) : PlaceholderIcon(
                               width: 26,
                               height: 26,
                              ),
                            ),
                            trailingAccessory: ExclusionFilter(
                              child: Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: InSyncColors.prominentItemColor,
                                size: 20,
                              ),
                            ),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => ProjectDetail(project: widget.ticket.belongingProject))
                              );
                            },
                          ),
                        ],
                      ),
                      InSyncList(
                        padding: .all(0),
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        items: [
                          InSyncListItem(
                            boldTitle: true,
                            title: "Due Date",
                            trailingAccessory: Text(
                              dueDate == null
                                  ? 'No due date'
                                  : DateFormat.yMMMEd().format(dueDate),
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontWeight: .w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          InSyncListItem(
                            boldTitle: true,
                            title: "Assigned by",
                            trailingAccessory: Text(
                              widget.ticket.assignedBy.name,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontWeight: .w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          InSyncListItem(
                            boldTitle: true,
                            title: "Assigned to",
                            trailingAccessory: widget.ticket.assignedTo.isEmpty
                                ? Text(
                                    "No one",
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                      fontWeight: .w600,
                                      fontSize: 13,
                                    ),
                                  )
                                : SizedBox(
                                    // 30 for the first circle, 22 for each one after it (max 5 circles)
                                    //clamp makes sure the value is between 1 and 5 , as en ex if its 4
                                    width: 30 + 22.0 * (widget.ticket.assignedTo.length.clamp(1, 5) - 1),
                                    height: 30,
                                    child: ProfileStack(
                                      children: [
                                        for (final member in widget.ticket.assignedTo)
                                          (member.profileImageUrl ?? '').isEmpty
                                              ? Image.asset( "assets/images/logo.png", fit: BoxFit.cover, )
                                              : Image(
                                                  image: profileImageProvider( member.profileImageUrl,),
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) => Image.asset(
                                                        "assets/images/logo.png",
                                                      ),
                                                ),
                                      ],
                                    ),
                                  ),
                          ),
                        ],
                      ),
                      InSyncList(
                        title: "Description",
                        padding: .all(0),
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        items: [
                          InSyncListItem(
                            spacing: 0,
                            bottomAccessory: Text(
                              widget.ticket.description,
                              softWrap: true,
                            ),
                          ),
                        ],
                      ),
                      InSyncList(
                        padding: .all(0),
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        items: [
                          InSyncListItem(
                            boldTitle: true,
                            title: "Last Modified",
                            trailingAccessory: Text(
                              DateFormat.yMMMEd().format(
                                widget.ticket.lastUpdated,
                              ),
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontWeight: .w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // bottomSheet: _drawerVisible ? DraggableScrollableSheet(
            //   controller: _drawerController,
            //   expand: false,
            //   initialChildSize: 0.25,
            //   minChildSize: 0.08,
            //   maxChildSize: 0.42,
            //   snap: true,
            //   snapSizes: const [0.08, 0.25, 0.42],
            //   builder: (context, scrollController) => Padding(
            //     padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            //     child: ClipRRect(
            //       borderRadius: BorderRadius.circular(36),
            //       child: Container(
            //         decoration: BoxDecoration(
            //           color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.55),
            //           border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            //           borderRadius: BorderRadius.circular(36),
            //           backgroundBlendMode: BlendMode.luminosity,
            //           boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 18)],
            //         ),
            //         child: SafeArea(
            //           top: false,
            //           child: ListView(
            //             controller: scrollController,
            //             padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            //             children: [
            //           Center(
            //             child: Container(
            //               width: 64,
            //               height: 5,
            //               decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(8)),
            //             ),
            //           ),
            //           const SizedBox(height: 18),
            //         Row(
            //           children: [
            //             Expanded(
            //               child: FilledButton(
            //                 onPressed: () {},
            //                 style: FilledButton.styleFrom(
            //                   backgroundColor: InSyncColors.mediumPriority,
            //                   foregroundColor: Colors.white,
            //                   padding: const EdgeInsets.symmetric(vertical: 18),
            //                 ),
            //                 child: const Text('Mark Complete'),
            //               ),
            //             ),
            //             const SizedBox(width: 12),
            //             Expanded(
            //               child: OutlinedButton(
            //                 onPressed: () {},
            //                 style: OutlinedButton.styleFrom(
            //                   padding: const EdgeInsets.symmetric(vertical: 18),
            //                 ),
            //                 child: const Text('Request extension'),
            //               ),
            //             ),
            //           ],
            //         ),
            //             ],
            //           ),
            //         ),
            //       ),
            //     ),
            //   ),
            // ) : Padding(
            //   padding: const EdgeInsets.only(bottom: 8),
            //   child: Align(
            //     alignment: Alignment.bottomCenter,
            //     heightFactor: 1,
            //     child: IconButton.filledTonal(
            //       tooltip: 'Show ticket actions',
            //       onPressed: () => setState(() => _drawerVisible = true),
            //       icon: const Icon(Icons.keyboard_arrow_up_rounded),
            //     ),
            //   ),
            // ),
            // bottomNavigationBar: SafeArea(
            //   top: false,
            //   child: Padding(
            //     padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            //     child: AppNavBar(onTabChange: (_) {}),
            //   ),
            // ),
          ),
        ],
      ),
    );
  }

  void computeDisplayBorderRadius() {
    DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
    Future<IosDeviceInfo> deviceInfo = deviceInfoPlugin.iosInfo;

    deviceInfo.then((onValue) {
      if (onValue.modelName.contains("iPhone SE")) {
        radius = 6;
      } else if (int.parse(onValue.modelName.substring(7, 9)) >= 16 &&
          !onValue.modelName.contains("e", 7)) {
        radius = 61;
      } else if (onValue.modelName.contains("iPhone")) {
        radius = 56;
      }

      setState(() {});
    });
  }
}
