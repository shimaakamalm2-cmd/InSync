import 'package:flutter/foundation.dart';
import 'package:inspire_blur/inspire_blur.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/button.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';
import 'package:flutter/material.dart';

import '../../colors.dart';
import '../../widgets/common/checkbox.dart';

class InviteHistory extends StatefulWidget {

  const InviteHistory({super.key});

  @override
  State<StatefulWidget> createState() => _InviteHistoryState();
}

class _InviteHistoryState extends State<InviteHistory> {

  late bool val = false;

  @override
  Widget build(BuildContext context) {

    return ConstrainedBox(
      constraints: .tight(.fromHeight(430)),
      child: Container(
        decoration: BoxDecoration(borderRadius: .all(.circular(35))),
        clipBehavior: .hardEdge,
        child: Scaffold(

          extendBody: true,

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
            actions: [],
            actionsPadding: const EdgeInsetsDirectional.only(end: 15),
            titleSpacing: 25,
          ),
          body: Padding(
            padding: .symmetric(horizontal: 15),
            child: Stack(
                  alignment: .bottomCenter,
                  children: [
                    ListView(
                      padding: .only(bottom: MediaQuery.of(context).viewInsets.bottom + 60),
                      children: [
                        InSyncList(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          items: [
                            InSyncListItem(
                                title: "AAA",
                                leadingAccessory:
                                InSyncCheckbox(color: InSyncColors.red, value: val, onChanged: (_) {
                                  val = !val;
                                  if (kDebugMode) print(val);
                                  setState(() {});
                                  if (kDebugMode) print("Hello");
                                })
                            ),
                            InSyncListItem(
                                title: "AAA",
                                leadingAccessory:
                                InSyncCheckbox(color: InSyncColors.red, value: val, onChanged: (_) {
                                  val = !val;
                                  if (kDebugMode) print(val);
                                  setState(() {});
                                  if (kDebugMode) print("Hello");
                                })
                            ),
                            InSyncListItem(
                                title: "AAA",
                                leadingAccessory:
                                InSyncCheckbox(color: InSyncColors.red,  value: val, onChanged: (_) {
                                  val = !val;
                                  if (kDebugMode) print(val);
                                  setState(() {});
                                  if (kDebugMode) print("Hello");
                                })
                            ),
                            InSyncListItem(
                                title: "AAA",
                                leadingAccessory:
                                InSyncCheckbox(color: InSyncColors.red, value: val, onChanged: (_) {
                                  val = !val;
                                  if (kDebugMode) print(val);
                                  setState(() {});
                                  if (kDebugMode) print("Hello");
                                })
                            ),
                            InSyncListItem(
                                title: "AAA",
                                leadingAccessory:
                                InSyncCheckbox(color: InSyncColors.red, value: val, onChanged: (_) {
                                  val = !val;
                                  if (kDebugMode) print(val);
                                  setState(() {});
                                  if (kDebugMode) print("Hello");
                                })
                            ),
                            InSyncListItem(
                                title: "AAA",
                                leadingAccessory:
                                InSyncCheckbox(color: InSyncColors.red, value: val, onChanged: (_) {
                                  val = !val;
                                  if (kDebugMode) print(val);
                                  setState(() {});
                                  if (kDebugMode) print("Hello");
                                })
                            ),

                          ],
                        ),
                      ],
                    ),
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
                            onPressed: (){}
                        )
                    ),
                  ],
                )
            ),
          )
        ),
    );
  }
}