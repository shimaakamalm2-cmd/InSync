
import 'package:cupertino_native_better/components/action_sheet.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:insync/Theme/colors.dart';
import 'package:insync/screens/auth-screens/onboarding_screen.dart';
import 'package:insync/screens/fallbacks/empty_fallback.dart';
import 'package:insync/screens/project/project_creation.dart';
import 'package:insync/services/user_service.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart' show LiquidGlassContainer;

class SettingsPage extends StatelessWidget {

  final UserService _userService = UserService();
  final GlobalKey _logoutKey = GlobalKey();

  SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: MediaQuery.of(context).platformBrightness == .dark
          ? Theme.of(context).colorScheme.secondaryContainer
          .withValues(alpha: 1, red: 0.09, green: 0.09, blue: 0.09)
          : Theme.of(context).colorScheme.secondaryContainer
          .withValues(alpha: 1, red: 0.86, green: 0.86, blue: 0.86),
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        systemOverlayStyle: MediaQuery.of(context).platformBrightness == .light ? .dark : .light,
        // Stops that weird primary color bleeding when scrolling.
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 65,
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
              "Settings",
              style: .new(fontWeight: .bold, fontSize: 23),
            ),
          ),
        ),
        actions: [
          GlassButton(
            SFSymbolName: "xmark",
            iconSize: 17,
            onPressed: () {
              if (Navigator.canPop(context)) Navigator.of(context).pop();
            },
          ),
        ],
        actionsPadding: const EdgeInsetsDirectional.only(end: 15),
        titleSpacing: 25,
      ),

      body: ListView(
        children: [
          Padding(
            padding: const .fromSTEB(15, 5, 15, 0),
            child: Column(
              children: [
                FutureBuilder(
                    future: _userService.getUserbyId(FirebaseAuth.instance.currentUser!.uid),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return InSyncList(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            items: [
                              InSyncListItem(
                                boldTitle: true,
                                spacing: 10,
                                title: snapshot.data?.name,
                                subtext: FirebaseAuth.instance.currentUser?.email,
                                leadingAccessory: Container(
                                    padding: .all(2),
                                    child: snapshot.data!.profileImageUrl != null ? Image.network(snapshot.data!.profileImageUrl!, width: 46, height: 46) : DottedBorder(
                                      options: CircularDottedBorderOptions(
                                        color: Theme.of(context).colorScheme.onSurface,
                                        strokeWidth: 3,
                                        dashPattern: [13,11]
                                      ),
                                      child: Padding(
                                        padding: .all(8),
                                        child: SizedBox(
                                          width: 28,
                                          height: 28,
                                        )
                                      ),
                                    )),
                              ),
                              InSyncListItem(
                                key: _logoutKey,
                                onTap: () async {

                                  final box = _logoutKey.currentContext?.findRenderObject() as RenderBox?;
                                  final anchorRect = box == null
                                      ? null
                                      : box.localToGlobal(Offset.zero) & box.size;

                                  final result = await CNActionSheet.show<String>(
                                      context: context,
                                      title: 'Are you sure you want to log out?',
                                      message: 'Are you sure you want to log out?',
                                      anchorRect: anchorRect,
                                      actions: [
                                        CNActionSheetAction(label: "Cancel"),
                                        CNActionSheetAction(
                                            label: "Confirm",
                                            isDestructive: true,
                                            value: "confirm"
                                        ),
                                      ]
                                  );

                                  if (result  == "confirm") {
                                    if (kDebugMode) {
                                      print("Signed out");
                                    }
                                    FirebaseAuth.instance.signOut().then((_) {
                                      if (context.mounted) {
                                        Navigator.pushAndRemoveUntil(
                                            context,
                                            MaterialPageRoute(builder: (BuildContext context) => OnboardingScreen()),
                                            (_) => false
                                        );
                                      }
                                    });
                                  }
                                },
                                spacing: 0,
                                bottomAccessory:
                                Row(
                                  spacing: 10,
                                  children: [
                                    Text("Log out",
                                      style: .new(color: InSyncColors.red, fontWeight: .w500, fontSize: 16),
                                    ),
                                  ],
                                ),
                              ),
                            ]
                        );
                      } else if (snapshot.connectionState == .waiting) {
                        return Expanded(
                          child: Center(
                            child: InSyncLogoSpinner(),
                          ),
                        );
                      } else {
                        return EmptyFallback(
                          child: Text("An Error has occured"),
                        );
                      }
                    })
              ],
            ),
          ),
        ]
      ),
    );
  }
}