import 'package:cupertino_native_better/components/popup_menu_button.dart';
import 'package:cupertino_native_better/style/sf_symbol.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/fallbacks/empty_fallback.dart';
import 'package:insync/screens/project/members/add_member.dart';
import 'package:insync/screens/project/members/all_members.dart';
import 'package:insync/screens/project/members/member_preview.dart';
import 'package:insync/screens/project/members/top_contributors.dart';
import 'package:insync/services/project_service.dart';
import 'package:insync/services/user_service.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/widgets/common/GlassSnackBar.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';
import 'package:insync/widgets/common/modal.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

class MembersScreen extends StatefulWidget {
  final Project project;

  const MembersScreen({super.key, required this.project});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final ProjectService _projectService = ProjectService();
  final UserService _userService = UserService();

  late final Future<ColorScheme> _backgroundColors =
      ColorScheme.fromImageProvider(
        provider: widget.project.imageUrl != null ? Image.network(widget.project.imageUrl!).image : Image.asset('assets/images/placeholder_narcissist_2.png').image,
        brightness: .dark,
      );

  //the org of the signed in user , the project lives inside it
  //cached after the first success , a failed lookup is retried on the next refresh
  Future<String>? _orgIdFuture;
  Future<String> get _orgId => _orgIdFuture ??= _userService
      .getUserbyId(FirebaseAuth.instance.currentUser!.uid)
      .then((user) => user.orgId)
      .catchError((Object e) {
        _orgIdFuture = null;
        throw e;
      });

  late Future<List<UserModel>> _members = _loadMembers();

  Future<List<UserModel>> _loadMembers() async {
    final orgId = await _orgId;
    final ids = await _projectService.getMemberIds(
      orgId,
      widget.project.projId,
    );
    return _userService.getUsersByIds(ids);
  }

  Future<void> _reload() {
    final members = _loadMembers();
    //block body : setState must not return the future
    setState(() {
      _members = members;
    });
    return members;
  }

  void _showMessage(String text, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      GlassSnackBar(
        text: text,
        color: isError ? InSyncColors.red : InSyncColors.primary,
      ),
    );
  }

  Future<void> _openAddMembers() async {
    final current = await _members.catchError((_) => <UserModel>[]);
    if (!mounted) return;

    final selected = await showAdaptiveModalSheet(
      context,
      (_) => AddMemberSheet(excludeIds: {for (final u in current) u.id}),
    );
    if (selected is! List<UserModel> || selected.isEmpty) return;

    try {
      await _projectService.addMembers(
        await _orgId,
        widget.project.projId,
        [for (final user in selected) user.id],
      );
    } catch (e) {
      debugPrint('Add members failed: $e');
      _showMessage("Couldn't add the members. Please try again.", isError: true);
      return;
    }
    if (mounted) _reload();
  }

  Future<void> _removeMember(UserModel user) async {
    try {
      await _projectService.removeMember(
        await _orgId,
        widget.project.projId,
        user.id,
      );
    } catch (e) {
      debugPrint('Remove member failed: $e');
      _showMessage("Couldn't remove ${user.name}. Please try again.", isError: true);
      rethrow; // lets the preview sheet stay open
    }
    _showMessage('${user.name} was removed from the project.');
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          // light background ting
          Positioned.fill(
            child: FutureBuilder(
              future: _backgroundColors,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          snapshot.data!.primary,
                          Theme.of(context).scaffoldBackgroundColor,
                        ],
                        center: .center,
                        radius: 0.8,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: PreferredSize(
              preferredSize: .fromHeight(70),
              child: Container(
                padding: .symmetric(horizontal: 15),

                child: AppBar(
                  centerTitle: false,
                  backgroundColor: Colors.transparent,
                  systemOverlayStyle: MediaQuery.of(context).platformBrightness == .light ? .dark : .light,
                  automaticallyImplyLeading: NativeLiquidGlassUtils.supportsLiquidGlass ? false : true,
                  toolbarHeight: 65,

                  leadingWidth: 45,
                  titleSpacing: 13,

                  title: Text(
                    "Members",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  leading: NativeLiquidGlassUtils.supportsLiquidGlass
                      ? LiquidGlassButton.icon(
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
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
                    _EditMembersMenu(onAddMember: _openAddMembers),
                  ],
                ),
              )
            ),
            body: RefreshIndicator(
              onRefresh: _reload,
              child: FutureBuilder<List<UserModel>>(
                future: _members,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == .waiting &&
                      !snapshot.hasData) {
                    return const Center(child: InSyncLogoSpinner());
                  }
                  if (snapshot.hasError) {
                    debugPrint('Load members failed: ${snapshot.error}');
                    return _ScrollableFallback(
                      icon: CupertinoIcons.xmark_circle,
                      text: "Couldn't load the members.\nPull to try again.",
                    );
                  }

                  final members = snapshot.data ?? const <UserModel>[];
                  if (members.isEmpty) {
                    return _ScrollableFallback(
                      icon: CupertinoIcons.person_2,
                      text: "No members yet.\nAdd some from the edit menu.",
                    );
                  }

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Container(
                      padding: .symmetric(horizontal: 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TopContributors(users: members),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text(
                              "All Members",
                              style: .new(
                                fontWeight: .bold,
                                fontSize: 14,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          InSyncList(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            items: AllMembersContainer.build(
                              context,
                              members,
                              onUserTap: (user) {
                                showAdaptiveModalSheet(
                                  context,
                                  (context) => MemberPreviewSheet(
                                    user: user,
                                    onRemove: () => _removeMember(user),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//keeps the fallback scrollable so pull to refresh still works
class _ScrollableFallback extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ScrollableFallback({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
        constraints: .tightFor(width: .infinity, height: MediaQuery.of(context).size.height / 1.5),
        child: Column(
          spacing: 10,
          mainAxisAlignment: .center,
          children: [
            Icon(icon, size: 76, color: Colors.white,),
            Text(text, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white), textAlign: .center,)
          ],
        ),
    );
  }
}

class _EditMembersMenu extends StatelessWidget {
  final VoidCallback onAddMember;

  const _EditMembersMenu({required this.onAddMember});

  static const _items = ['Add member'];

  void _onSelected(String label) {
    switch (label) {
      case 'Add member':
        onAddMember();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (NativeLiquidGlassUtils.supportsLiquidGlass) {
      return CNPopupMenuButton.icon(
        size: 43,
        // buttonStyle: .clearGlass,
        buttonIcon: CNSymbol('pencil', size: 16),
        items: [for (final label in _items) CNPopupMenuItem(label: label)],
        onSelected: (index) => _onSelected(_items[index]),
      );
    }

    return PopupMenuButton<String>(
      icon: const Icon(Icons.edit_outlined),
      color: const Color(0xFF1C1C1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
      ),
      onSelected: _onSelected,
      itemBuilder: (context) => [
        for (final label in _items)
          PopupMenuItem<String>(
            value: label,
            child: Text(label, style: const TextStyle(color: Colors.white)),
          ),
      ],
    );
  }
}
