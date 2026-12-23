import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cupertino_native_better/cupertino_native.dart'
    hide LiquidGlassContainer;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/services/user_service.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/invite/invite_sheet.dart';
import 'package:insync/screens/project/image_editor.dart';
import 'package:insync/services/project_service.dart';
import 'package:insync/widgets/common/GlassSnackBar.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';
import 'package:insync/widgets/common/text_field.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class ProjectEditSheet extends StatefulWidget {

  final Project project;

  const ProjectEditSheet({super.key, required this.project});

  @override
  State<ProjectEditSheet> createState() => _ProjectEditSheetState();
}

class _ProjectEditSheetState extends State<ProjectEditSheet> {
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final ProjectService _projectService = ProjectService();
  final UserService _userService = UserService();
  
  Future<void>? _projectImageLoadFuture;
  File? _projectImage;
  
  final GlobalKey removeButtonKey = GlobalKey();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _projectImageLoadFuture = widget.project.imageUrl != null ? http.get(Uri.parse(widget.project.imageUrl!)).then((value) async {
      final directory = await getTemporaryDirectory();
      await Directory('${directory.path}/images/').create(recursive: true);
      _projectImage = File("${directory.path}/images/${widget.project.projId}.${value.headers['content-type']?.substring(6)}",)..create(recursive: true)..writeAsBytes(value.bodyBytes);
    }).onError((_,_) {}) : null;

    _nameController.text = widget.project.name;
    _descriptionController.text = widget.project.description;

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
    ScaffoldMessenger.of(context).showSnackBar(
      GlassSnackBar(text: text, color: InSyncColors.red),
    );
  }

  Future<void> _updateProject() async {
    if (_isSaving) return; // ignore double taps

    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();

    if (name.isEmpty) {
      _showError("Please enter a project name.");
      return;
    }

    setState(() => _isSaving = true);
    try {
      final user = await _userService.getUserbyId(FirebaseAuth.instance.currentUser!.uid);
      if (!mounted) return;

      //only admins and dep heads create projects , employees are added to them
      if (user.role == UserRole.employee) {
        _showError("Only admins and department heads can create projects.");
        return;
      }

      await _projectService.updateProject(
        user.orgId,
        widget.project.projId,
        _nameController.text,
        _descriptionController.text,
        _projectImage
      );
      if (!mounted) return;

      Navigator.of(context).pop();
    } catch (e, st) {
      debugPrint('Create project failed: $e\n$st');
      if (mounted) _showError("Failed to update the project.");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: .tightForFinite(
        height:
        MediaQuery.of(context).size.height -
            MediaQuery.of(context).viewPadding.top -
            10,
      ),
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
                    'Edit "${_nameController.text}"',
                  style: .new(fontWeight: .bold, fontSize: 23),
                ),
              ),
            ),
            actions: [
              //sf symbols only render on ios , android gets a material icon button
              _isSaving
                  ? const SizedBox(
                width: 35,
                height: 35,
                child: InSyncLogoSpinner(),
              )
                  : NativeLiquidGlassUtils.supportsLiquidGlass
                  ? CNButton.icon(
                icon: CNSymbol("checkmark", size: 18),
                onPressed: _updateProject,
                enabled: _nameController.text.isNotEmpty,
                config: .new(interaction: true, style: .prominentGlass),
              )
                  : IconButton.filled(
                tooltip: 'Create',
                icon: const Icon(Icons.check, color: Colors.white),
                onPressed: _updateProject,
              ),
              SizedBox(width: 10),
              GlassButton(
                SFSymbolName: "xmark",
                onPressed: _isSaving ? null : () {
                  if (Navigator.canPop(context)) Navigator.of(context).pop();
                },
              ),
            ],
            actionsPadding: const EdgeInsetsDirectional.only(end: 15),
            titleSpacing: 25,
          ),
          body: FutureBuilder(
                future: _projectImageLoadFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == .waiting) {
                    return Center(
                      child: InSyncLogoSpinner(),
                    );
                  } else {

                    return ListView(
                      padding: .fromLTRB(15, 0, 15, 15),
                      children: [
                        Column(
                          children: [
                            const SizedBox(height: 15),
                            Center(
                              child: ImageEditor(
                                width: 125,
                                height: 125,
                                showRemoveButton: false,
                                imageFile: _projectImage,
                                onPicked: (file) => setState(() => _projectImage = file),
                                onRemove: () => setState(() => _projectImage = null),
                              ),
                            ),
                            const SizedBox(height: 15),
                            GlassFriendlyBoundary(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(
                                        border: .all(
                                            width: 3,
                                            color: Theme.of(context).colorScheme.onSurfaceVariant.withAlpha(40)
                                        ),
                                        borderRadius: .all(.circular(30))
                                    ),
                                    child: ActionTextField(
                                      glassEffect: false,
                                      hint: "Name",
                                      controller: _nameController,
                                      textInputAction: TextInputAction.next,
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  Container(
                                    decoration: BoxDecoration(
                                        border: .all(
                                            width: 3,
                                            color: Theme.of(context).colorScheme.onSurfaceVariant.withAlpha(40)
                                        ),
                                      borderRadius: .all(.circular(30))
                                    ),
                                    child: ActionTextField(
                                      glassEffect: false,
                                      hint: "Describe what your project is about here",
                                      minlines: 6,
                                      maxlines: 6,
                                      controller: _descriptionController,
                                      textInputAction: TextInputAction.done,
                                      onSubmit: (_) => _updateProject(),
                                    ),
                                  ),
                                  const SizedBox(height: 26),

                                  InSyncList(
                                    physics: NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    items: [
                                      InSyncListItem(
                                        key: removeButtonKey,
                                        spacing: 0,
                                        onTap: () async {
                                          
                                          final box = removeButtonKey.currentContext?.findRenderObject() as RenderBox?;
                                          final anchorRect = box == null
                                              ? null
                                              : box.localToGlobal(Offset.zero) & box.size;
                                          
                                          final result = await CNActionSheet.show<String>(
                                              context: context,
                                              title: 'Delete ${widget.project.name}',
                                              message: 'Are you sure you want to discard this project? This action cannot be undone.',
                                              anchorRect: anchorRect,
                                              actions: [
                                                CNActionSheetAction(label: "Cancel"),
                                                CNActionSheetAction(
                                                    label: "Delete",
                                                    isDestructive: true,
                                                    value: "confirm"
                                                ),
                                              ]
                                          );

                                          if (result  == "confirm") {
                                            _projectService.deleteProject((await _userService.getUserbyId(FirebaseAuth.instance.currentUser!.uid)).orgId, widget.project.projId).then((_) {
                                              if (context.mounted) {
                                                Navigator.pop(context);
                                                Navigator.maybePop(context);
                                              }
                                            });
                                          }
                                        },
                                        bottomAccessory:
                                          Text("Remove",
                                            style: .new(color: InSyncColors.red, fontSize: 16, fontWeight: .w500),
                                          ),
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                }),
          )
        ),
    );
  }
}

