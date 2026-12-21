import 'package:cupertino_native_better/components/alert.dart';
import 'package:cupertino_native_better/cupertino_native.dart' hide LiquidGlassContainer;
import 'package:flutter/cupertino.dart';
import 'package:inspire_blur/inspire_blur.dart';
import 'package:insync/model/invite.dart';
import 'package:insync/screens/fallbacks/empty_fallback.dart';
import 'package:insync/services/invitation_code_service.dart';
import 'package:insync/widgets/common/GlassSnackBar.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/button.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';
import 'package:intl/intl.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';
import 'package:flutter/material.dart';

import '../../theme/colors.dart';
import '../../widgets/common/checkbox.dart';
import 'invite_sheet.dart';

class InviteHistory extends StatefulWidget {

  const InviteHistory({super.key});

  @override
  State<StatefulWidget> createState() => _InviteHistoryState();
}

class _InviteHistoryState extends State<InviteHistory> {

  final service = InvitationCodeService();
  late Future<List<Invite>> invites;

  Map<Invite, bool> selections = {};

  @override
  void initState() {
    invites = service.getInvites();
    invites.then((onValue) {
      onValue.forEach(((action) {
        selections[action] = false;
        setState(() {});
      }));
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return ConstrainedBox(
      constraints: .expand(height: 430),
      child: Container(
        decoration: BoxDecoration(borderRadius: .all(.circular(35))),
        clipBehavior: .hardEdge,
        child: Scaffold(

          extendBody: true,
          extendBodyBehindAppBar: true,

          backgroundColor: MediaQuery.of(context).platformBrightness == .dark ? Theme.of(context).colorScheme.secondaryContainer
              .withValues(alpha: 1, red: 0.09, green: 0.09, blue: 0.09) : Theme.of(context).colorScheme.secondaryContainer
              .withValues(alpha: 1, red: 0.86, green: 0.86, blue: 0.86) ,
          appBar: AppBar(
            centerTitle: false,
            backgroundColor: Colors.transparent,
            // Stops that weird primary color bleeding when scrolling.
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 75,
            automaticallyImplyLeading: false,
            title: Padding(
              padding: .only(bottom: 2),
              // Keeps the Flutter title in its own composited layer
              // to avoid hiding when a native UIKit/SwiftUI view
              // is rendered in view
              child: LiquidGlassContainer(
                config: .new(
                  effect: .regular,
                  shape: .custom,
                  backgroundColor: Colors.transparent,
                  customPath: [.close()],
                  customPathSize: Size(10, 10),
                ),
                child: Text(
                  "History",
                  style: .new(fontWeight: .bold, fontSize: 23),
                ),
              ),
            ),
            actions: [
              CNPopupMenuButton.icon(items: [
                CNPopupMenuItem(label: "Deselect All", enabled: selections.containsValue(true)),
                CNPopupMenuItem(label: "Select All", enabled: selections.containsValue(false)),
              ], buttonIcon: CNSymbol("ellipsis", size: 16),
                onSelected: (selectedItem) {
                  switch (selectedItem) {
                    case 0:
                      selections.updateAll((_, _) {
                        return false;
                      });
                      setState(() {});
                      break;
                    case 1:
                      selections.updateAll((_, _) {
                        return true;
                      });
                      setState(() {});
                      break;
                  }
                },
              ),
              SizedBox(width: 10),
              GlassButton(
                SFSymbolName: "xmark",
                size: 17,
                onPressed: () {
                  if (Navigator.canPop(context)) Navigator.of(context).pop();
                },
              ),
            ],
            actionsPadding: const EdgeInsetsDirectional.only(end: 15),
            titleSpacing: 25,
          ),
          body: Padding(
            padding: .symmetric(horizontal: 15),
            child: Stack(
              alignment: .bottomCenter,
              children: [
                FutureBuilder(
                  future: invites, builder: (context, snapshot) {
                  if (snapshot.connectionState == .waiting) {
                    return InSyncLogoSpinner();
                  } else if (snapshot.connectionState == .done) {
                    if (snapshot.hasError) {
                      return
                        EmptyFallback(icon: Icon(
                          CupertinoIcons.clear_circled,
                          size: 56,
                        ),
                          spacing: 10,
                          child: Text(
                              snapshot.error.toString()
                          ),
                        );
                    }

                    if (selections.keys.isEmpty) {
                      return EmptyFallback(
                        icon: Icon(
                          CupertinoIcons.clock_fill,
                          size: 56,
                        ),
                        spacing: 10,
                        child: Text("Invites you create will show up here"),
                      );
                    }

                    return
                      ListView(
                        padding: .only(bottom: MediaQuery
                            .of(context)
                            .viewInsets
                            .bottom + 60),
                        children: [
                          InSyncList(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            items: [
                              ...(selections.keys.map((value) {
                                return
                                  InSyncListItem(
                                      title:
                                      value.id,
                                      subtext: "Expires ${DateFormat.yMMMd().format(value.expiryDate)}",

                                      onTap: () {
                                        setState(() {
                                          selections[value] = !selections[value]!;
                                        });
                                      },
                                      leadingAccessory: InSyncCheckbox(
                                          color: InSyncColors.red,
                                          value: selections[value]!,
                                          onChanged: (_) {
                                            selections[value] = !selections[value]!;
                                            setState(() {});
                                          }
                                      )
                                  );
                              })),
                            ],
                          ),
                        ],
                      );
                  } else {
                    return Container();
                  }
                  }),
                SizedBox(
                  height: 160,
                  child: Stack(
                    children: [
                      IgnorePointer(
                          child: Inspire.backdropBlur(config: InspireBlurConfig.bottomToTop(sigma: 20)
                          )
                      ),
                    ],
                  ),
                ),
                SafeArea(
                    child: ActionButton(
                        label: "Invalidate",
                        color: InSyncColors.red,
                        onPressed: selections.containsValue(true) ? () {

                          int selected = selections.values.expand(((element) => element ? [1] : .empty())).length;

                          CNAlert.show<String>(context: context, actions: [
                            CNAlertAction(label: "Cancel", isCancel: true),
                            CNAlertAction(label: "Delete", value: 'delete',  isDestructive: true)
                          ],
                            title: "Delete $selected Invite${selected == 1 ? "" : "s"}?",
                            message: "Are you sure you want to delete the selected invites? "
                                "You'll need to re-create those invites if you change your mind."
                          ).then((onValue) {
                            if (onValue?.value == 'delete') {
                              service.deleteInvites(selections.entries.expand<Invite>((val) => val.value == true ? [val.key] : .empty()).toList()).then((_) {
                                setState(() {
                                  selections.removeWhere((_, value) => value == true);
                                });
                              });
                            }
                          }).onError((_, error) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  GlassSnackBar(text: error.toString(),
                                    color: InSyncColors.red,));
                            }
                          });

                        } : null
                    )
                ),
              ],
            )
          )
        )
      )
    );
  }
}