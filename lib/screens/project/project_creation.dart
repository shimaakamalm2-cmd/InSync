import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cupertino_native_better/cupertino_native.dart'
    hide LiquidGlassContainer;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/material.dart';
import 'package:insync/screens/project/members/add_member.dart'
    show AddMemberSheet;
import 'package:insync/theme/colors.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/invite/invite_sheet.dart';
import 'package:insync/screens/project/dashed_circle.dart';
import 'package:insync/services/project_service.dart';
import 'package:insync/widgets/common/GlassSnackBar.dart';
import 'package:insync/widgets/common/modal.dart' show showAdaptiveModalSheet;
import 'package:insync/widgets/common/text_field.dart';
import 'package:insync/widgets/profile_stack.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

class ProjectCreationSheet extends StatefulWidget {
  const ProjectCreationSheet({super.key});
  @override
  State<ProjectCreationSheet> createState() => _ProjectCreationSheetState();
}

class _ProjectCreationSheetState extends State<ProjectCreationSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ProjectService _projectService = ProjectService();
  File? _projectImage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showError(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(GlassSnackBar(text: text, color: InSyncColors.red));
  }

  //reads the logged in user's doc to know his org , dep and role
  Future<UserModel?> _getCurrentUser() async {
    final authUser = FirebaseAuth.instance.currentUser;
    if (authUser == null) return null;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(authUser.uid)
        .get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> _saveProject() async {
    if (_isSaving) return; // ignore double taps

    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();

    if (name.isEmpty) {
      _showError("Please enter a project name.");
      return;
    }

    setState(() => _isSaving = true);
    try {
      final user = await _getCurrentUser();
      if (!mounted) return;

      if (user == null) {
        _showError("You need to be logged in to create a project.");
        return;
      }
      //only admins and dep heads create projects , employees are added to them
      if (user.role == UserRole.employee) {
        _showError("Only admins and department heads can create projects.");
        return;
      }

      await _projectService.createProject(
        user.orgId,
        name,
        description,
        user.depId, // null for the org admin
        user.id,
        image: _projectImage,
      );
      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (e, st) {
      debugPrint('Create project failed: $e\n$st');
      if (mounted) _showError("Couldn't create the project. Please try again.");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: _projectImage == null
          ? .tightForFinite(height: 460)
          : .tightForFinite(height: 530),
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
                  "Create a Project",
                  style: .new(fontWeight: .bold, fontSize: 23),
                ),
              ),
            ),
            actions: [
              //sf symbols only render on ios , android gets a material icon button
              _isSaving
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    )
                  : NativeLiquidGlassUtils.supportsLiquidGlass
                  ? CNButton.icon(
                      icon: CNSymbol("checkmark", size: 18),
                      onPressed: _saveProject,
                      enabled: _nameController.text.isNotEmpty,
                      config: .new(interaction: true, style: .prominentGlass),
                    )
                  : IconButton.filled(
                      tooltip: 'Create',
                      icon: const Icon(Icons.check, color: Colors.white),
                      onPressed: _saveProject,
                    ),
              SizedBox(width: 10),
              GlassButton(
                SFSymbolName: "xmark",
                fallbackIcon: Icons.close,
                iconSize: 17,
                onPressed: _isSaving
                    ? null
                    : () {
                        if (Navigator.canPop(context))
                          Navigator.of(context).pop();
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
                //const SizedBox(height: 15),
                Center(
                  child: DashedCircle(
                    onPicked: (file) => setState(() => _projectImage = file),
                    onRemove: () => setState(() => _projectImage = null),
                  ),
                ),
                const SizedBox(height: 8),
                GlassFriendlyBoundary(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Text(
                          "Name",
                          style: .new(
                            fontWeight: .bold,
                            fontSize: 14,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 50,
                        child: ActionTextField(
                          glassEffect: false,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .secondaryContainer,
                          hint: "Name",
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Text(
                          "Description",
                          style: .new(
                            fontWeight: .bold,
                            fontSize: 14,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 50,
                        child: ActionTextField(
                          glassEffect: false,
                          hint: "Describe what your project is about here",
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .secondaryContainer,
                          controller: _descriptionController,
                          textInputAction: TextInputAction.done,
                          onSubmit: (_) => _saveProject(),
                        ),
                      ),
                      const SizedBox(height: 26),

                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .secondaryContainer,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: InkWell(
                          onTap: () {
                            showAdaptiveModalSheet(
                              context,
                              (context) => const AddMemberSheet(),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              spacing: 5,
                              children: [
                                Icon(
                                  CupertinoIcons.add_circled_solid,
                                  size: 22,
                                ),
                                Expanded(
                                  child: Text(
                                    "Add Members",
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                ProfileStack(
                                  children: [
                                    Image.asset(
                                      "assets/images/placeholder_narcissist.png",
                                    ),
                                    Image.asset(
                                      "assets/images/placeholder_narcissist_2.png",
                                    ),
                                    Image.asset(
                                      "assets/images/placeholder_narcissist_3.png",
                                    ),
                                    Image.asset(
                                      "assets/images/placeholder_narcissist_4.png",
                                    ),
                                    Image.asset("assets/images/logo.png"),
                                    Image.asset("assets/images/logo.png"),
                                    Image.asset("assets/images/logo.png"),
                                    Image.asset("assets/images/logo.png"),
                                    Image.asset("assets/images/logo.png"),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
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

class GlassButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String? SFSymbolName;
  final IconData? fallbackIcon; // material icon used where sf symbols are not available (android)
  final double iconSize;

  const GlassButton({
    super.key,
    this.onPressed,
    this.SFSymbolName,
    this.fallbackIcon,
    this.iconSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return NativeLiquidGlassUtils.supportsLiquidGlass
        ? CNButton.icon(
            icon: CNSymbol(SFSymbolName ?? "square.dashed", size: iconSize),
            onPressed: onPressed,
          )
        : IconButton.filledTonal(
            onPressed: onPressed,
            icon: Icon(fallbackIcon ?? Icons.close),
          );
  }
}
