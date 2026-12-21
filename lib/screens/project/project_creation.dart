import 'dart:io';
import 'package:cupertino_native_better/cupertino_native.dart' hide LiquidGlassContainer;
import 'package:flutter/material.dart';
import 'package:insync/screens/project/dashed_circle.dart';
import 'package:insync/screens/project/members.dart';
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
  File? _projectImage;//ik its not used now but will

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
      constraints: .tightForFinite(height: 460),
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
              NativeLiquidGlassUtils.supportsLiquidGlass
                  ? CNButton.icon(
                      icon: CNSymbol("checkmark", size: 18),
                      onPressed: () {
                        // save the project
                      },
                      config: .new(interaction: true, style: .prominentGlass),
                    )
                  : IconButton.filled(
                      tooltip: 'Create',
                      icon: const Icon(Icons.check, color: Colors.white),
                      onPressed: () {
                        // save the project
                      },
                    ),
              SizedBox(width: 10),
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
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            children: [
              //const SizedBox(height: 15),
              Center(
                child: DashedCircle(
                  onPicked: (file) => setState(() => _projectImage = file),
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
                        hint: "Describe what your project is about here",
                        controller: _descriptionController,
                        textInputAction: TextInputAction.done,
                      ),
                    ),
                    const SizedBox(height: 26),

                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const MembersScreen(),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 10,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.65,
                                ),
                                child: Icon(
                                  Icons.add,
                                  size: 18,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "Add something",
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
