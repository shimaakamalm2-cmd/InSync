import 'package:cupertino_native_better/components/alert.dart';
import 'package:cupertino_native_better/components/popup_menu_button.dart';
import 'package:cupertino_native_better/style/sf_symbol.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:insync/screens/project/members/member_preview.dart';
import 'package:insync/screens/project/project_detail.dart';
import 'package:insync/screens/ticket/edit_ticket.dart';
import 'package:insync/services/ticket_service.dart';
import 'package:insync/services/user_service.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/widgets/common/modal.dart';
import 'package:insync/widgets/common/placeholder_icon.dart';
import 'package:insync/widgets/profile_stack.dart';
import 'package:intl/intl.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

class TicketDetailPage extends StatefulWidget {
  Ticket ticket;

  TicketDetailPage({super.key, required this.ticket});

  @override
  State<StatefulWidget> createState() => TicketDetailPageState();
}

class TicketDetailPageState extends State<TicketDetailPage> {

  TicketService ticketService = TicketService();
  UserService userService = UserService();

  double radius = 0;
  RadialGradient backgroundRadialGradient = RadialGradient(
    colors: [Colors.transparent, Colors.transparent],
  );
  double opacity = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(microseconds: 1), () {
      setState(() {
        opacity = 1;
      });
    });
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
                    CNPopupMenuButton.icon(
                      buttonIcon: CNSymbol('ellipsis', size: 18),
                      items: [
                        CNPopupMenuItem(
                          label: "Edit",
                          icon: CNSymbol('pencil', size: 18),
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
                              title: 'Delete "${widget.ticket.title}?"',
                              message: 'Are you sure you want to this Ticker? This action cannot be undone and the ticket cannot be recovered.',
                              actions: [
                                CNAlertAction(label: 'Cancel'),
                                CNAlertAction(label: 'Delete', value: 'confirm', isDestructive: true),
                              ]
                          ).then((result) async {
                            if (result?.value == 'confirm') {

                              userService.getUserbyId(FirebaseAuth.instance.currentUser!.uid).then((value) {
                                ticketService.deleteTicket(value.orgId, widget.ticket.belongingProject.projId, widget.ticket.ticketId!).then((_) {
                                  if (context.mounted) Navigator.pop(context);
                                });
                              });

                            }
                          });
                        } else {
                          showAdaptiveModalSheet(context, (_) => EditTicketSheet(ticket: widget.ticket, onSave: (edited) {
                            userService.getUserbyId(FirebaseAuth.instance.currentUser!.uid).then((value) {
                              ticketService.updateTicket(value.orgId, edited.belongingProject.projId, edited.ticketId!, edited.title, edited.description, edited.priority, edited.dueDate);
                            });
                            setState(() {
                              widget.ticket = edited;
                            });
                          }
                          ));
                        }
                      },
                    )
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
                      widget.ticket.description.isNotEmpty ?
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
                      ) : Container(),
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
