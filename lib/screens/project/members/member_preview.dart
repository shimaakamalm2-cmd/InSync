import 'package:flutter/material.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/invite/invite_sheet.dart' hide GlassButton;
import 'package:insync/screens/project/project_creation.dart';


class MemberPreviewSheet extends StatelessWidget {
  const MemberPreviewSheet({super.key, required this.user});
  final UserModel user;

 @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: .tightForFinite(height: 285) ,
      child: Container(
        decoration: BoxDecoration(borderRadius: .all(.circular(35))),
        clipBehavior: .hardEdge,
        child: Scaffold(
          backgroundColor: MediaQuery.of(context).platformBrightness == .dark
              ? Theme.of(context).colorScheme.secondaryContainer
                    .withValues(alpha: 1, red: 0.09, green: 0.09, blue: 0.09)
              : Theme.of(context).colorScheme.secondaryContainer
                    .withValues(alpha: 1, red: 0.86, green: 0.86, blue: 0.86),
          appBar: AppBar(
            centerTitle: false,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 75,
            automaticallyImplyLeading: false,
            title: Padding(
              padding: .only(bottom: 2),
              child: GlassFriendlyBoundary(
                child: Text(
                  "Preview",
                  style: .new(fontWeight: .bold, fontSize: 23),
                ),
              ),
            ),
            actions: [
              GlassButton(
                SFSymbolName: "xmark",
                fallbackIcon: Icons.close,
                iconSize: 17,
                onPressed: (){
                        if (Navigator.canPop(context)) Navigator.of(context).pop();
                      },
              ),
            ],
            actionsPadding: const EdgeInsetsDirectional.only(end: 15),
            titleSpacing: 25,
          ),
                    body: Padding(
            padding: .symmetric(horizontal: 15),
            child: Column(
              children: [
                Row(
                  spacing: 15,
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundImage: AssetImage(user.profileImageUrl ?? "assets/images/logo.png"),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(user.name, style: .new(fontWeight: .bold, fontSize: 20)),
                          Text(user.email, style: .new(fontSize: 14)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                GestureDetector(
                  onTap: () {
                    // remove the user from project
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const .all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: .circular(25),
                    ),
                    child: const Text(
                      "Remove",
                      style: .new(fontWeight: .w500, color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}