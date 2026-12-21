import 'dart:io';
import 'package:cupertino_native_better/cupertino_native.dart' hide LiquidGlassContainer;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/material.dart';
import 'package:insync/screens/invite/invite_sheet.dart';
import 'package:insync/screens/project/dashed_circle.dart';
import 'package:insync/widgets/common/text_field.dart';
import 'package:insync/widgets/profile_stack.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';


class ProjectCreationSheet extends StatefulWidget {
  const ProjectCreationSheet({super.key});
  @override
  State<StatefulWidget> createState() => _ProjectCreationSheetState();
}

class _ProjectCreationSheetState extends State<ProjectCreationSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  File? _projectImage;//ik its not used now but will be when saving

  @override
  void dispose() {
    
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: _projectImage == null ? .tightForFinite(height: 460) : .tightForFinite(height: 530),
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
              child: LiquidGlassContainer(
                config: .new(
                  effect: .regular,
                  shape: .custom,
                  backgroundColor: Colors.transparent,
                  customPath: [.close()],
                  customPathSize: Size(10, 10),
                ),
                child: Text(
                  "Create a Project",
                  style: .new(fontWeight: .bold, fontSize: 23),
                ),
              ),
            ),
            actions: [
              CNButton.icon(
                icon: CNSymbol("checkmark", size: 18),
                onPressed: () {
                  // save the project
                },
                config: .new(interaction: true, style: .prominentGlass),
              ),
              SizedBox(width: 10),
              GlassButton(
                SFSymbolName: "xmark",
                size: 17,
                onPressed: () {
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
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 50,
                        child: ActionTextField(
                          glassEffect: false,
                          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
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
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 50,
                        child: ActionTextField(
                          glassEffect: false,
                          hint: "Describe what your project is about here",
                          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                          controller: _descriptionController,
                          textInputAction: TextInputAction.done,
                        ),
                      ),
                      const SizedBox(height: 26),

                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: InkWell(
                          onTap: () {
                            // go to all members page
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              spacing: 5,
                              children: [
                                Icon(CupertinoIcons.add_circled_solid, size: 22,),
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
  final double size;

  const GlassButton({
    super.key,
    this.onPressed,
    this.SFSymbolName,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    return NativeLiquidGlassUtils.supportsLiquidGlass
        ? CNButton.icon(
            icon: CNSymbol(SFSymbolName ?? "square.dashed", size: size),
            onPressed: onPressed,
          )
        : FilledButton.icon(
            onPressed: onPressed,
            label: Text("Dismiss"),
            icon: Icon(Icons.add),
          );
  }
}

