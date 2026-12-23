
import 'package:cupertino_native_better/components/action_sheet.dart';
import 'package:cupertino_native_better/components/alert.dart';
import 'package:cupertino_native_better/components/pop_up_button.dart';
import 'package:cupertino_native_better/components/popup_menu_button.dart';
import 'package:cupertino_native_better/utils/native_context_menu.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:insync/main.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/profile_edit.dart';
import 'package:insync/widgets/common/modal.dart';
import 'package:insync/widgets/common/placeholder_icon.dart';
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
import 'package:native_liquid_glass/native_liquid_glass.dart'
    show LiquidGlassContainer;
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {

  const SettingsPage({super.key});

  @override
  State<StatefulWidget> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  late final Future<SharedPreferences> prefs;

  final UserService _userService = UserService();
  final GlobalKey _logoutKey = GlobalKey();
  late Future<UserModel> _userFuture = _userService.getUserbyId(
  FirebaseAuth.instance.currentUser!.uid,
);

  @override
  void initState() {
    super.initState();
    prefs = SharedPreferences.getInstance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == .dark
          ? Theme.of(context).colorScheme.secondaryContainer
                .withValues(alpha: 1, red: 0.09, green: 0.09, blue: 0.09)
          : Theme.of(context).colorScheme.secondaryContainer
                .withValues(alpha: 1, red: 0.86, green: 0.86, blue: 0.86),
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        systemOverlayStyle: Theme.of(context).brightness == .light
            ? .dark
            : .light,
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
              spacing: 20,
              children: [
                FutureBuilder(
                  future: _userFuture,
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
                            onTap: () async {
                              final user = snapshot.data;
                              if (user == null) return;

                              final saved = await showAdaptiveModalSheet(
                                context,
                                (_) => ProfileEditSheet(user: user),
                              );

                              if (saved == true && mounted) {
                                setState(() {
                                  // use the variable your FutureBuilder has in `future:`
                                  _userFuture = UserService().getUserbyId(
                                    user.id,
                                  );
                                });
                              }
                            },
                            leadingAccessory: Container(
                              padding: .all(2),
                              child: snapshot.data?.profileImageUrl != null
                                  ? ClipOval(
                                      child: Image.network(
                                        snapshot.data!.profileImageUrl!,
                                        width: 46,
                                        height: 46,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : const PlaceholderIcon(),
                            ),
                          ),
                          InSyncListItem(
                            key: _logoutKey,
                            onTap: () async {
                              final box =
                                  _logoutKey.currentContext?.findRenderObject()
                                      as RenderBox?;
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
                                    value: "confirm",
                                  ),
                                ],
                              );

                              if (result == "confirm") {
                                if (kDebugMode) {
                                  print("Signed out");
                                }
                                FirebaseAuth.instance.signOut().then((_) {
                                  if (context.mounted) {
                                    Navigator.pushAndRemoveUntil(
                                      context,
                                      MaterialPageRoute(
                                        builder: (BuildContext context) =>
                                            OnboardingScreen(),
                                      ),
                                      (_) => false,
                                    );
                                  }
                                });
                              }
                            },
                            spacing: 0,
                            bottomAccessory: Row(
                              spacing: 10,
                              children: [
                                Text(
                                  "Log out",
                                  style: .new(
                                    color: InSyncColors.red,
                                    fontWeight: .w500,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    } else if (snapshot.connectionState == .waiting) {
                      return Expanded(
                        child: Center(child: InSyncLogoSpinner()),
                      );
                    } else {
                      return EmptyFallback(child: Text("An Error has occured"));
                    }
                  },
                ),
                FutureBuilder(
                  future: prefs,
                  builder: (context, asyncSnapshot) {
                    if (asyncSnapshot.connectionState == .waiting) {
                      return Center(child: InSyncLogoSpinner());
                    } else {
                      return InSyncList(
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        items: [
                          InSyncListItem(
                            title: "Appearance",
                            spacing: 10,
                            leadingAccessory: Image.asset(
                              'assets/images/icons/settings_icon_1.png',
                              width: 30,
                              fit: .contain,
                            ),
                            trailingAccessory: SizedBox(
                              height: 20,
                              child: CNPopUpButton<String>(
                                tint: Theme.of(context).colorScheme.onSurface,
                                items: [
                                  CNPopUpButtonItem(
                                    value: "system",
                                    label: 'System',
                                  ),
                                  CNPopUpButtonItem(
                                    value: "light",
                                    label: 'Light',
                                  ),
                                  CNPopUpButtonItem(
                                    value: "dark",
                                    label: 'Dark',
                                  ),
                                ],
                                value:
                                    asyncSnapshot.data?.getString(
                                      'appearance',
                                    ) ??
                                    'system',
                                onChanged: (change) {
                                  prefs.then((pref) {
                                    pref
                                        .setString('appearance', change)
                                        .then((_) => setState(() {}));
                                    switch (change) {
                                      case 'system':
                                        appearanceNotifier.value = .system;
                                      case 'light':
                                        appearanceNotifier.value = .light;
                                      case 'dark':
                                        appearanceNotifier.value = .dark;
                                    }
                                    setState(() {});
                                  });
                                },
                              ),
                            ),
                          ),
                          InSyncListItem(
                            title: "Week Start",
                            spacing: 10,
                            leadingAccessory: Image.asset(
                              'assets/images/icons/settings_icon_2.png',
                              width: 30,
                              fit: .contain,
                            ),
                            trailingAccessory: SizedBox(
                              height: 20,
                              child: CNPopUpButton<String>(
                                tint: Theme.of(context).colorScheme.onSurface,
                                items: [
                                  CNPopUpButtonItem(
                                    value: "system",
                                    label: 'System',
                                  ),
                                  CNPopUpButtonItem(
                                    value: "sun",
                                    label: 'Sunday',
                                  ),
                                  CNPopUpButtonItem(
                                    value: "mon",
                                    label: 'Monday',
                                  ),
                                  CNPopUpButtonItem(
                                    value: "tue",
                                    label: 'Tuesday',
                                  ),
                                  CNPopUpButtonItem(
                                    value: "wed",
                                    label: 'Wednesday',
                                  ),
                                  CNPopUpButtonItem(
                                    value: "thurs",
                                    label: 'Thursday',
                                  ),
                                  CNPopUpButtonItem(
                                    value: "fri",
                                    label: 'Friday',
                                  ),
                                  CNPopUpButtonItem(
                                    value: "sat",
                                    label: 'Saturday',
                                  ),
                                ],
                                value:
                                    asyncSnapshot.data?.getString(
                                      'calendarWeek',
                                    ) ??
                                    'system',
                                onChanged: (change) {
                                  prefs.then((pref) {
                                    setState(() {
                                      pref.setString('calendarWeek', change);
                                    });
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),
                InSyncList(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  items: [
                    InSyncListItem(
                      title: "About",
                      spacing: 10,
                      leadingAccessory: Image.asset(
                        'assets/images/icons/settings_icon_4.png',
                        width: 30,
                        fit: .contain,
                      ),
                      onTap: () {
                        CNAlert.show(
                          title: "InSync",
                          message:
                              "Your ultimate ticket manager for your company.\n\nVersion ${0.1}",
                          context: context,
                          actions: [
                            CNAlertAction(label: "Close", isCancel: true),
                            CNAlertAction(
                              label: "View License",
                              value: 'license',
                            ),
                          ],
                        ).then((result) {
                          if (result.toString() == 'license' &&
                              context.mounted) {
                            showLicensePage(
                              context: context,
                              applicationName: "InSync",
                              applicationVersion: '0.1',
                              applicationIcon: Image.asset(
                                'assets/images/logo.png',
                                width: 80,
                                fit: .contain,
                              ),
                            );
                          }
                        });
                      },
                    ),
                  ],
                ),
                InSyncList(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  items: [
                    InSyncListItem(
                      title: "View License",
                      spacing: 10,
                      leadingAccessory: Image.asset(
                        'assets/images/icons/settings_icon_3.png',
                        width: 30,
                        fit: .contain,
                      ),
                      onTap: () {
                        showLicensePage(
                          context: context,
                          applicationName: "InSync",
                          applicationVersion: '0.1',
                          applicationIcon: Image.asset(
                            'assets/images/logo.png',
                            width: 80,
                            fit: .contain,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
