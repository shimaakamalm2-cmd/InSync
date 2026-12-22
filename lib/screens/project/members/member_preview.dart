import 'package:flutter/material.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/invite/invite_sheet.dart' hide GlassButton;
import 'package:insync/screens/project/project_creation.dart';


class MemberPreviewSheet extends StatefulWidget {
  const MemberPreviewSheet({super.key, required this.user, this.onRemove});
  final UserModel user;

  //removes the user from the project , the sheet closes when it completes
  //and stays open if it throws , null hides the remove button
  final Future<void> Function()? onRemove;

  @override
  State<MemberPreviewSheet> createState() => _MemberPreviewSheetState();
}

//profile pictures can be a storage download url or a bundled asset path
ImageProvider profileImageProvider(String? url) {
  if (url == null || url.isEmpty) {
    return const AssetImage("assets/images/logo.png");
  }
  return url.startsWith('http') ? NetworkImage(url) : AssetImage(url);
}

class _MemberPreviewSheetState extends State<MemberPreviewSheet> {
  bool _removing = false;

  UserModel get user => widget.user;

  Future<void> _remove() async {
    if (_removing) return;
    setState(() => _removing = true);
    try {
      await widget.onRemove!();
      if (mounted && Navigator.canPop(context)) Navigator.of(context).pop();
    } catch (_) {
      //the caller already showed the error
    } finally {
      if (mounted) setState(() => _removing = false);
    }
  }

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
                      backgroundImage: profileImageProvider(user.profileImageUrl),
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
                if (widget.onRemove != null)
                  GestureDetector(
                    onTap: _removing ? null : _remove,
                    child: Container(
                      width: double.infinity,
                      padding: const .all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: .circular(25),
                      ),
                      child: _removing
                          ? const Center(
                              child: SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : const Text(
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