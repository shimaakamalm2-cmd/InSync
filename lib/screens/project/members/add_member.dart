import 'package:cupertino_native_better/cupertino_native.dart'
    hide LiquidGlassContainer;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/fallbacks/empty_fallback.dart';
import 'package:insync/screens/project/members/all_members.dart';
import 'package:insync/services/user_service.dart';
import 'package:insync/widgets/common/button.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

//lets the user pick org members , pops with the selected List<UserModel>
//excludeIds hides users that are already picked / already in the project
class AddMemberSheet extends StatefulWidget {
  final Set<String> excludeIds;
  final Set<String> initialSelectedIds;
  final Set<String>? onlyIds; // null = everyone in the org
  final String title;

  const AddMemberSheet({
    super.key,
    this.excludeIds = const {},
    this.initialSelectedIds = const {},
    this.onlyIds,
    this.title = "Add Member",
  });

  @override
  State<StatefulWidget> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<AddMemberSheet> {
  final UserService _userService = UserService();
  bool isLoading = true;
  bool hasError = false;
  List<UserModel> members = [];

  @override
  void initState() {
    super.initState();
    selectedIds.addAll(widget.initialSelectedIds);
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final user = await _userService.getUserbyId(uid);
      final result = await _userService.getAllUsersOfOrg(user.orgId);

      if (!mounted) return;
      setState(() {
        members = result
            .where(
              (u) =>
                  !widget.excludeIds.contains(u.id) &&
                  (widget.onlyIds?.contains(u.id) ?? true),// if onlyIds is null everyone passes , if it has ids only those people pass
            ).toList();
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Load org users failed: $e');
      if (!mounted) return;
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  final Set<String> selectedIds = {};

  void _toggle(String id) {
    setState(() {
      if (!selectedIds.remove(id)) selectedIds.add(id);
    });
  }

  void _addSelected() {
    final selected = members.where((u) => selectedIds.contains(u.id)).toList();
    Navigator.of(context).pop(selected);
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: .tightForFinite(height: 430),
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
                  widget.title,
                  style: .new(fontWeight: .bold, fontSize: 23),
                ),
              ),
            ),
            actions: [
              CNPopupMenuButton.icon(
                items: [
                  CNPopupMenuItem(
                    label: "Deselect All",
                    enabled: selectedIds.isNotEmpty,
                  ),
                  CNPopupMenuItem(
                    label: "Select All",
                    enabled: members.any(
                      (member) => !selectedIds.contains(member.id),
                    ),
                  ),
                ],
                buttonIcon: CNSymbol("ellipsis", size: 16),
                onSelected: (selectedItem) {
                  setState(() {
                    switch (selectedItem) {
                      case 0:
                        selectedIds.clear();
                        break;
                      case 1:
                        selectedIds.addAll(members.map((member) => member.id));
                        break;
                    }
                  });
                },
              ),
              const SizedBox(width: 10),
              //sf symbols only render on ios , android gets a material icon button

              GlassButton(
                SFSymbolName: "xmark",
                fallbackIcon: Icons.close,
                size: 17,
                onPressed: () {
                  if (Navigator.canPop(context)) Navigator.of(context).pop();
                },
              ),
            ],
            actionsPadding: const EdgeInsetsDirectional.only(end: 15),
            titleSpacing: 25,
          ),
          body: CustomScrollView(
            // padding: const EdgeInsets.symmetric(horizontal: 15),
            slivers: [
              if (!isLoading && (hasError || members.isEmpty))
              SliverFillRemaining(
                child: Padding(
                  padding: .only(bottom: 40),
                  child: Center(
                    child: EmptyFallback(
                      spacing: 10,
                      icon: Icon(CupertinoIcons.person_fill, size: 73,),
                      child: Text("No members to add", style: .new(fontSize: 16, fontWeight: .bold),),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const .symmetric(horizontal: 15),
                  child: InSyncList(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    isLoading: isLoading,
                    items: AllMembersContainer.build(
                      context,
                      members,
                      showTrailingAccessory: true,
                      selectedIds: selectedIds,
                      onToggle: _toggle,
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: ActionButton(
              label: 'Done',

              onPressed: isLoading || hasError ? null : _addSelected,
            ),
          ),
        ),
      ),
    );
  }
}

class GlassButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String? SFSymbolName;
  final IconData? fallbackIcon; // material icon used where sf symbols are not available (android)
  final double size;

  const GlassButton({
    super.key,
    this.onPressed,
    this.SFSymbolName,
    this.fallbackIcon,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    return NativeLiquidGlassUtils.supportsLiquidGlass
        ? CNButton.icon(
            icon: CNSymbol(SFSymbolName ?? "square.dashed", size: size),
            onPressed: onPressed,
          )
        : IconButton.filledTonal(
            onPressed: onPressed,
            icon: Icon(fallbackIcon ?? Icons.close),
          );
  }
}

class GlassFriendlyBoundary extends StatelessWidget {
  final Widget child;

  const GlassFriendlyBoundary({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return NativeLiquidGlassUtils.supportsLiquidGlass
        ? LiquidGlassContainer(
            config: .new(
              effect: .regular,
              shape: .custom,
              backgroundColor: Colors.transparent,

              customPath: [.close()],
              customPathSize: Size(10, 10),
            ),
            child: child,
          )
        : child;
  }
}
