import 'dart:io';

import 'package:cupertino_native_better/cupertino_native.dart'
    hide LiquidGlassContainer;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:insync/model/user.dart';
import 'package:insync/screens/invite/invite_sheet.dart';
import 'package:insync/screens/project/image_editor.dart';
import 'package:insync/services/user_service.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/widgets/common/GlassSnackBar.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';
import 'package:insync/widgets/common/text_field.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';
import 'package:path_provider/path_provider.dart';

class ProfileEditSheet extends StatefulWidget {
  final UserModel user;

  const ProfileEditSheet({super.key, required this.user});

  @override
  State<ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends State<ProfileEditSheet> {
  final UserService _userService = UserService();
  late final _nameController = TextEditingController(text: widget.user.name);

  late final Future<void> _imageLoad = _loadCurrentImage();
  File? _currentImage; // the picture the user already has
  File? _pickedImage; // a new one, only this gets uploaded
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentImage() async {
    final url = widget.user.profileImageUrl;
    if (url == null || url.isEmpty) return;
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) return;
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/profile_${widget.user.id}.jpg');
      await file.writeAsBytes(response.bodyBytes);
      _currentImage = file;
    } catch (e) {
      debugPrint('Load profile image failed: $e');
    }
  }

  void _showError(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(GlassSnackBar(text: text, color: InSyncColors.red));
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showError("Please enter your name.");
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _userService.updateProfile(name: name, image: _pickedImage);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('Update profile failed: $e');
      if (mounted) _showError("Failed to update your profile.");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = MediaQuery.of(context).platformBrightness == .dark;
    final shade = isDark ? 0.09 : 0.86;

    return ConstrainedBox(
      constraints: .tightForFinite(height: 690),
      child: Container(
        decoration: BoxDecoration(borderRadius: .all(.circular(35))),
        clipBehavior: .hardEdge,
        child: Scaffold(
          backgroundColor: colors.secondaryContainer.withValues(
            alpha: 1,
            red: shade,
            green: shade,
            blue: shade,
          ),
          appBar: AppBar(
            centerTitle: false,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 75,
            automaticallyImplyLeading: false,
            title: GlassFriendlyBoundary(
              child: Text(
                "Edit Profile",
                style: .new(fontWeight: .bold, fontSize: 23),
              ),
            ),
            actions: [
              _isSaving
                  ? const SizedBox(
                      width: 35,
                      height: 35,
                      child: InSyncLogoSpinner(),
                    )
                  : NativeLiquidGlassUtils.supportsLiquidGlass
                  ? CNButton.icon(
                      icon: CNSymbol("checkmark", size: 18),
                      onPressed: _save,
                      enabled: _nameController.text.trim().isNotEmpty,
                      config: .new(interaction: true, style: .prominentGlass),
                    )
                  : IconButton.filled(
                      tooltip: 'Save',
                      icon: const Icon(Icons.check, color: Colors.white),
                      onPressed: _save,
                    ),
              const SizedBox(width: 10),
              GlassButton(
                SFSymbolName: "xmark",
                onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
              ),
            ],
            actionsPadding: const EdgeInsetsDirectional.only(end: 15),
            titleSpacing: 25,
          ),
          body: FutureBuilder(
            future: _imageLoad,
            builder: (context, snapshot) {
              if (snapshot.connectionState == .waiting) {
                return const Center(child: InSyncLogoSpinner());
              }
              return ListView(
                padding: const .fromLTRB(15, 15, 15, 15),
                children: [
                  Center(
                    child: ImageEditor(
                      width: 125,
                      height: 125,
                      showRemoveButton: false,
                      imageFile: _pickedImage ?? _currentImage,
                      onPicked: (file) => setState(() => _pickedImage = file),
                      onRemove: () => setState(() => _pickedImage = null),
                    ),
                  ),
                  const SizedBox(height: 24),
                  GlassFriendlyBoundary(
                    child: SizedBox(
                        height: 50,
                      child: ActionTextField(
                        glassEffect: false,
                        hint: "Name",
                        backgroundColor: colors.secondaryContainer,
                        controller: _nameController,
                        textInputAction: TextInputAction.done,
                        onSubmit: (_) => _save(),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
